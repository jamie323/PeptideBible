import SwiftUI

// MARK: - GetStartedView (redesign v1, step 11)
// Implements `S11Ready` — 3 free-tier peptide cards + "What to do first"
// checklist card + primary CTA with tertiary Bible-Pass hint.

struct GetStartedView: View {
    var onNext: () -> Void = {}
    var onBack: () -> Void = {}

    private struct Starter: Identifiable {
        let id = UUID()
        let name: String
        let sub: String
        let score: Int
        let icon: String
    }

    private var starters: [Starter] { [
        Starter(name: "BPC-157", sub: "Recovery & Healing", score: 74, icon: "heart"),
        Starter(name: "GHK-Cu", sub: "Anti-Aging & Skin", score: 68, icon: "sparkles"),
        Starter(name: "Semaglutide", sub: "Weight Loss", score: 96, icon: "flame")
    ] }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingStep(
                step: 11,
                label: "Ready",
                title: "Your starter library is ready.",
                onBack: onBack
            ) {
                VStack(spacing: PB.Space.s3) {
                    ForEach(starters) { starter in
                        starterRow(starter)
                    }
                }
            }
            PBOnboardingCTABar(
                primary: "Enter the Bible",
                onPrimary: onNext
            )
        }
    }

    private func starterRow(_ starter: Starter) -> some View {
        HStack(spacing: 12) {
            Image(systemName: starter.icon)
                .font(.system(size: 18, weight: .regular))
                .foregroundColor(PB.Accent.a300)
                .frame(width: 40, height: 40)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(PB.Accent.bg)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(PB.Accent.a500.opacity(0.25), lineWidth: 1)
                        )
                )
            VStack(alignment: .leading, spacing: 2) {
                Text(starter.name)
                    .font(PBType.title3)
                    .foregroundColor(PB.Text.primary)
                Text(starter.sub)
                    .font(PBType.bodySmall)
                    .foregroundColor(PB.Text.secondary)
                    .lineLimit(1)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 0) {
                Text("\(starter.score)")
                    .font(PBType.mono(17, weight: .semibold))
                    .foregroundColor(PB.Semantic.ok)
                Text("EV").pbMicro()
            }
            PBBadge(text: "FREE", style: .ok)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Surface.bg3)
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.md)
                        .stroke(PB.Hairline.regular, lineWidth: 1)
                )
        )
    }
}

#Preview {
    GetStartedView()
        .background(PB.Surface.bg1)
        .preferredColorScheme(.dark)
}
