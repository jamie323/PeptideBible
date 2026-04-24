import SwiftUI

// MARK: - GoalSearchView (redesign v2)
// Implements `design-handoff/.../Phase 2 - Goal Search.html` / `GoalSearch.jsx`.
// Pre-redesign layout preserved in `GoalSearchView.swift.bak`.
//
// 3×4 goal grid (square tiles), live match preview below, sticky CTA.

struct GoalSearchView: View {
    @State private var vm = GoalSearchViewModel()
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            ZStack {
                PB.Surface.bg1.ignoresSafeArea()
                scrollContent
                PBStickyBottomCTA { ctaContent }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Peptide.self) { PeptideDetailView(peptide: $0) }
        }
    }

    // MARK: - Scroll content

    private var scrollContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                goalGrid
                if !matches.isEmpty { matchesSection }
                Color.clear.frame(height: 140)
            }
            .padding(.horizontal, PB.Space.s4)
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("— BY GOAL").pbMicro()
            Text("What are you working on?")
                .font(PBType.sans(28, weight: .semibold))
                .tracking(-0.7)
                .foregroundColor(PB.Text.primary)
            Text("Pick outcomes that matter to you. We'll show peptides with the strongest evidence for each, ranked.")
                .font(PBType.sans(13.5))
                .foregroundColor(PB.Text.secondary)
                .lineSpacing(2)
        }
        .padding(.top, 16)
        .padding(.bottom, 22)
    }

    // MARK: - Goal grid (3×n)

    private var goalGrid: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3),
            spacing: 8
        ) {
            ForEach(vm.goalCategories, id: \.name) { goal in
                goalTile(goal: goal)
            }
        }
    }

    private func goalTile(goal: (name: String, icon: String, emoji: String)) -> some View {
        let isOn = vm.selectedGoals.contains(goal.name)
        let count = peptideCount(for: goal.name)
        return Button { vm.toggleGoal(goal.name) } label: {
            VStack(alignment: .leading, spacing: 0) {
                Image(systemName: goal.icon)
                    .font(.system(size: 20, weight: .regular))
                    .foregroundColor(isOn ? PB.Accent.a300 : PB.Text.tertiary)
                Spacer(minLength: 0)
                VStack(alignment: .leading, spacing: 3) {
                    Text(goal.name)
                        .font(PBType.sans(12, weight: .semibold))
                        .tracking(-0.1)
                        .foregroundColor(isOn ? PB.Text.primary : PB.Text.secondary)
                        .lineLimit(2)
                    Text("\(count) PEPTIDES")
                        .font(PBType.mono(9))
                        .tracking(1.0)
                        .foregroundColor(PB.Text.quaternary)
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, minHeight: 96, alignment: .topLeading)
            .aspectRatio(1, contentMode: .fit)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.md)
                    .fill(isOn ? PB.Accent.bg : PB.Surface.bg3)
                    .overlay(
                        RoundedRectangle(cornerRadius: PB.Radius.md)
                            .stroke(isOn ? PB.Accent.a500.opacity(0.45) : PB.Hairline.regular, lineWidth: 1)
                    )
            )
            .overlay(alignment: .topTrailing) {
                if isOn {
                    Image(systemName: "checkmark")
                        .font(.system(size: 9, weight: .heavy))
                        .foregroundColor(PB.Surface.bg0)
                        .frame(width: 16, height: 16)
                        .background(Circle().fill(PB.Accent.a500))
                        .padding(6)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func peptideCount(for goalName: String) -> Int {
        // Rough lookup via the static mapping — mirrors the VM's category
        // resolution without triggering a search.
        let categories = GoalSearchViewModel.matchingCategories(for: [goalName])
        return SupabaseService.shared.peptides.filter { categories.contains($0.category) }.count
    }

    // MARK: - Matches preview

    private var matches: [Peptide] {
        let categories = GoalSearchViewModel.matchingCategories(for: vm.selectedGoals)
        return SupabaseService.shared.peptides
            .filter { categories.contains($0.category) }
            .sorted { $0.evidenceScore > $1.evidenceScore }
            .prefix(4)
            .map { $0 }
    }

    private var matchesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("— \(matches.count) MATCH\(matches.count > 1 ? "ES" : "")").pbMicro()
                Spacer()
                Text("PREVIEW").pbMicro(color: PB.Accent.a300)
            }
            VStack(spacing: 6) {
                ForEach(matches) { peptide in
                    NavigationLink(value: peptide) { matchRow(peptide: peptide) }
                        .buttonStyle(.plain)
                }
            }
        }
        .padding(.top, 22)
    }

    private func matchRow(peptide: Peptide) -> some View {
        HStack(spacing: 12) {
            Text("\(peptide.evidenceScore)")
                .font(PBType.mono(15, weight: .semibold))
                .foregroundColor(peptide.evidenceScore >= 75 ? PB.Semantic.ok : PB.Accent.a300)
                .frame(width: 36, alignment: .leading)
            VStack(alignment: .leading, spacing: 1) {
                Text(peptide.name)
                    .font(PBType.sans(13.5, weight: .semibold))
                    .foregroundColor(PB.Text.primary)
                Text(peptide.category.rawValue).pbMicro()
            }
            Spacer()
            Image(systemName: "arrow.right")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(PB.Text.tertiary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }

    // MARK: - CTA

    private var ctaContent: some View {
        Button {
            Task { await vm.search() }
            // If search triggers full results view, a future iteration can
            // navigate into a dedicated results screen. For now, preview below.
        } label: {
            Text("Show \(matches.count) matches →")
        }
        .buttonStyle(PBSolidButtonStyle(tone: .accent))
        .disabled(vm.selectedGoals.isEmpty)
        .opacity(vm.selectedGoals.isEmpty ? 0.5 : 1)
    }
}
