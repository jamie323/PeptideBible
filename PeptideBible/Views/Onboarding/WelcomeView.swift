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
                        subtitle: "Search. Check evidence. Track."
                    )
                }
                .frame(height: 230)

                VStack(spacing: PB.Space.s3) {
                    PrimaryActionCard(title: "Search Peptides", subtitle: "Fast lookup", icon: "magnifyingglass", action: onNext)
                    PrimaryActionCard(title: "Check Evidence", subtitle: "Proven vs experimental", icon: "checkmark.seal.fill", accent: PB.Semantic.ok, action: onNext)
                    PrimaryActionCard(title: "Latest Discoveries", subtitle: "Frontier Radar", icon: "scope", accent: PB.Gold.g500, action: onNext)
                }
            }
            .padding(.horizontal, PB.Space.s5)
            .padding(.top, PB.Space.s5)
            .padding(.bottom, 140)
        }
        .scrollIndicators(.hidden)
    }
}

#Preview {
    WelcomeView()
        .background(PB.Surface.bg1)
        .preferredColorScheme(.dark)
}
