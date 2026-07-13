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
            PBOnboardingCTABar(primary: "Enter the Bible", onPrimary: onNext)
        }
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: PB.Space.s6) {
                Spacer(minLength: 8)
                AnimatedWelcome {
                    AppLogoHeader(
                        title: "Peptide Bible",
                        subtitle: "Search. Check. Track."
                    )
                }
                .frame(height: 230)

                VStack(spacing: PB.Space.s3) {
                    featureCard(title: "Search Peptides", subtitle: "Fast lookup", icon: "magnifyingglass", accent: PB.Accent.a300)
                    featureCard(title: "Check Evidence", subtitle: "Evidence-rated vs experimental", icon: "checkmark.seal.fill", accent: PB.Semantic.ok)
                    featureCard(title: "Latest Discoveries", subtitle: "Secret Lab", icon: "scope", accent: PB.Gold.g500)
                }
            }
            .padding(.horizontal, PB.Space.s5)
            .padding(.top, PB.Space.s5)
            .padding(.bottom, 140)
        }
        .scrollIndicators(.hidden)
    }

    private func featureCard(title: String, subtitle: String, icon: String, accent: Color) -> some View {
        HStack(spacing: PB.Space.s3) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .heavy))
                .foregroundColor(accent)
                .frame(width: 48, height: 48)
                .background(Circle().fill(accent.opacity(0.16)))

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(PBType.title3)
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(PBType.bodySmall)
                    .foregroundColor(PB.Text.primary)
            }
            Spacer()
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 19, weight: .heavy))
                .foregroundColor(accent)
        }
        .padding(PB.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [accent.opacity(0.15), PB.Surface.bg3],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                        .stroke(accent.opacity(0.30), lineWidth: 1)
                )
        )
    }
}

#Preview {
    WelcomeView()
        .background(PB.Surface.bg1)
        .preferredColorScheme(.dark)
}
