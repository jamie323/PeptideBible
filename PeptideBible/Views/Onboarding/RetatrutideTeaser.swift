import SwiftUI

// MARK: - RetatrutideTeaser (redesign v1, step 08)
// Implements `S08Pipeline` — featured-intel card with 3 metric tiles.

struct RetatrutideTeaser: View {
    var onNext: () -> Void = {}
    var onBack: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            OnboardingStep(
                step: 8,
                label: "Radar",
                title: "We track peptides before they go mainstream.",
                onBack: onBack,
                onSkip: onNext
            ) {
                featuredCard
            }
            PBOnboardingCTABar(primary: "Continue", onPrimary: onNext)
        }
    }

    private var featuredCard: some View {
        VStack(alignment: .leading, spacing: PB.Space.s4) {
            HStack {
                RadarSweepView(accent: PB.Gold.g500)
                Spacer()
                VStack(alignment: .trailing, spacing: PB.Space.s2) {
                    PBBadge(text: "CONFIDENTIAL", style: .gold)
                    PBBadge(text: "PHASE 3", style: .blue)
                }
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("Retatrutide")
                    .font(PBType.title1)
                    .tracking(-0.7)
                    .foregroundColor(PB.Text.primary)
                Text("Triple-agonist watchlist")
                    .font(PBType.body)
                    .foregroundColor(PB.Text.secondary)
            }
            HStack(spacing: PB.Space.s2) {
                statTile(value: "24%", label: "Phase 2", color: PB.Semantic.ok)
                statTile(value: "P3", label: "Stage", color: PB.Accent.a300)
                statTile(value: "Watch", label: "Signal", color: PB.Gold.g500)
            }
        }
        .padding(PB.Space.s5)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.xl)
                .fill(
                    LinearGradient(
                        colors: [PB.Gold.g500.opacity(0.14), PB.Accent.a700.opacity(0.12), PB.Surface.bg3],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.xl).stroke(PB.Gold.g500.opacity(0.34), lineWidth: 1))
        )
    }

    private func statTile(value: String, label: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(PBType.mono(16, weight: .semibold))
                .foregroundColor(color)
            Text(label).pbMicro()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(Color.white.opacity(0.02))
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.md)
                        .stroke(PB.Hairline.regular, lineWidth: 1)
                )
        )
    }
}

#Preview {
    RetatrutideTeaser()
        .background(PB.Surface.bg1)
        .preferredColorScheme(.dark)
}
