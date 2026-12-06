import AppKit

struct ScreenInfo: Equatable {
    var frame: CGRect
    var safeAreaTop: CGFloat
    var auxiliaryTopLeftArea: CGRect?
    var auxiliaryTopRightArea: CGRect?
    var menuBarHeight: CGFloat

    var hasNotch: Bool { auxiliaryTopLeftArea != nil && auxiliaryTopRightArea != nil }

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

struct NotchGeometry: Equatable {
    static let pillWidth: CGFloat = 180
    static let hiddenMenuBarPillHeight: CGFloat = 24

    static let canvas = CGSize(
        width: NotchMotion.openSize.width + NotchMotion.overshootRoom.width,
        height: NotchMotion.openSize.height + NotchMotion.overshootRoom.height
    )

    let closed: CGSize
    let hasNotch: Bool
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

#if DEBUG
    extension ScreenInfo {
        static let macBookWithNotch = ScreenInfo(
            frame: CGRect(x: 0, y: 0, width: 1512, height: 982),
            safeAreaTop: 32,
            auxiliaryTopLeftArea: CGRect(x: 0, y: 950, width: 663.5, height: 32),
            auxiliaryTopRightArea: CGRect(x: 848.5, y: 950, width: 663.5, height: 32),
            menuBarHeight: 32
        )
    }
#endif
