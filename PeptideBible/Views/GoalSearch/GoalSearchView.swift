import SwiftUI

// MARK: - GoalSearchView (redesign v2)
// Implements `design-handoff/.../Phase 2 - Goal Search.html` / `GoalSearch.jsx`.
// Legacy goal route retained for screenshots/deep links; primary discovery lives in PeptideDex.
//
// Discovery wizard: goal first, evidence comfort second, full results after CTA.

struct GoalSearchView: View {
    @State private var vm = GoalSearchViewModel()
    @State private var peptides: [Peptide] = []
    @State private var path: [DiscoveryRoute] = []
    @State private var sortMode: PeptideSortMode = .mostDiscussed

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                PB.Surface.bg1.ignoresSafeArea()
                scrollContent
                PBStickyBottomCTA { ctaContent }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: DiscoveryRoute.self) { route in
                switch route {
                case .results:
                    GoalResultsView(
                        selectedGoals: Array(vm.selectedGoals).sorted(),
                        evidencePreference: vm.evidencePreference,
                        peptides: allMatches
                    ) { peptide in
                        path.append(.peptide(peptide))
                    }
                case .peptide(let peptide):
                    PeptideDetailView(peptide: peptide)
                }
            }
        }
        .task {
            await SupabaseService.shared.fetchPeptides()
            peptides = SupabaseService.shared.peptides
        }
    }

    // MARK: - Scroll content

    private var scrollContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                modeRail
                goalGrid
                evidenceWizard
                    .padding(.top, 18)
                if !previewMatches.isEmpty { matchesSection }
                Color.clear.frame(height: 140)
            }
            .padding(.horizontal, PB.Space.s4)
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("— DISCOVER").pbMicro(color: PB.Accent.a300)
            Text("Browse by goal.")
                .font(PBType.title1)
                .tracking(-0.8)
                .foregroundColor(PB.Text.primary)
            Text("Ranked matches across the full library.")
                .font(PBType.body)
                .foregroundColor(PB.Text.secondary)
        }
        .padding(.top, 16)
        .padding(.bottom, 22)
    }

    // MARK: - Goal grid

    private var goalGrid: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 2),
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
            HStack(spacing: 10) {
                Image(systemName: goal.icon)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(isOn ? PB.Accent.a300 : PB.Text.tertiary)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(isOn ? PB.Accent.bg : PB.Surface.bg4))

                VStack(alignment: .leading, spacing: 3) {
                    Text(goal.name)
                        .font(PBType.title3)
                        .tracking(-0.1)
                        .foregroundColor(isOn ? PB.Text.primary : PB.Text.secondary)
                        .lineLimit(2)
                    Text("\(count) PEPTIDES")
                        .font(PBType.mono(11))
                        .tracking(1.0)
                        .foregroundColor(PB.Text.tertiary)
                }

                Spacer(minLength: 0)

                if isOn {
                    Image(systemName: "checkmark")
                        .font(.system(size: 9, weight: .heavy))
                        .foregroundColor(PB.Surface.bg0)
                        .frame(width: 16, height: 16)
                        .background(Circle().fill(PB.Accent.a500))
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, minHeight: 92, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.md)
                    .fill(isOn ? PB.Accent.bg : PB.Surface.bg3)
                    .overlay(
                        RoundedRectangle(cornerRadius: PB.Radius.md)
                            .stroke(isOn ? PB.Accent.a500.opacity(0.45) : PB.Hairline.regular, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private func peptideCount(for goalName: String) -> Int {
        // Rough lookup via the static mapping — mirrors the VM's category
        // resolution without triggering a search.
        let categories = GoalSearchViewModel.matchingCategories(for: [goalName])
        return peptides.filter { categories.contains($0.category) }.count
    }

    // MARK: - Evidence wizard

    private var evidenceWizard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Evidence comfort")
                .font(PBType.title3)
                .foregroundColor(PB.Text.primary)
            HStack(spacing: 6) {
                ForEach(GoalSearchViewModel.EvidencePreference.allCases, id: \.self) { preference in
                    evidenceChip(preference)
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }

    private func evidenceChip(_ preference: GoalSearchViewModel.EvidencePreference) -> some View {
        let isOn = vm.evidencePreference == preference
        return Button { vm.evidencePreference = preference } label: {
            Text(preference.label)
                .font(PBType.label)
                .foregroundColor(isOn ? PB.Surface.bg0 : PB.Text.secondary)
                .frame(maxWidth: .infinity)
                .frame(height: 42)
                .background(
                    Capsule()
                        .fill(isOn ? PB.Accent.a300 : PB.Surface.bg4)
                        .overlay(Capsule().stroke(isOn ? Color.clear : PB.Hairline.regular, lineWidth: 1))
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Matches preview

    private var allMatches: [Peptide] {
        sortMode.sort(
            GoalSearchViewModel.matches(
                for: vm.selectedGoals,
                in: peptides,
                evidencePreference: vm.evidencePreference
            )
        )
    }

    private var previewMatches: [Peptide] {
        Array(allMatches.prefix(5))
    }

    private var matchesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("— \(allMatches.count) MATCH\(allMatches.count == 1 ? "" : "ES")").pbMicro()
                Spacer()
                Text("PREVIEW").pbMicro(color: PB.Accent.a300)
            }
            VStack(spacing: 6) {
                ForEach(previewMatches) { peptide in
                    Button { path.append(.peptide(peptide)) } label: {
                        matchRow(peptide: peptide)
                    }
                        .buttonStyle(.plain)
                }
            }
        }
        .padding(.top, 22)
    }

    private var modeRail: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(PeptideSortMode.allCases, id: \.self) { mode in
                    Button { sortMode = mode } label: {
                        HStack(spacing: 5) {
                            Text(mode.shortLabel)
                                .font(PBType.mono(10, weight: .heavy))
                                .tracking(0.8)
                            Text(mode.label)
                                .font(PBType.label)
                        }
                        .foregroundColor(sortMode == mode ? PB.Surface.bg0 : PB.Text.secondary)
                        .padding(.horizontal, 10)
                        .frame(height: 34)
                        .background(
                            Capsule()
                                .fill(sortMode == mode ? PB.Gold.g500 : PB.Surface.bg3)
                                .overlay(Capsule().stroke(sortMode == mode ? Color.clear : PB.Hairline.regular, lineWidth: 1))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.bottom, PB.Space.s3)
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
                FlowRow(spacing: 4) {
                    ForEach(PeptideDiscoveryEngine.matchReasons(for: peptide, goals: Array(vm.selectedGoals).sorted()).prefix(3), id: \.self) { reason in
                        Text(reason)
                            .font(PBType.mono(8, weight: .semibold))
                            .tracking(0.6)
                            .foregroundColor(PB.Accent.a300)
                            .padding(.horizontal, 5)
                            .frame(height: 18)
                            .background(Capsule().fill(PB.Accent.bg))
                    }
                }
            }
            Spacer()
            Text(statusLabel(for: peptide))
                .pbMicro(color: statusColor(for: peptide))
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
            path.append(.results)
        } label: {
            Text(vm.selectedGoals.isEmpty ? "Pick a goal" : "Show \(allMatches.count) matches →")
        }
        .buttonStyle(PBSolidButtonStyle(tone: .accent))
        .disabled(vm.selectedGoals.isEmpty)
        .opacity(vm.selectedGoals.isEmpty ? 0.5 : 1)
    }

    private enum DiscoveryRoute: Hashable {
        case results
        case peptide(Peptide)
    }

    private func statusLabel(for peptide: Peptide) -> String {
        switch peptide.verificationStatus {
        case .verified: "VERIFIED"
        case .partiallyVerified: "PARTIAL"
        case .draft: "WATCH"
        case .blocked: "CAUTION"
        }
    }

    private func statusColor(for peptide: Peptide) -> Color {
        switch peptide.verificationStatus {
        case .verified: PB.Semantic.ok
        case .partiallyVerified: PB.Accent.a300
        case .draft: PB.Semantic.warn
        case .blocked: PB.Semantic.err
        }
    }
}
