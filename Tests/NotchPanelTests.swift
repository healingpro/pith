import AppKit
import Testing

@testable import Pith

/// Every panel here stays off screen, and no event goes through the window server.
@MainActor
struct NotchPanelTests {
    let geometry = NotchGeometry(screen: .builtInWithNotch)

    func makePanel() -> (NotchPanel, NotchModel) {
        let model = NotchModel(geometry: geometry)
        return (NotchPanel(model: model), model)
    }

    /// A point on the canvas's centre line, `distance` points below its top, in window coordinates.
    func pointBelowTop(_ distance: CGFloat) -> CGPoint {
        CGPoint(x: NotchGeometry.canvas.width / 2, y: NotchGeometry.canvas.height - distance)
    }

    func mouseEvent(_ type: NSEvent.EventType, at point: CGPoint, in panel: NSWindow) throws -> NSEvent {
        try #require(
            NSEvent.mouseEvent(
                with: type, location: point, modifierFlags: [], timestamp: 0, windowNumber: panel.windowNumber,
                context: nil, eventNumber: 0, clickCount: 1, pressure: 1))
    }

    @Test func testHostShowsNoNotch() {
        #expect(!NSApp.windows.contains { $0 is NotchPanel && $0.isVisible })
    }

    @Test func neverTakesFocus() throws {
        let (panel, _) = makePanel()
        #expect(!panel.canBecomeKey)
        #expect(!panel.canBecomeMain)
        #expect(panel.styleMask.contains(.nonactivatingPanel))
        let hostingView = try #require(panel.contentView)
        #expect(hostingView.acceptsFirstMouse(for: nil))
    }

    // Off screen, the panel drops mouse events instead of dispatching them, so the press goes to the view's handler.
    @Test func pressTogglesPinnedOnMouseDown() throws {
        let (panel, model) = makePanel()
        let hostingView = try #require(panel.contentView as? NotchHostingView)
        let insideNotch = pointBelowTop(geometry.closed.height / 2)

        hostingView.mouseDown(with: try mouseEvent(.leftMouseDown, at: insideNotch, in: panel))
        #expect(model.state.pinned)
        hostingView.mouseUp(with: try mouseEvent(.leftMouseUp, at: insideNotch, in: panel))
        #expect(model.state.pinned)

        hostingView.mouseDown(with: try mouseEvent(.leftMouseDown, at: insideNotch, in: panel))
        #expect(!model.state.pinned)
        hostingView.mouseUp(with: try mouseEvent(.leftMouseUp, at: insideNotch, in: panel))
    }

    @Test func secondaryClickMenuQuits() throws {
        let menu = NotchHostingView.makeQuitMenu()
        let item = try #require(menu.items.first)
        #expect(menu.items.count == 1)
        #expect(item.title == "Quit Pith")
        #expect(item.action == #selector(NSApplication.terminate(_:)))
    }
}
