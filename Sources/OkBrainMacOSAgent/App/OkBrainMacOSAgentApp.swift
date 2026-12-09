import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
  private(set) lazy var preventer = IdleSleepPreventer()

  func applicationDidFinishLaunching(_ notification: Notification) {
    preventer.start()
  }

  func applicationWillTerminate(_ notification: Notification) {
    preventer.stop()
  }
}

@main
struct OkBrainMacOSAgentApp: App {
  @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

  var body: some Scene {
    MenuBarExtra("OkBrain macOS Agent", systemImage: "brain.head.profile") {
      IdleSleepMenu(preventer: appDelegate.preventer)
    }
  }
}

private struct IdleSleepMenu: View {
  @ObservedObject var preventer: IdleSleepPreventer

  var body: some View {
    Toggle("Prevent Idle Sleep", isOn: $preventer.isEnabled)
    Divider()
    Button("Quit OkBrain macOS Agent") { NSApp.terminate(nil) }
      .keyboardShortcut("q")
  }
}
