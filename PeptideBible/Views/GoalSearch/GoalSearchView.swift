import SwiftUI

struct GoalSearchView: View {
    @State private var vm = GoalSearchViewModel()
    @State private var showPaywall = false

    private let goalColors: [String: Color] = [
        "Anti-Aging": PBColors.neonCyan,
        "Weight Loss": PBColors.goalOrange,
        "Muscle Growth": PBColors.journeyEmerald,
        "Cognitive": PBColors.bibleViolet,
        "Recovery": PBColors.electricBlue,
        "Sleep": .indigo,
        "Sexual Health": PBColors.bibleMagenta,
        "Skin & Hair": PBColors.neonCyan,
        "Longevity": PBColors.moltenGold,
        "Mood": PBColors.goalCoral,
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: PBSpacing.lg) {
                    if vm.hasSearched {
                        resultsView
                    } else {
                        searchView
                    }

                    Spacer(minLength: PBSpacing.xxl)
                }
            }
            .pbSectionBackground(PBColors.goalGradient, imageAsset: "HeroGoals")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Goal Search")
                        .font(PBFont.rounded(26, weight: .heavy))
                        .foregroundStyle(PBColors.textPrimary)
                }
            }
            .navigationDestination(for: Peptide.self) { peptide in
                PeptideDetailView(peptide: peptide)
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    // MARK: - Search View

    private var searchView: some View {
        VStack(spacing: PBSpacing.lg) {
            // Hero
            ZStack {
                PBColors.goalGradient
                    .opacity(0.95)
                    .clipShape(RoundedRectangle(cornerRadius: PBRadius.xxl))

                VStack(spacing: PBSpacing.xs) {
                    Text("GOAL SEARCH")
                        .font(.system(size: 12, weight: .black, design: .monospaced))
                        .tracking(1.6)
                        .foregroundStyle(Color.white.opacity(0.9))

                    Text("Pick a result")
                        .font(PBFont.sectionTitle)
                        .foregroundStyle(.white)
                    Text("Choose a goal and search the wider peptide database.")
                        .font(PBFont.bodyMedium)
                        .foregroundStyle(Color.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                }
                .padding(.vertical, PBSpacing.lg)
                .padding(.horizontal, PBSpacing.md)
            }
            .padding(.horizontal)
            .pbShadow(.orangeGlow)

            // Goal Grid
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: PBSpacing.md) {
                ForEach(vm.goalCategories, id: \.name) { goal in
                    GoalCard(
                        name: goal.name,
                        icon: goal.icon,
                        color: goalColors[goal.name] ?? PBColors.goalOrange,
                        isSelected: vm.selectedGoals.contains(goal.name)
                    ) {
                        vm.toggleGoal(goal.name)
                    }
                }
            }
            .padding(.horizontal)

            // Search Button
            if !vm.selectedGoals.isEmpty {
                Button {
                    Task { @MainActor in
                        await vm.search()
                    }
                } label: {
                    HStack {
                        Image(systemName: "magnifyingglass")
                        Text("Find Peptides (\(vm.selectedGoals.count) goals)")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PBPrimaryButtonStyle(gradient: PBColors.goalGradient, glow: .orangeGlow))
                .padding(.horizontal)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .animation(.spring(response: 0.4), value: vm.selectedGoals.isEmpty)
            }

            // Premium teaser
            PremiumTeaserBanner(
                title: "Unlock the wider database",
                subtitle: "Search beyond the free set and open deeper match context with Bible Pass.",
                cta: "See plans"
            ) {
                showPaywall = true
            }
            .padding(.horizontal)
        }
    }

    // MARK: - Results View

    private var resultsView: some View {
        VStack(spacing: PBSpacing.lg) {
            VStack(spacing: PBSpacing.sm) {
                Text("Recommended Peptides")
                    .font(PBFont.screenTitle)
                    .foregroundStyle(PBColors.textPrimary)
                    .multilineTextAlignment(.center)

                HStack(spacing: PBSpacing.xs) {
                    ForEach(Array(vm.selectedGoals), id: \.self) { goal in
                        Text(goal)
                            .font(PBFont.labelSmall)
                            .foregroundStyle(PBColors.goalOrange)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(PBColors.goalOrange.opacity(0.18))
                            .clipShape(Capsule())
                    }
                }

                Button {
                    vm.reset()
                } label: {
                    Text("Change Goals")
                        .font(PBFont.labelMedium)
                        .foregroundStyle(PBColors.textMuted)
                }
            }
            .padding(.top, PBSpacing.lg)
            .padding(.horizontal)

            if vm.isSearching {
                ProgressView()
                    .tint(PBColors.goalOrange)
                    .padding(.top, 40)
            } else if vm.results.isEmpty {
                VStack(spacing: PBSpacing.md) {
                    Image(systemName: "flask")
                        .font(.system(size: 50))
                        .foregroundStyle(PBColors.textMuted)
                    Text("No peptides match those goals yet")
                        .font(PBFont.bodyLarge)
                        .foregroundStyle(PBColors.textMuted)
                    Text("We're adding new peptides regularly")
                        .font(PBFont.bodyMedium)
                        .foregroundStyle(PBColors.textMuted)
                }
                .padding(.top, 40)
            } else {
                LazyVStack(spacing: PBSpacing.sm) {
                    ForEach(vm.results) { peptide in
                        NavigationLink(value: peptide) {
                            PeptideRowView(peptide: peptide)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

// MARK: - Goal Card

struct GoalCard: View {
    let name: String
    let icon: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: PBSpacing.md) {
                ZStack {
                    Circle()
                        .fill(isSelected ? Color.white.opacity(0.25) : color.opacity(0.2))
                        .frame(width: 60, height: 60)
                    Image(systemName: icon)
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(isSelected ? .white : color)
                }

                Text(name)
                    .font(PBFont.labelMedium)
                    .foregroundStyle(isSelected ? .white : PBColors.textPrimary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, PBSpacing.lg)
            .background(
                isSelected
                    ? AnyShapeStyle(LinearGradient(colors: [color, color.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    : AnyShapeStyle(PBColors.cardDark)
            )
            .clipShape(RoundedRectangle(cornerRadius: PBRadius.xl))
            .overlay(
                RoundedRectangle(cornerRadius: PBRadius.xl)
                    .stroke(isSelected ? Color.white.opacity(0.4) : color.opacity(0.25), lineWidth: 1.5)
            )
            .scaleEffect(isSelected ? 1.03 : 1)
            .animation(.spring(response: 0.3), value: isSelected)
        }
    }
}

#Preview {
    GoalSearchView()
        .preferredColorScheme(.dark)
}
