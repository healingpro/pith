import AppKit
import SwiftUI

/// A borderless panel that never takes focus, so using the notch never pulls the owner out of the app they're in.
/// It is transparent and click-through wherever the notch draws nothing.
final class NotchPanel: NSPanel {
    init(model: NotchModel) {
        super.init(
            contentRect: model.geometry.windowFrame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        // Above the menu bar, which the notch and the closed pill sit inside.
        level = NSWindow.Level(rawValue: NSWindow.Level.mainMenu.rawValue + 3)
        collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
        isMovable = false
        hidesOnDeactivate = false
        animationBehavior = .none

        let hostingView = NotchHostingView(rootView: NotchView(model: model))
        // The window keeps the fixed canvas size. SwiftUI must not resize it or inset it around the notch.
        hostingView.sizingOptions = []
        hostingView.safeAreaRegions = []
        hostingView.onPress = { model.state.apply(.pressed) }
        contentView = hostingView
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

/// Handles presses in AppKit, so pinning happens on mouse down rather than waiting for SwiftUI to recognise a gesture.
final class NotchHostingView: NSHostingView<NotchView> {
    var onPress: () -> Void = {}

    // The panel is never key, so every click on it is a first click and would otherwise be dropped.
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func mouseDown(with event: NSEvent) {
        if event.modifierFlags.contains(.control) {
            showQuitMenu(for: event)
        } else {
            onPress()
            super.mouseDown(with: event)
        }
    }

    override func rightMouseDown(with event: NSEvent) {
        showQuitMenu(for: event)
    }

    // Pith has no Dock icon and no menu bar, so this menu is the only way to quit it.
    static func makeQuitMenu() -> NSMenu {
        let menu = NSMenu()
        menu.addItem(
            NSMenuItem(title: "Quit Pith", action: #selector(NSApplication.terminate(_:)), keyEquivalent: ""))
        return menu
    }

    private func showQuitMenu(for event: NSEvent) {
        NSMenu.popUpContextMenu(Self.makeQuitMenu(), with: event, for: self)
    }
}
