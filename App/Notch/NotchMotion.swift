import SwiftUI

/// Every number that shapes how the notch moves. Tune the motion here.
enum NotchMotion {
    // Apple's "move" spring (WWDC18 Designing Fluid Interfaces). Not `.spring`, which steps unevenly at 120 Hz.
    static let shape = Animation.interpolatingSpring(Spring(response: 0.4, dampingRatio: 1.0))

    static let contentIn = Animation.interpolatingSpring(Spring(duration: 0.32, bounce: 0))
    static let contentOut = Animation.interpolatingSpring(Spring(duration: 0.16, bounce: 0))
    static let hiddenContentScale: CGFloat = 0.96
    static let hiddenContentBlur: CGFloat = 6

    // Reduce Motion: the standard 0.2 s fade on the CSS `ease` curve.
    static let reducedMotionFade = Animation.timingCurve(0.25, 0.1, 0.25, 1, duration: 0.2)

    static let openSize = CGSize(width: 520, height: 176)
    static let closedEarRadius: CGFloat = 0
    static let closedBottomRadius: CGFloat = 9
    static let openEarRadius: CGFloat = 10
    static let openBottomRadius: CGFloat = 24

    // Room around the open size, so a bouncier spring can overshoot without the window clipping it.
    static let canvasMargin = CGSize(width: 80, height: 50)
}
