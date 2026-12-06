import SwiftUI

/// The notch and the panel it opens into, drawn inside a canvas that never changes size.
struct NotchView: View {
    let model: NotchModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let open = model.state.expanded
        ZStack(alignment: .top) {
            if reduceMotion {
                reducedMotionPanel(open: open)
            } else {
                springPanel(open: open)
            }
            hoverTarget(open: open)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private var closed: CGSize { model.geometry.closed }

    private var placeholder: some View {
        NotchPlaceholder(pinned: model.state.pinned, titleRowHeight: closed.height)
    }

    // Only the clip outline and the content's opacity, scale and blur animate. The black panel and its content keep
    // their full size, so no layout happens per frame.
    private func springPanel(open: Bool) -> some View {
        placeholder
            .opacity(open ? 1 : 0)
            .scaleEffect(open ? 1 : NotchMotion.hiddenContentScale, anchor: .top)
            .blur(radius: open ? 0 : NotchMotion.hiddenContentBlur)
            .animation(open ? NotchMotion.contentIn : NotchMotion.contentOut, value: open)
            .frame(width: NotchGeometry.canvas.width, height: NotchGeometry.canvas.height, alignment: .top)
            .background(Color.black)
            .clipShape(NotchShape(closed: closed, progress: open ? 1 : 0))
            .animation(NotchMotion.shape, value: open)
    }

    // Nothing moves: the resting notch stays put and the open panel fades in over it.
    private func reducedMotionPanel(open: Bool) -> some View {
        ZStack(alignment: .top) {
            Color.black
                .clipShape(NotchShape(closed: closed, progress: 0))
            placeholder
                .frame(width: NotchGeometry.canvas.width, height: NotchGeometry.canvas.height, alignment: .top)
                .background(Color.black)
                .clipShape(NotchShape(closed: closed, progress: 1))
                .opacity(open ? 1 : 0)
                // A faded-out panel must not catch clicks meant for the windows behind it.
                .allowsHitTesting(open)
                .animation(NotchMotion.reducedMotionFade, value: open)
        }
        .frame(width: NotchGeometry.canvas.width, height: NotchGeometry.canvas.height, alignment: .top)
    }

    // Jumps to the destination size at once, so the pointer never chases the animation.
    private func hoverTarget(open: Bool) -> some View {
        let size = open ? NotchMotion.openSize : closed
        return Color.clear
            .frame(width: size.width, height: size.height)
            .contentShape(Rectangle())
            .onHover { inside in
                model.state.apply(inside ? .pointerEntered : .pointerExited)
            }
    }
}

#Preview("Notch") {
    // A MacBook's built-in display: a 185 x 32 pt notch on a 1512 x 982 pt screen.
    @Previewable @State var model = NotchModel(
        geometry: NotchGeometry(
            screen: ScreenInfo(
                frame: CGRect(x: 0, y: 0, width: 1512, height: 982),
                safeAreaTop: 32,
                auxiliaryTopLeftArea: CGRect(x: 0, y: 950, width: 663.5, height: 32),
                auxiliaryTopRightArea: CGRect(x: 848.5, y: 950, width: 663.5, height: 32),
                menuBarHeight: 32
            )
        )
    )
    VStack(spacing: 16) {
        NotchView(model: model)
            .frame(width: NotchGeometry.canvas.width, height: NotchGeometry.canvas.height)
        Button(model.state.pinned ? "Close" : "Open") {
            model.state.apply(.pressed)
        }
    }
    .padding()
    .background(Color.gray)
}
