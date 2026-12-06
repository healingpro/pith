import SwiftUI

/// The notch outline, drawn from the top centre of a fixed canvas. Size and radii all follow one `progress`, from
/// closed at 0 to open at 1, so one spring moves the whole shape.
struct NotchShape: Shape {
    var closed: CGSize
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func path(in canvas: CGRect) -> Path {
        // A bouncier spring may carry progress past either end. The size may overshoot open but never shrinks below
        // the resting notch, and the radii stop at their end values so they never go negative.
        let sizeProgress = max(progress, 0)
        let radiusProgress = min(max(progress, 0), 1)
        let open = NotchMotion.openSize
        let width = lerp(closed.width, open.width, sizeProgress)
        let height = lerp(closed.height, open.height, sizeProgress)
        let rect = CGRect(x: canvas.midX - width / 2, y: canvas.minY, width: width, height: height)
        let bottomRadius = lerp(NotchMotion.closedBottomRadius, NotchMotion.openBottomRadius, radiusProgress)
        let earRadius = lerp(NotchMotion.closedEarRadius, NotchMotion.openEarRadius, radiusProgress)
        let bottom = min(bottomRadius, rect.height / 2)
        let ear = min(earRadius, rect.height - bottom)

        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addArc(
            tangent1End: CGPoint(x: rect.minX + ear, y: rect.minY),
            tangent2End: CGPoint(x: rect.minX + ear, y: rect.minY + ear),
            radius: ear
        )
        path.addArc(
            tangent1End: CGPoint(x: rect.minX + ear, y: rect.maxY),
            tangent2End: CGPoint(x: rect.minX + ear + bottom, y: rect.maxY),
            radius: bottom
        )
        path.addArc(
            tangent1End: CGPoint(x: rect.maxX - ear, y: rect.maxY),
            tangent2End: CGPoint(x: rect.maxX - ear, y: rect.maxY - bottom),
            radius: bottom
        )
        path.addArc(
            tangent1End: CGPoint(x: rect.maxX - ear, y: rect.minY),
            tangent2End: CGPoint(x: rect.maxX, y: rect.minY),
            radius: ear
        )
        path.closeSubpath()
        return path
    }

    private func lerp(_ start: CGFloat, _ end: CGFloat, _ fraction: CGFloat) -> CGFloat {
        start + (end - start) * fraction
    }
}
