import SwiftUI

/// Fills the open panel until plugins exist.
struct NotchPlaceholder: View {
    let pinned: Bool
    /// The title row is as tall as the closed notch, so it sits level with the hardware notch on either side.
    let titleRowHeight: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Label("Pith", systemImage: "circle.grid.2x2.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.9))
                Spacer()
                Image(systemName: pinned ? "pin.fill" : "pin")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(pinned ? Color.white : Color.white.opacity(0.45))
                    .accessibilityLabel(pinned ? "Pinned open" : "Not pinned")
            }
            .frame(height: titleRowHeight)

            VStack(alignment: .leading, spacing: 5) {
                Text("Nothing to show yet")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                Text("Plugins arrive in the next build step. Hover to open, click to pin.")
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.62))
            }
            .padding(.top, 12)
        }
        .padding(.horizontal, 30)
        .frame(width: NotchMotion.openSize.width, height: NotchMotion.openSize.height, alignment: .topLeading)
    }
}
