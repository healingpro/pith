import SwiftUI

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

    private func springPanel(open: Bool) -> some View {
        SpringPanel(closed: closed, progress: open ? 1 : 0, content: placeholder)
            .animation(NotchMotion.spring, value: open)
    }

    private func reducedMotionPanel(open: Bool) -> some View {
        ZStack(alignment: .top) {
            Color.black
                .clipShape(NotchShape(closed: closed, progress: 0))
            placeholder
                .frame(width: NotchGeometry.canvas.width, height: NotchGeometry.canvas.height, alignment: .top)
                .background(Color.black)
                .clipShape(NotchShape(closed: closed, progress: 1))
                .opacity(open ? 1 : 0)
                .allowsHitTesting(open)
                .animation(NotchMotion.reducedMotionFade, value: open)
        }
        .frame(width: NotchGeometry.canvas.width, height: NotchGeometry.canvas.height, alignment: .top)
    }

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

private struct SpringPanel<Content: View>: View, Animatable {
    let closed: CGSize
    var progress: CGFloat
    let content: Content

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let reveal = NotchMotion.contentReveal(at: progress)
        content
            .opacity(reveal)
            .scaleEffect(1 - (1 - NotchMotion.hiddenContentScale) * (1 - reveal), anchor: .top)
            .blur(radius: NotchMotion.hiddenContentBlur * (1 - reveal))
            .frame(width: NotchGeometry.canvas.width, height: NotchGeometry.canvas.height, alignment: .top)
            .background(Color.black)
            .clipShape(NotchShape(closed: closed, progress: progress))
    }
}

#if DEBUG
    #Preview("Notch") {
        @Previewable @State var model = NotchModel(geometry: NotchGeometry(screen: .macBookWithNotch))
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
#endif
