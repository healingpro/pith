import CoreGraphics

@testable import Pith

extension ScreenInfo {
    /// A built-in display measured on a real MacBook: 1512 x 982 pt with a 185 x 32 pt notch.
    static let builtInWithNotch = ScreenInfo(
        frame: CGRect(x: 0, y: 0, width: 1512, height: 982),
        safeAreaTop: 32,
        auxiliaryTopLeftArea: CGRect(x: 0, y: 950, width: 663.5, height: 32),
        auxiliaryTopRightArea: CGRect(x: 848.5, y: 950, width: 663.5, height: 32),
        menuBarHeight: 32
    )

    static func external(
        frame: CGRect = CGRect(x: 0, y: 0, width: 1920, height: 1080), menuBarHeight: CGFloat = 24
    ) -> ScreenInfo {
        ScreenInfo(
            frame: frame, safeAreaTop: 0, auxiliaryTopLeftArea: nil, auxiliaryTopRightArea: nil,
            menuBarHeight: menuBarHeight)
    }
}
