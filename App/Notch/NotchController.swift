import AppKit

/// Shows the notch panel and keeps it on the right screen as displays come and go.
@MainActor
final class NotchController {
    private let model: NotchModel
    private let panel: NotchPanel
    private var screenObserver: (any NSObjectProtocol)?

    init() {
        let screen = Self.preferredScreen()
        // With no display attached there is nowhere to draw, so the panel waits hidden for one to appear.
        model = NotchModel(geometry: NotchGeometry(screen: screen ?? Self.noScreen))
        panel = NotchPanel(model: model)
        if screen != nil {
            panel.orderFrontRegardless()
        }
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.reposition() }
        }
    }

    private func reposition() {
        guard let screen = Self.preferredScreen() else {
            panel.orderOut(nil)
            return
        }
        model.geometry = NotchGeometry(screen: screen)
        panel.setFrame(model.geometry.windowFrame, display: true)
        panel.orderFrontRegardless()
    }

    private static func preferredScreen() -> ScreenInfo? {
        ScreenInfo.preferred(in: NSScreen.screens.map(ScreenInfo.init))
    }

    private static let noScreen = ScreenInfo(
        frame: .zero, safeAreaTop: 0, auxiliaryTopLeftArea: nil, auxiliaryTopRightArea: nil, menuBarHeight: 0)
}
