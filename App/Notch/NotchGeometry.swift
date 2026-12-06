import AppKit

/// What the notch needs to know about a screen, as a plain value so geometry is testable without a display.
struct ScreenInfo: Equatable {
    var frame: CGRect
    var safeAreaTop: CGFloat
    var auxiliaryTopLeftArea: CGRect?
    var auxiliaryTopRightArea: CGRect?
    var menuBarHeight: CGFloat

    var hasNotch: Bool { auxiliaryTopLeftArea != nil && auxiliaryTopRightArea != nil }

    /// The first screen with a notch, otherwise the primary screen.
    static func preferred(in screens: [ScreenInfo]) -> ScreenInfo? {
        screens.first(where: \.hasNotch) ?? screens.first
    }
}

extension ScreenInfo {
    @MainActor init(_ screen: NSScreen) {
        self.init(
            frame: screen.frame,
            safeAreaTop: screen.safeAreaInsets.top,
            auxiliaryTopLeftArea: screen.auxiliaryTopLeftArea,
            auxiliaryTopRightArea: screen.auxiliaryTopRightArea,
            menuBarHeight: screen.frame.maxY - screen.visibleFrame.maxY
        )
    }
}

/// Where the notch sits on a screen and how big it is when closed.
struct NotchGeometry: Equatable {
    static let pillWidth: CGFloat = 180
    // An auto-hiding menu bar leaves no height to match, so the pill falls back to the usual menu bar height.
    static let hiddenMenuBarPillHeight: CGFloat = 24

    /// The window never resizes. Only the outline inside it animates, so nothing is laid out per frame.
    static let canvas = CGSize(
        width: NotchMotion.openSize.width + NotchMotion.canvasMargin.width,
        height: NotchMotion.openSize.height + NotchMotion.canvasMargin.height
    )

    let closed: CGSize
    let hasNotch: Bool
    /// Top-centred on the screen, in global screen coordinates.
    let windowFrame: CGRect

    init(screen: ScreenInfo) {
        if let left = screen.auxiliaryTopLeftArea, let right = screen.auxiliaryTopRightArea {
            closed = CGSize(width: right.minX - left.maxX, height: screen.safeAreaTop)
            hasNotch = true
        } else {
            let height = screen.menuBarHeight > 0 ? screen.menuBarHeight : Self.hiddenMenuBarPillHeight
            closed = CGSize(width: Self.pillWidth, height: height)
            hasNotch = false
        }
        windowFrame = CGRect(
            x: screen.frame.midX - Self.canvas.width / 2,
            y: screen.frame.maxY - Self.canvas.height,
            width: Self.canvas.width,
            height: Self.canvas.height
        )
    }
}
