import SwiftUI
import Testing

@testable import Pith

struct NotchShapeTests {
    let closed = CGSize(width: 185, height: 32)
    let canvas = CGRect(origin: .zero, size: NotchGeometry.canvas)

    func bounds(at progress: CGFloat) -> CGRect {
        NotchShape(closed: closed, progress: progress).path(in: canvas).boundingRect
    }

    func topCentred(_ size: CGSize) -> CGRect {
        CGRect(x: canvas.midX - size.width / 2, y: canvas.minY, width: size.width, height: size.height)
    }

    @Test func closedIsTheNotchAtTheTopCentre() {
        #expect(bounds(at: 0).isClose(to: topCentred(closed)))
    }

    @Test func openIsTheOpenSizeAtTheTopCentre() {
        #expect(bounds(at: 1).isClose(to: topCentred(NotchMotion.openSize)))
    }

    @Test(arguments: [-0.01, -0.3, -1, -5])
    func undershootNeverShrinksBelowTheNotch(progress: CGFloat) {
        #expect(bounds(at: progress).isClose(to: topCentred(closed)))
    }

    @Test(arguments: [1.01, 1.2, 1.5])
    func overshootKeepsTheOpenRadii(progress: CGFloat) {
        let shape = NotchShape(closed: closed, progress: progress)
        let overshoot = shape.path(in: canvas)
        let open = NotchMotion.openSize
        let width = closed.width + (open.width - closed.width) * progress
        let height = closed.height + (open.height - closed.height) * progress
        let rect = topCentred(CGSize(width: width, height: height))
        #expect(overshoot.boundingRect.isClose(to: rect))

        // Each corner must still be a quarter circle of its open radius. Probe half a point either side of the arc's
        // midpoint: a radius that kept growing with the size would move the arc past the inner probe.
        let diagonal = sin(CGFloat.pi / 4)
        let ear = NotchMotion.openEarRadius
        let earMidpoint = CGPoint(x: rect.minX + ear * diagonal, y: rect.minY + ear * (1 - diagonal))
        #expect(overshoot.contains(CGPoint(x: earMidpoint.x + 0.5, y: earMidpoint.y - 0.5)))
        #expect(!overshoot.contains(CGPoint(x: earMidpoint.x - 0.5, y: earMidpoint.y + 0.5)))

        let bottom = NotchMotion.openBottomRadius
        let bottomInset = bottom * (1 - diagonal)
        let bottomMidpoint = CGPoint(x: rect.minX + ear + bottomInset, y: rect.maxY - bottomInset)
        #expect(overshoot.contains(CGPoint(x: bottomMidpoint.x + 0.5, y: bottomMidpoint.y - 0.5)))
        #expect(!overshoot.contains(CGPoint(x: bottomMidpoint.x - 0.5, y: bottomMidpoint.y + 0.5)))
    }
}

extension CGRect {
    func isClose(to other: CGRect, tolerance: CGFloat = 0.001) -> Bool {
        abs(minX - other.minX) < tolerance && abs(minY - other.minY) < tolerance
            && abs(width - other.width) < tolerance && abs(height - other.height) < tolerance
    }
}
