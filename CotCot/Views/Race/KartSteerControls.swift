import SwiftUI

/// Gauche / droite style Mario Kart.
struct KartSteerControls: View {
    let onSteer: (Float) -> Void

    var body: some View {
        HStack(spacing: 20) {
            steerButton("←", value: -1)
            Text("DIRIGER")
                .font(.caption2.bold())
                .foregroundStyle(.white.opacity(0.8))
            steerButton("→", value: 1)
        }
        .padding(12)
        .background(.black.opacity(0.35), in: Capsule())
    }

    private func steerButton(_ label: String, value: Float) -> some View {
        Button(label) { onSteer(value) }
            .font(.system(size: 32, weight: .heavy))
            .frame(width: 72, height: 72)
            .background(Color.orange.gradient, in: Circle())
            .foregroundStyle(.white)
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in onSteer(value) }
                    .onEnded { _ in onSteer(0) }
            )
    }
}
