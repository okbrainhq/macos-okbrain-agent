import Foundation

@main
struct IdleSleepPreventionTests {
  @MainActor
  static func main() throws {
    let suiteName = "OkBrainMacOSAgent.Tests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suiteName)!
    defer { defaults.removePersistentDomain(forName: suiteName) }

    let preventer = IdleSleepPreventer(defaults: defaults)
    try require(preventer.isEnabled, "Idle sleep prevention should default to enabled")
    try expectAssertion(count: 0)

    preventer.start()
    preventer.start()
    try expectAssertion(count: 1)

    preventer.isEnabled = false
    try expectAssertion(count: 0)
    let relaunched = IdleSleepPreventer(defaults: defaults)
    try require(!relaunched.isEnabled, "An existing disabled preference should be preserved")
    relaunched.start()
    try expectAssertion(count: 0)

    relaunched.isEnabled = true
    try expectAssertion(count: 1)
    relaunched.stop()
    relaunched.stop()
    try expectAssertion(count: 0)
    try require(relaunched.isEnabled, "Stopping should not change the preference")

    try checkActivityEndsOnDeinit(defaults: defaults)
    try expectAssertion(count: 0)
    print("Idle sleep prevention tests passed")
  }

  @MainActor
  private static func checkActivityEndsOnDeinit(defaults: UserDefaults) throws {
    let preventer = IdleSleepPreventer(defaults: defaults)
    preventer.start()
    try withExtendedLifetime(preventer) {
      try expectAssertion(count: 1)
    }
  }

  private static func expectAssertion(count: Int) throws {
    let prefix = "pid \(ProcessInfo.processInfo.processIdentifier)("
    let deadline = ProcessInfo.processInfo.systemUptime + 3
    var ownAssertions: [String]
    repeat {
      let process = Process()
      let pipe = Pipe()
      process.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
      process.arguments = ["-g", "assertions"]
      process.standardOutput = pipe
      try process.run()
      let output = pipe.fileHandleForReading.readDataToEndOfFile()
      process.waitUntilExit()
      try require(process.terminationStatus == 0, "pmset failed")

      ownAssertions = String(decoding: output, as: UTF8.self)
        .components(separatedBy: .newlines)
        .map { $0.trimmingCharacters(in: .whitespaces) }
        .filter { $0.hasPrefix(prefix) }
      let systemAssertions = ownAssertions.filter { $0.contains(" PreventUserIdleSystemSleep ") }
      try require(!ownAssertions.contains { $0.contains(" PreventUserIdleDisplaySleep ") },
                  "Idle sleep prevention must not keep the display awake")
      if systemAssertions.count == count { return }
      Thread.sleep(forTimeInterval: 0.05)
    } while ProcessInfo.processInfo.systemUptime < deadline
    throw TestFailure(message: "Expected \(count) system idle sleep assertions, got: \(ownAssertions)")
  }

  private static func require(_ condition: Bool, _ message: String) throws {
    if !condition { throw TestFailure(message: message) }
  }

  private struct TestFailure: Error {
    let message: String
  }
}
