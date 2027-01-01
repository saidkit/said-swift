import AppKit

/// Hosts a window's content far outside every screen and drives it there. The test process gets
/// no Dock icon and never becomes active, so a run does not disturb whoever is at the Mac.
///
/// The content moves to a borderless window: SwiftUI ignores a click in a window that was never
/// ordered in, and AppKit may move a titled window back onto a screen.
@MainActor
struct OffscreenWindow {
    let window: NSWindow

    init(_ made: NSWindow) async {
        NSApplication.shared.setActivationPolicy(.prohibited)
        let origin = NSPoint(x: -30_000, y: -30_000)
        let size = made.contentRect(forFrameRect: made.frame).size
        window = NSWindow(
            contentRect: NSRect(origin: origin, size: size), styleMask: [.borderless], backing: .buffered,
            defer: false)
        window.isReleasedWhenClosed = false
        if let controller = made.contentViewController {
            made.contentViewController = nil
            window.contentViewController = controller
        } else {
            window.contentView = made.contentView
        }
        window.setContentSize(size)  // a content view controller resizes the window to its view
        window.setFrameOrigin(origin)
        window.orderFrontRegardless()
        await settle()
    }

    func close() { window.close() }

    /// A click at a point of the content view, sent through the window as AppKit sends it.
    func click(at point: NSPoint) async {
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            let event = NSEvent.mouseEvent(
                with: type, location: point, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)
            if let event { window.sendEvent(event) }
        }
        await settle()
    }

    /// A key down and up, sent through the window. A Command shortcut is offered as a key equivalent
    /// first, as the application does for a real key.
    func press(_ characters: String, keyCode: UInt16, modifiers: NSEvent.ModifierFlags = []) async {
        for type in [NSEvent.EventType.keyDown, .keyUp] {
            let event = NSEvent.keyEvent(
                with: type, location: .zero, modifierFlags: modifiers, timestamp: ProcessInfo.processInfo.systemUptime,
                windowNumber: window.windowNumber, context: nil, characters: characters,
                charactersIgnoringModifiers: characters, isARepeat: false, keyCode: keyCode)
            guard let event else { continue }
            if type == .keyDown, modifiers.contains(.command), window.performKeyEquivalent(with: event) { continue }
            window.sendEvent(event)
        }
        await settle()
    }

    /// One turn of the run loop, then layout: SwiftUI applies a change on the next turn.
    func settle() async {
        await withCheckedContinuation { done in DispatchQueue.main.async { done.resume() } }
        window.contentView?.layoutSubtreeIfNeeded()
    }

    /// The content drawn into a bitmap by the views themselves; needs no screen-recording grant.
    func bitmap() -> NSBitmapImageRep? {
        guard let view = window.contentView, let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else {
            return nil
        }
        view.cacheDisplay(in: view.bounds, to: rep)
        return rep
    }
}
