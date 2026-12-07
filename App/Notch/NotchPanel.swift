import AppKit
import SwiftUI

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
        level = .aboveMenuBar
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

extension NSWindow.Level {
    fileprivate static let aboveMenuBar = NSWindow.Level(rawValue: NSWindow.Level.mainMenu.rawValue + 3)
}

final class NotchHostingView: NSHostingView<NotchView> {
    var onPress: () -> Void = {}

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
