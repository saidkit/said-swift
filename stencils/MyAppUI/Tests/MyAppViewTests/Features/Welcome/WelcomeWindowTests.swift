import AppKit
import Testing

@testable import MyAppUI

@MainActor
@Suite struct WelcomeWindowTests {
    @Test func theViewHasItsSizeAndTouchesNoScreen() async {
        let host = await OffscreenWindow(WelcomeWindow.make())
        defer { host.close() }
        #expect(host.window.contentView?.frame.size == NSSize(width: 240, height: 120))
        #expect(NSScreen.screens.allSatisfy { !$0.frame.intersects(host.window.frame) })
    }

    @Test func makingTheWindowDoesNotShowIt() {
        #expect(!WelcomeWindow.make().isVisible)
    }

    @Test func aClickOnStartStarts() async {
        let model = WelcomeModel()
        let host = await OffscreenWindow(WelcomeWindow.make(model: model))
        defer { host.close() }
        await host.click(at: NSPoint(x: 120, y: 46))
        #expect(model.isStarted)
    }

    @Test func returnStarts() async {
        let model = WelcomeModel()
        let host = await OffscreenWindow(WelcomeWindow.make(model: model))
        defer { host.close() }
        await host.press("\r", keyCode: 36)
        #expect(model.isStarted)
    }

    @Test func startingChangesThePicture() async throws {
        let model = WelcomeModel()
        let host = await OffscreenWindow(WelcomeWindow.make(model: model))
        defer { host.close() }
        let before = try #require(host.bitmap()?.tiffRepresentation)
        model.start()
        await host.settle()
        let after = try #require(host.bitmap()?.tiffRepresentation)
        #expect(before != after)
    }
}
