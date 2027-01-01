import AppKit

import struct MyAppCore.StoragePaths
import enum MyAppUI.WelcomeWindow

/// Composes; does not implement (ADR-SWIFT-S01 rule 1).
final class AppDelegate: NSObject, NSApplicationDelegate {
    /// Where data and defaults live; `MYAPP_DATA` isolates an automated run (ADR-SWIFT-S08).
    /// A `.failure` is a refused override: the AppEnvironment must not start on it.
    let storage = Result {
        try StoragePaths.resolve(
            environment: ProcessInfo.processInfo.environment, bundleIdentifier: Bundle.main.bundleIdentifier ?? "")
    }

    /// The first feature's window; order it front once the feature is real.
    private(set) lazy var window = WelcomeWindow.make()

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Build your AppEnvironment here and hand off to a feature (ADR-SWIFT-S05).
    }
}
