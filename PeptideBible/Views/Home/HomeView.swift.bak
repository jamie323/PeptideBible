import SwiftUI

struct HomeView: View {
    @State private var vm = PeptideListViewModel()
    @State private var showPaywall = false
    var onSelectTab: (AppTab) -> Void = { _ in }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: PBSpacing.lg) {
                    heroHeader

                    secretLabTeaser
                        .padding(.horizontal)

                    VStack(alignment: .leading, spacing: PBSpacing.md) {
                        Text(HomeScreenCopy.exploreTitle)
                            .font(PBFont.sectionTitle)
                            .foregroundStyle(PBColors.textPrimary)
                            .padding(.horizontal)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: PBSpacing.md) {
                                Button { onSelectTab(.encyclopedia) } label: {
                                    QuickActionCard(
                                        icon: "books.vertical.fill",
                                        title: "Library",
                                        subtitle: "Profiles",
                                        gradient: PBColors.bibleGradient
                                    )
                                }
                                .buttonStyle(.plain)

                                Button { onSelectTab(.goalSearch) } label: {
                                    QuickActionCard(
                                        icon: "target",
                                        title: "By Goal",
                                        subtitle: "Find a match",
                                        gradient: PBColors.goalGradient
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal)
                        }
                    }

                    // Trending
                    if !vm.trendingPeptides.isEmpty {
                        VStack(alignment: .leading, spacing: PBSpacing.md) {
                            HStack {
                                Image(systemName: "flame.fill")
                                    .font(.title2)
                                    .foregroundStyle(.orange)
                            Text("Trending Now")
                                    .font(PBFont.sectionTitle)
                                    .foregroundStyle(PBColors.textPrimary)
                                Spacer()
                            }
                            .padding(.horizontal)

                            VStack(spacing: PBSpacing.sm) {
                                ForEach(Array(vm.trendingPeptides.prefix(5).enumerated()), id: \.element.id) { index, peptide in
                                    NavigationLink(value: peptide) {
                                        TrendingRow(
                                            rank: index + 1,
                                            name: peptide.name,
                                            category: peptide.category.rawValue,
                                            trend: peptide.trendDirection
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }

                    Spacer(minLength: 120)
                }
                .padding(.top, PBSpacing.sm)
            }
            .pbSectionBackground(PBColors.homeGradient)
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: Peptide.self) { peptide in
                PeptideDetailView(peptide: peptide)
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
            .task {
                await vm.loadPeptides()
            }
        }
    }

    // MARK: - Hero

    private var heroHeader: some View {
        ZStack {
            PBColors.homeGradient
                .opacity(0.95)
                .clipShape(RoundedRectangle(cornerRadius: PBRadius.xxl))

            VStack(alignment: .leading, spacing: PBSpacing.xs) {
                Text("PEPTIDE BIBLE")
                    .font(.system(size: 12, weight: .black, design: .monospaced))
                    .tracking(1.6)
                    .foregroundStyle(PBColors.moltenGold)

                Text(HomeScreenCopy.heroTitle)
                    .font(PBFont.sectionTitle)
                    .foregroundStyle(.white)

                Text("Library, tracking, and frontier research.")
                    .font(PBFont.bodyMedium)
                    .foregroundStyle(Color.white.opacity(0.9))
            }
            .padding(.horizontal, PBSpacing.lg)
            .padding(.vertical, PBSpacing.lg)
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal)
        .pbShadow(.glow)
    }

    private var secretLabTeaser: some View {
        VStack(alignment: .leading, spacing: PBSpacing.md) {
            HStack {
                Image(systemName: "crown.fill")
                    .foregroundStyle(PBColors.moltenGold)
                Text(HomeScreenCopy.secretLabEyebrow)
                    .font(PBFont.sectionTitle)
                    .foregroundStyle(PBColors.moltenGold)
                Spacer()
            }

            VStack(alignment: .leading, spacing: PBSpacing.sm) {
                Text(HomeScreenCopy.secretLabTitle)
                    .font(.system(size: 28, weight: .heavy, design: .rounded))
                    .foregroundStyle(PBColors.textPrimary)

                Text(HomeScreenCopy.secretLabBody)
                    .font(PBFont.bodyMedium)
                    .foregroundStyle(PBColors.textSecondary)
                    .lineLimit(1)
            }

            Button {
                onSelectTab(.secretLab)
            } label: {
                HStack(spacing: 8) {
                    Text(HomeScreenCopy.secretLabCTA)
                    Spacer()
                    Image(systemName: "arrow.right.circle.fill")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(PBGoldButtonStyle())
            .padding(.top, PBSpacing.xs)
        }
        .pbCard(isPremium: true)
    }
}

struct StatTag: View {
    let label: String
    let sub: String

    var body: some View {
        VStack(spacing: 2) {
            Text(label)
                .font(PBFont.rounded(20, weight: .heavy))
                .foregroundStyle(PBColors.moltenGold)
            Text(sub)
                .font(PBFont.labelMicro)
                .foregroundStyle(PBColors.textMuted)
        }
        .padding(.vertical, PBSpacing.sm)
        .padding(.horizontal, PBSpacing.md)
        .background(PBColors.moltenGold.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: PBRadius.md))
        .overlay(
            RoundedRectangle(cornerRadius: PBRadius.md)
                .stroke(PBColors.moltenGold.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Quick Action Card

struct QuickActionCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let gradient: LinearGradient

    var body: some View {
        VStack(alignment: .leading, spacing: PBSpacing.sm) {
            ZStack {
                Circle()
                    .fill(gradient)
                    .frame(width: 64, height: 64)
                Image(systemName: icon)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
            }
            Spacer(minLength: PBSpacing.xs)
            Text(title)
                .font(PBFont.labelLarge)
                .foregroundStyle(PBColors.textPrimary)
            Text(subtitle)
                .font(PBFont.labelSmall)
                .foregroundStyle(PBColors.textSecondary)
                .lineLimit(1)
            HStack {
                Spacer()
                Image(systemName: "arrow.up.right.circle.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.72))
            }
        }
        .frame(width: 194, height: 176, alignment: .topLeading)
        .padding(PBSpacing.md)
        .background(PBColors.cardDark)
        .clipShape(RoundedRectangle(cornerRadius: PBRadius.xl))
        .overlay(
            RoundedRectangle(cornerRadius: PBRadius.xl)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .pbShadow(.medium)
    }
}

#Preview {
    HomeView()
        .preferredColorScheme(.dark)
}
