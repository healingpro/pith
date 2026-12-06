import AppKit

@MainActor
final class NotchController {
    private var notch: (model: NotchModel, panel: NotchPanel)?
    private var screenObserver: (any NSObjectProtocol)?

    init() {
        placeOnPreferredScreen()
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.placeOnPreferredScreen() }
        }
    }

    private func placeOnPreferredScreen() {
        guard let screen = ScreenInfo.preferred(in: NSScreen.screens.map(ScreenInfo.init)) else {
            notch?.panel.orderOut(nil)
            return
        }
        let geometry = NotchGeometry(screen: screen)
        let panel: NotchPanel
        if let notch {
            notch.model.geometry = geometry
            notch.panel.setFrame(geometry.windowFrame, display: true)
            panel = notch.panel
        } else {
            let model = NotchModel(geometry: geometry)
            panel = NotchPanel(model: model)
            notch = (model, panel)
        }
        panel.orderFrontRegardless()
    }
}
