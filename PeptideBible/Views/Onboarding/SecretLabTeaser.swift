import SwiftUI

// MARK: - SecretLabTeaser (redesign v1, step 09)
// Implements `S09SecretLab` — gold-accented research watchlist preview with
// dashed privacy note, primary + secondary CTAs.

struct SecretLabTeaser: View {
    @Binding var interested: Bool
    var onNext: () -> Void = {}
    var onBack: () -> Void = {}

    private let items: [(String, String, Color)] = [
        ("Most hyped", "flame.fill", PB.Gold.g500),
        ("Highest credibility", "checkmark.seal.fill", PB.Semantic.ok),
        ("Wildcards", "sparkles", PB.Section.bibleMagenta),
        ("Pipeline", "flask.fill", PB.Accent.a300)
    ]

    var body: some View {
        VStack(spacing: 0) {
            OnboardingStep(
                step: 9,
                label: "Secret Lab",
                title: "Choose your Lab feed.",
                subtitle: "We will tune the Lab around what feels exciting.",
                onBack: onBack,
                onSkip: onNext
            ) {
                VStack(spacing: PB.Space.s4) {
                    Text("Top-secret peptide research, ranked by hype and credibility.")
                        .font(PBType.sans(22, weight: .heavy))
                        .foregroundColor(.white)
                        .lineSpacing(3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(PB.Space.s4)
                        .background(
                            RoundedRectangle(cornerRadius: PB.Radius.xl)
                                .fill(PB.Gold.g500.opacity(0.12))
                                .overlay(RoundedRectangle(cornerRadius: PB.Radius.xl).stroke(PB.Gold.g500.opacity(0.34), lineWidth: 1))
                        )
                    LazyVGrid(columns: [.init(.flexible()), .init(.flexible())], spacing: PB.Space.s3) {
                        ForEach(items, id: \.0) { item in
                            intelTile(title: item.0, icon: item.1, color: item.2)
                        }
                    }
                }
            }
            PBOnboardingCTABar(
                primary: "Keep me posted",
                secondary: "Not interested",
                onPrimary: { interested = true; onNext() },
                onSecondary: { interested = false; onNext() }
            )
        }
    }

    private func intelTile(title: String, icon: String, color: Color) -> some View {
        VStack(spacing: PB.Space.s2) {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(color)
                .frame(width: 48, height: 48)
                .background(Circle().fill(color.opacity(0.14)))
            Text(title)
                .font(PBType.title3)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 128)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.lg)
                .fill(color.opacity(0.09))
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(color.opacity(0.30), lineWidth: 1))
        )
    }
}

#Preview {
    SecretLabTeaser(interested: .constant(false))
        .background(PB.Surface.bg1)
        .preferredColorScheme(.dark)
}
