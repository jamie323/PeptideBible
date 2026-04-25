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
            PBOnboardingChrome(step: 11, total: 11, label: "Ready", onBack: onBack)
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Image(systemName: "checkmark")
                        .font(.system(size: 22, weight: .heavy))
                        .foregroundColor(PB.Semantic.ok)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(PB.Semantic.okBg)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(PB.Semantic.ok.opacity(0.30), lineWidth: 1)
                                )
                        )
                        .padding(.bottom, 8)

                    Text("Your starter library\nis ready.")
                        .font(PBType.sans(30, weight: .semibold))
                        .tracking(-0.6)
                        .foregroundColor(PB.Text.primary)
                        .lineSpacing(1)
                    Text("Three free profiles to start. Unlock the full 534 library anytime from home.")
                        .font(PBType.sans(14.5))
                        .foregroundColor(PB.Text.secondary)
                        .lineSpacing(2)

                    VStack(spacing: 10) {
                        ForEach(starters) { starter in
                            starterRow(starter)
                        }
                    }
                    .padding(.top, 22)

                    firstStepsCard.padding(.top, 14)
                }
                .padding(.horizontal, 20)
                .padding(.top, 28)
                .padding(.bottom, 150)
            }
            .scrollIndicators(.hidden)
            PBOnboardingCTABar(
                primary: "Enter Peptide Bible",
                tertiary: "Bible Pass unlocks all 534 peptides · from home",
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
                    .font(PBType.sans(14.5, weight: .semibold))
                    .foregroundColor(PB.Text.primary)
                Text(starter.sub).pbMicro()
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 0) {
                Text("\(starter.score)")
                    .font(PBType.mono(13, weight: .semibold))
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

    private var firstStepsCard: some View {
        PBCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("WHAT TO DO FIRST").pbMicro(color: PB.Accent.a300).tracking(1.2)
                VStack(alignment: .leading, spacing: 6) {
                    checklistRow(index: 1, text: "Open one of the unlocked profiles above")
                    checklistRow(index: 2, text: "Save anything you want to revisit")
                    checklistRow(index: 3, text: "Jump into Journey when you're ready to track")
                }
            }
        }
    }

    private func checklistRow(index: Int, text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text("\(index).")
                .font(PBType.mono(12, weight: .semibold))
                .foregroundColor(PB.Accent.a300)
                .frame(width: 18, alignment: .leading)
            Text(text)
                .font(PBType.sans(13))
                .foregroundColor(PB.Text.secondary)
                .lineSpacing(2)
        }
    }
}

#Preview {
    GetStartedView()
        .background(PB.Surface.bg1)
        .preferredColorScheme(.dark)
}
