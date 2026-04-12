import SwiftUI

struct HomeView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: PBSpacing.lg) {
                    // Hero Header
                    VStack(spacing: PBSpacing.sm) {
                        Text("The Peptide Bible")
                            .font(PBFont.heroTitle)
                            .foregroundStyle(PBColors.textPrimary)

                        Text("Your definitive peptide reference")
                            .font(PBFont.bodyMedium)
                            .foregroundStyle(PBColors.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, PBSpacing.xl)
                    .background(PBColors.headerGradient)

                    // Quick Actions
                    VStack(alignment: .leading, spacing: PBSpacing.md) {
                        Text("Quick Actions")
                            .font(PBFont.sectionTitle)
                            .foregroundStyle(PBColors.textPrimary)
                            .padding(.horizontal)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: PBSpacing.md) {
                                QuickActionCard(
                                    icon: "magnifyingglass",
                                    title: "Find a Peptide",
                                    subtitle: "Search by name",
                                    color: PBColors.electricBlue
                                )
                                QuickActionCard(
                                    icon: "target",
                                    title: "By Goal",
                                    subtitle: "What do you want?",
                                    color: PBColors.bioGreen
                                )
                                QuickActionCard(
                                    icon: "flask.fill",
                                    title: "Secret Lab",
                                    subtitle: "Coming next",
                                    color: PBColors.moltenGold
                                )
                            }
                            .padding(.horizontal)
                        }
                    }

                    // Trending Section
                    TrendingPeptidesView()

                    Spacer(minLength: PBSpacing.xxl)
                }
            }
            .background(PBColors.deepSpaceNavy)
        }
    }
}

// MARK: - Quick Action Card

struct QuickActionCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: PBSpacing.sm) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text(title)
                .font(PBFont.labelMedium)
                .foregroundStyle(PBColors.textPrimary)

            Text(subtitle)
                .font(PBFont.bodySmall)
                .foregroundStyle(PBColors.textSecondary)
        }
        .frame(width: 140, alignment: .leading)
        .pbCard()
    }
}

#Preview {
    HomeView()
        .preferredColorScheme(.dark)
}
