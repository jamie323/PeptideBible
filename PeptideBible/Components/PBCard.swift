import SwiftUI

// MARK: - PBCardVariant

enum PBCardVariant {
    case regular, elevated, glass
}

// MARK: - PBCard
// Matches `.pb-card` + `.elev` + `.glass` variants in pb-tokens.css.

struct PBCard<Content: View>: View {
    var variant: PBCardVariant = .regular
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .pbCardStyle(variant)
    }
}

// MARK: - Reusable card styling modifier

extension View {
    func pbCardStyle(_ variant: PBCardVariant = .regular) -> some View {
        self
            .padding(PB.Space.s4)
            .background(PBCardBackground(variant: variant))
            .clipShape(RoundedRectangle(cornerRadius: PB.Radius.lg, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: PB.Radius.lg, style: .continuous)
                    .stroke(
                        variant == .glass ? PB.Hairline.strong : PB.Hairline.regular,
                        lineWidth: 1
                    )
            )
    }
}

private struct PBCardBackground: View {
    let variant: PBCardVariant

    var body: some View {
        switch variant {
        case .regular:
            PB.Surface.bg3
        case .elevated:
            PB.Surface.bg4
        case .glass:
            ZStack {
                PB.Surface.bg3.opacity(0.70)
                Rectangle().fill(.ultraThinMaterial)
            }
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        PBCard { Text("Regular card").foregroundColor(PB.Text.primary) }
        PBCard(variant: .elevated) { Text("Elevated card").foregroundColor(PB.Text.primary) }
        PBCard(variant: .glass) { Text("Glass card").foregroundColor(PB.Text.primary) }
    }
    .padding()
    .background(PB.Surface.bg1)
    .preferredColorScheme(.dark)
}
