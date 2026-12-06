import SwiftUI

enum NotchMotion {
    // Not SwiftUI's `.spring`: measured on a 120 Hz display, it advances in uneven steps. This one tracks the curve.
    static let shape = Animation.interpolatingSpring(Spring(response: 0.4, dampingRatio: 1.0))

    static let contentIn = Animation.interpolatingSpring(Spring(duration: 0.32, bounce: 0))
    static let contentOut = Animation.interpolatingSpring(Spring(duration: 0.16, bounce: 0))
    static let hiddenContentScale: CGFloat = 0.96
    static let hiddenContentBlur: CGFloat = 6

    static let reducedMotionFade = Animation.cssEase(duration: 0.2)

    static let openSize = CGSize(width: 520, height: 176)
    static let closedEarRadius: CGFloat = 0
    static let closedBottomRadius: CGFloat = 9
    static let openEarRadius: CGFloat = 10
    static let openBottomRadius: CGFloat = 24

    static let overshootRoom = CGSize(width: 80, height: 50)
}

extension Animation {
    fileprivate static func cssEase(duration: TimeInterval) -> Animation {
        .timingCurve(0.25, 0.1, 0.25, 1, duration: duration)
    }
}
