import SwiftUI

// MARK: - RetatrutideTeaser (redesign v1, step 08)
// Implements `S08Pipeline` — featured-intel card with 3 metric tiles.

struct RetatrutideTeaser: View {
    var onNext: () -> Void = {}
    var onBack: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            PBOnboardingChrome(step: 8, total: 11, label: "Pipeline", onBack: onBack, onSkip: onNext)
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text("RESEARCH WATCH").pbEyebrow()
                    Text("We follow the peptides\nbefore they land.")
                        .font(PBType.sans(30, weight: .semibold))
                        .tracking(-0.6)
                        .foregroundColor(PB.Text.primary)
                        .lineSpacing(1)
                        .padding(.top, 6)
                    Text("Emerging compounds and late-stage trials, framed as educational tracking — never medical guidance.")
                        .font(PBType.sans(14.5))
                        .foregroundColor(PB.Text.secondary)
                        .lineSpacing(2)

                    featuredCard.padding(.top, 22)
                }
                .padding(.horizontal, 20)
                .padding(.top, 28)
                .padding(.bottom, 120)
            }
            .scrollIndicators(.hidden)
            PBOnboardingCTABar(primary: "Continue", onPrimary: onNext)
        }
    }

    private var featuredCard: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: PB.Radius.lg)
                .fill(PB.Surface.bg3)
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.lg)
                        .stroke(PB.Hairline.regular, lineWidth: 1)
                )
            RadialGradient(
                colors: [PB.Accent.a500.opacity(0.2), .clear],
                center: .topTrailing,
                startRadius: 0,
                endRadius: 140
            )
            .clipShape(RoundedRectangle(cornerRadius: PB.Radius.lg))
            .allowsHitTesting(false)

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    HStack(spacing: 4) {
                        Circle().fill(PB.Accent.a300).frame(width: 5, height: 5)
                        Text("FEATURED INTEL").pbMicro(color: PB.Accent.a300).tracking(1.2)
                    }
                    Spacer()
                    PBBadge(text: "New", style: .ok)
                }
                .padding(.bottom, 4)
                Text("Retatrutide")
                    .font(PBType.sans(24, weight: .semibold))
                    .tracking(-0.5)
                    .foregroundColor(PB.Text.primary)
                Text("GLP-1 / GIP / glucagon triple-agonist · Eli Lilly")
                    .font(PBType.sans(12))
                    .foregroundColor(PB.Text.tertiary)
                Text("Drawing attention for 24% mean body-weight reduction in Phase 2 trials. We track notable pipeline names like this for educational context.")
                    .font(PBType.sans(13))
                    .foregroundColor(PB.Text.secondary)
                    .lineSpacing(2)
                    .padding(.top, 6)

                HStack(spacing: 8) {
                    statTile(value: "24%", label: "Reported", color: PB.Semantic.ok)
                    statTile(value: "Phase 3", label: "Stage", color: PB.Accent.a300)
                    statTile(value: "Watch", label: "Type", color: PB.Gold.g500)
                }
                .padding(.top, 6)
            }
            .padding(18)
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
