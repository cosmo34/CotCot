import SwiftUI

/// Pad directionnel à l'écran — fonctionne à la souris dans le simulateur.
struct OnScreenSteerPad: View {
    let onDirection: (CGFloat, CGFloat) -> Void
    let onRelease: () -> Void

    var body: some View {
        VStack(spacing: 4) {
            steerButton("↑", dx: 0, dy: 1)
            HStack(spacing: 4) {
                steerButton("←", dx: -1, dy: 0)
                Text("🐔")
                    .font(.title2)
                    .frame(width: 44, height: 44)
                steerButton("→", dx: 1, dy: 0)
            }
            steerButton("↓", dx: 0, dy: -1)
        }
        .padding(8)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    private func steerButton(_ label: String, dx: CGFloat, dy: CGFloat) -> some View {
        Button(label) {
            onDirection(dx, dy)
        }
        .font(.title2.bold())
        .frame(width: 52, height: 52)
        .background(Color.orange.opacity(0.85), in: RoundedRectangle(cornerRadius: 10))
        .foregroundStyle(.white)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in onDirection(dx, dy) }
                .onEnded { _ in onRelease() }
        )
    }
}
