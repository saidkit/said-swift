import AppKit
import SwiftUI

/// What the app shell may see of the feature: the package's `public` surface stays this small.
public enum WelcomeWindow {
    /// Makes the window and does not show it; showing is the shell's decision.
    public static func make() -> NSWindow { make(model: WelcomeModel()) }

    static func make(model: WelcomeModel) -> NSWindow {
        let window = NSWindow(contentViewController: NSHostingController(rootView: WelcomeView(model: model)))
        window.title = "Welcome"
        window.isReleasedWhenClosed = false
        return window
    }
}
