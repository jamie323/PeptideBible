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
                label: "Top Secret",
                title: "Track frontier research signals.",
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
            classifiedHeader
            VStack(alignment: .leading, spacing: 6) {
                Text("Retatrutide")
                    .font(PBType.display)
                    .tracking(-0.7)
                    .foregroundColor(.white)
                Text("Triple-agonist frontier card")
                    .font(PBType.sans(18, weight: .heavy))
                    .foregroundColor(PB.Gold.g500)
            }
            HStack(spacing: PB.Space.s2) {
                statTile(value: "HOT", label: "Hype signal", color: PB.Gold.g500)
                statTile(value: "P3", label: "Pipeline", color: PB.Accent.a300)
                statTile(value: "Source", label: "Trail", color: PB.Semantic.ok)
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

    private var classifiedHeader: some View {
        HStack(spacing: PB.Space.s3) {
            ZStack {
                RoundedRectangle(cornerRadius: PB.Radius.lg)
                    .fill(PB.Surface.bg0.opacity(0.70))
                    .frame(width: 78, height: 78)
                    .overlay(
                        RoundedRectangle(cornerRadius: PB.Radius.lg)
                            .stroke(PB.Gold.g500.opacity(0.55), lineWidth: 1.5)
                    )
                Image(systemName: "folder.badge.gearshape")
                    .font(.system(size: 34, weight: .heavy))
                    .foregroundColor(PB.Gold.g500)
                Text("LAB")
                    .font(PBType.mono(9, weight: .heavy))
                    .foregroundColor(PB.Gold.g500)
                    .offset(y: 25)
            }
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 7) {
                    PBBadge(text: "TOP SECRET", style: .gold)
                    PBBadge(text: "FRONTIER", style: .blue)
                }
                Text("Pipeline intel before it hits the mainstream feed.")
                    .font(PBType.sans(15, weight: .heavy))
                    .foregroundColor(PB.Text.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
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
