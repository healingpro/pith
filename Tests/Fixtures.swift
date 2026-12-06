import CoreGraphics

@testable import Pith

extension ScreenInfo {
    static func external(
        frame: CGRect = CGRect(x: 0, y: 0, width: 1920, height: 1080), menuBarHeight: CGFloat = 24
    ) -> ScreenInfo {
        ScreenInfo(
            frame: frame, safeAreaTop: 0, auxiliaryTopLeftArea: nil, auxiliaryTopRightArea: nil,
            menuBarHeight: menuBarHeight)
    }
}
