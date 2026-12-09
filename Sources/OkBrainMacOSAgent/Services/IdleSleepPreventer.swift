import Combine
import Foundation

@MainActor
final class IdleSleepPreventer: ObservableObject {
  private static let defaultsKey = "preventIdleSleepEnabled"

  private let defaults: UserDefaults
  private var isRunning = false
  private var activity: NSObjectProtocol?

  @Published var isEnabled: Bool {
    didSet {
      guard isEnabled != oldValue else { return }
      defaults.set(isEnabled, forKey: Self.defaultsKey)
      updateActivity()
    }
  }

  init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
    defaults.register(defaults: [Self.defaultsKey: true])
    isEnabled = defaults.bool(forKey: Self.defaultsKey)
  }

  func start() {
    isRunning = true
    updateActivity()
  }

  func stop() {
    isRunning = false
    updateActivity()
  }

  private func updateActivity() {
    if isRunning && isEnabled {
      if activity == nil {
        activity = ProcessInfo.processInfo.beginActivity(
          options: [.userInitiated, .idleSystemSleepDisabled],
          reason: "OkBrain Agent is preventing idle sleep."
        )
      }
    } else if let activity {
      ProcessInfo.processInfo.endActivity(activity)
      self.activity = nil
    }
  }

  deinit {
    if let activity {
      ProcessInfo.processInfo.endActivity(activity)
    }
  }
}
