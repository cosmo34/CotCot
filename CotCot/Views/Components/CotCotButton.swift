import SwiftUI

struct CotCotButton: View {
    let title: String
    let icon: String
    var color: Color = .orange
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title3.bold())
                Text(title)
                    .font(CotCotTheme.headlineFont)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(color)
                    .shadow(color: CotCotTheme.blockShadow, radius: 0, x: 0, y: 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.35), lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

struct BlockCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(CotCotTheme.cardBackground)
                    .shadow(color: CotCotTheme.blockShadow, radius: 0, x: 4, y: 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(Color.black.opacity(0.08), lineWidth: 2)
            )
    }
}

struct CurrencyBadge: View {
    let icon: String
    let value: Int
    let color: Color

    var body: some View {
        HStack(spacing: 6) {
            Text(icon)
            Text("\(value)")
                .font(.headline.monospacedDigit())
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(color.opacity(0.2), in: Capsule())
    }
}

struct ScreenHeader: View {
    let title: String
    let subtitle: String?
    let onBack: (() -> Void)?

    init(title: String, subtitle: String? = nil, onBack: (() -> Void)? = nil) {
        self.title = title
        self.subtitle = subtitle
        self.onBack = onBack
    }

    var body: some View {
        HStack {
            if let onBack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left.circle.fill")
                        .font(.title)
                        .symbolRenderingMode(.hierarchical)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(CotCotTheme.titleFont)
                if let subtitle {
                    Text(subtitle).font(CotCotTheme.bodyFont).foregroundStyle(.secondary)
                }
            }
            Spacer()
        }
    }
}
