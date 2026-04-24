import SwiftUI

// MARK: - WelcomeView (redesign v1, step 01)
// Implements `S01Welcome` from Onboarding.jsx — quiet research monogram,
// evidence-orbit dots, balanced title, three status badges.

struct WelcomeView: View {
    var onNext: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            PBOnboardingChrome(step: 1, total: 11, label: "Welcome")
            content
            PBOnboardingCTABar(primary: "Begin", tertiary: "Takes about 60 seconds", onPrimary: onNext)
        }
    }

    private var content: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            monogram.padding(.bottom, 32)
            Text("Peptide Bible").pbEyebrow().padding(.bottom, 8)
            Text("A reference library\nfor peptides.")
                .font(PBType.sans(32, weight: .semibold))
                .tracking(-0.7)
                .foregroundColor(PB.Text.primary)
                .multilineTextAlignment(.center)
                .lineSpacing(2)
            Text("Evidence-graded profiles, dosing protocols, and tracking — built for people who read papers before they read reddit.")
                .font(PBType.sans(15))
                .foregroundColor(PB.Text.secondary)
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .frame(maxWidth: 300)
                .padding(.top, 10)

            HStack(spacing: 8) {
                PBBadge(text: "534 peptides", style: .neutral)
                PBBadge(text: "Evidence-graded", style: .ok)
                PBBadge(text: "Bible Pass", style: .gold)
            }
            .padding(.top, 28)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 24)
    }

    private var monogram: some View {
        ZStack {
            Circle()
                .stroke(PB.Accent.a500.opacity(0.28), lineWidth: 1)
                .frame(width: 124, height: 124)
            Circle()
                .fill(
                    RadialGradient(
                        colors: [PB.Accent.bg2, .clear],
                        center: .init(x: 0.5, y: 0.3),
                        startRadius: 0,
                        endRadius: 60
                    )
                )
                .frame(width: 96, height: 96)
            Image(systemName: "book.closed")
                .font(.system(size: 42, weight: .regular))
                .foregroundColor(PB.Accent.a300)
            ForEach(0..<4, id: \.self) { i in
                let ang = Double(i) * 90 - 45
                let r: CGFloat = 68
                let x = cos(ang * .pi / 180) * r
                let y = sin(ang * .pi / 180) * r
                Circle()
                    .fill(PB.Accent.a300)
                    .frame(width: 6, height: 6)
                    .shadow(color: PB.Accent.a500, radius: 8)
                    .opacity(i < 3 ? 1 : 0.3)
                    .offset(x: x, y: y)
            }
        }
    }
}

#Preview {
    WelcomeView()
        .background(PB.Surface.bg1)
        .preferredColorScheme(.dark)
}
