import SwiftUI

// MARK: - SecretLabTeaser (redesign v1, step 09)
// Implements `S09SecretLab` — gold-accented research watchlist preview with
// dashed privacy note, primary + secondary CTAs.

struct SecretLabTeaser: View {
    @Binding var interested: Bool
    var onNext: () -> Void = {}
    var onBack: () -> Void = {}

    private let items: [(String, String)] = [
        ("Frontier", "scope"),
        ("Watchlist", "eye.fill"),
        ("Rankings", "chart.line.uptrend.xyaxis"),
        ("Pipeline", "flask.fill")
    ]

    var body: some View {
        VStack(spacing: 0) {
            OnboardingStep(
                step: 9,
                label: "Secret Lab",
                title: "Want access to top-secret peptide research?",
                onBack: onBack,
                onSkip: onNext
            ) {
                VStack(spacing: PB.Space.s4) {
                    RadarSweepView(accent: PB.Gold.g500)
                        .frame(maxWidth: .infinity)
                    LazyVGrid(columns: [.init(.flexible()), .init(.flexible())], spacing: PB.Space.s3) {
                        ForEach(items, id: \.0) { item in
                            intelTile(title: item.0, icon: item.1)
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

    private func intelTile(title: String, icon: String) -> some View {
        VStack(spacing: PB.Space.s2) {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(PB.Gold.g500)
                .frame(width: 48, height: 48)
                .background(Circle().fill(PB.Gold.bg))
            Text(title)
                .font(PBType.title3)
                .foregroundColor(PB.Text.primary)
        }
        .frame(maxWidth: .infinity, minHeight: 128)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.lg)
                .fill(PB.Gold.g500.opacity(0.08))
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(PB.Gold.g500.opacity(0.24), lineWidth: 1))
        )
    }
}

#Preview {
    SecretLabTeaser(interested: .constant(false))
        .background(PB.Surface.bg1)
        .preferredColorScheme(.dark)
}
