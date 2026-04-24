import SwiftUI

// MARK: - PeptideListView (redesign v2)
// Implements `design-handoff/.../Phase 2 - Encyclopedia v2.html` / `EncyclopediaV2.jsx`.
// Pre-redesign layout preserved in `PeptideListView.swift.bak`.
//
// Dense 60pt list rows, sticky glass header with search, category-chip row
// (with counts), and a mono tier filter row. Tier is derived from
// `Peptide.evidenceBand` since the model doesn't store an explicit A/B/C.

struct PeptideListView: View {
    @State private var vm = PeptideListViewModel()
    @State private var showPaywall = false
    @State private var tierFilter: Tier = .all

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                PB.Surface.bg1.ignoresSafeArea()
                scrollList
                stickyHeader
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Peptide.self) { PeptideDetailView(peptide: $0) }
        }
        .task { await vm.loadPeptides() }
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }

    // MARK: - Derived data

    private var shownPeptides: [Peptide] {
        let base = vm.filteredPeptides
        return tierFilter == .all ? base : base.filter { tier(for: $0) == tierFilter }
    }

    private func tier(for peptide: Peptide) -> Tier {
        switch peptide.evidenceBand {
        case .approvedHumanUse, .lateStageClinical: return .a
        case .midStageClinical, .earlyStageClinical: return .b
        case .preclinical, .unclear: return .c
        }
    }

    private func categoryCount(_ category: PeptideCategory?) -> Int {
        guard let category else { return vm.peptides.count }
        return vm.peptides.filter { $0.category == category }.count
    }

    // MARK: - Sticky header

    private var stickyHeader: some View {
        VStack(spacing: 0) {
            headerRow
            categoryChipsRow
            tierRow
        }
        .background(
            ZStack {
                PB.Surface.bg1.opacity(0.85)
                Rectangle().fill(.ultraThinMaterial)
            }
            .ignoresSafeArea(edges: .top)
        )
        .overlay(alignment: .bottom) {
            Rectangle().fill(PB.Hairline.regular).frame(height: 1)
        }
    }

    private var headerRow: some View {
        HStack(alignment: .firstTextBaseline, spacing: PB.Space.s2) {
            Text("Encyclopedia")
                .font(PBType.sans(18, weight: .semibold))
                .tracking(-0.25)
                .foregroundColor(PB.Text.primary)
            Text("\(vm.peptides.count) · \(dateLabel)").pbMicro()
            Spacer()
            searchPill
        }
        .padding(.horizontal, PB.Space.s4)
        .padding(.top, 10)
        .padding(.bottom, 6)
    }

    private var dateLabel: String {
        Date.now.formatted(.dateTime.month(.abbreviated).day()).uppercased()
    }

    private var searchPill: some View {
        Button { /* TODO: open search field inline */ } label: {
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(PB.Text.tertiary)
                Text("Search…")
                    .font(PBType.sans(12))
                    .foregroundColor(PB.Text.tertiary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .frame(width: 160, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.sm)
                    .fill(PB.Surface.bg3)
                    .overlay(RoundedRectangle(cornerRadius: PB.Radius.sm).stroke(PB.Hairline.regular, lineWidth: 1))
            )
        }
        .buttonStyle(.plain)
    }

    private var categoryChipsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 4) {
                categoryChip(nil, label: "All")
                ForEach(PeptideCategory.allCases, id: \.self) { cat in
                    categoryChip(cat, label: cat.rawValue)
                }
            }
            .padding(.horizontal, PB.Space.s4)
        }
        .padding(.vertical, 4)
    }

    private func categoryChip(_ category: PeptideCategory?, label: String) -> some View {
        let isOn = vm.selectedCategory == category
        return Button { vm.selectCategory(category) } label: {
            HStack(spacing: 4) {
                Text(label)
                    .font(PBType.sans(11, weight: .medium))
                Text("\(categoryCount(category))")
                    .font(PBType.mono(9))
                    .foregroundColor(isOn ? PB.Accent.a300 : PB.Text.quaternary)
            }
            .foregroundColor(isOn ? PB.Accent.a300 : PB.Text.secondary)
            .padding(.horizontal, 10)
            .frame(height: 26)
            .background(
                Capsule()
                    .fill(isOn ? PB.Accent.bg : Color.clear)
                    .overlay(
                        Capsule().stroke(
                            isOn ? PB.Accent.a500.opacity(0.40) : PB.Hairline.regular,
                            lineWidth: 1
                        )
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private var tierRow: some View {
        HStack(spacing: 3) {
            ForEach(Tier.allCases, id: \.self) { t in
                tierChip(t)
            }
            Spacer()
        }
        .padding(.horizontal, PB.Space.s4)
        .padding(.bottom, 8)
    }

    private func tierChip(_ t: Tier) -> some View {
        let isOn = tierFilter == t
        return Button { tierFilter = t } label: {
            Text(t.label)
                .font(PBType.mono(10, weight: .semibold))
                .tracking(0.8)
                .textCase(.uppercase)
                .foregroundColor(isOn ? PB.Text.primary : PB.Text.tertiary)
                .padding(.horizontal, 8)
                .frame(height: 22)
                .background(
                    RoundedRectangle(cornerRadius: PB.Radius.xs)
                        .fill(isOn ? PB.Surface.bg4 : Color.clear)
                        .overlay(
                            RoundedRectangle(cornerRadius: PB.Radius.xs)
                                .stroke(isOn ? PB.Hairline.stronger : Color.clear, lineWidth: 1)
                        )
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Scrolling list

    private var scrollList: some View {
        ScrollView {
            VStack(spacing: 0) {
                Color.clear.frame(height: stickyHeaderHeight)
                sortHeader
                ForEach(shownPeptides) { peptide in
                    NavigationLink(value: peptide) {
                        PeptideListRow(peptide: peptide, tier: tier(for: peptide))
                    }
                    .buttonStyle(.plain)
                }
                unlockFooter
                Color.clear.frame(height: 40)
            }
            .padding(.horizontal, PB.Space.s4)
        }
        .scrollIndicators(.hidden)
    }

    private var stickyHeaderHeight: CGFloat {
        // header 36 + chips 34 + tier 30 + insets ≈ 108
        108
    }

    private var sortHeader: some View {
        HStack {
            Text("\(shownPeptides.count) shown · sorted by evidence").pbMicro()
            Spacer()
            Text("EV ↓").pbMicro(color: PB.Accent.a300)
        }
        .padding(.vertical, 4)
    }

    private var unlockFooter: some View {
        let lockedCount = vm.peptides.filter { !$0.isFree }.count
        return Button { showPaywall = true } label: {
            HStack(spacing: PB.Space.s2) {
                Image(systemName: "lock")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(PB.Gold.g500)
                    .frame(width: 20)
                Text("\(lockedCount) more · Bible Pass")
                    .font(PBType.sans(11.5))
                    .foregroundColor(PB.Text.secondary)
                Spacer()
                Text("UNLOCK →").pbMicro(color: PB.Gold.g500).tracking(1.2)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.sm)
                    .fill(PB.Gold.g500.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: PB.Radius.sm)
                            .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                            .foregroundColor(PB.Gold.g500.opacity(0.28))
                    )
            )
        }
        .buttonStyle(.plain)
        .padding(.vertical, 12)
    }

    // MARK: - Tier enum

    enum Tier: String, CaseIterable {
        case all, a, b, c, research, clinical

        var label: String {
            switch self {
            case .all: return "All tiers"
            case .a: return "A"
            case .b: return "B"
            case .c: return "C"
            case .research: return "Research"
            case .clinical: return "Clinical"
            }
        }
    }
}

// MARK: - PeptideListRow

private struct PeptideListRow: View {
    let peptide: Peptide
    let tier: PeptideListView.Tier

    private var scoreColor: Color {
        if peptide.evidenceScore >= 75 { return PB.Semantic.ok }
        if peptide.evidenceScore >= 55 { return PB.Accent.a300 }
        return PB.Semantic.warn
    }

    private var tierColor: Color {
        switch tier {
        case .a: return PB.Semantic.ok
        case .b: return PB.Accent.a300
        default: return PB.Text.tertiary
        }
    }

    private var mechanism: String {
        peptide.benefits.first ?? "—"
    }

    private var trendLabel: String {
        switch peptide.trendDirection {
        case .up: return "↑"
        case .down: return "↓"
        case .stable: return "→"
        }
    }

    private var trendColor: Color {
        switch peptide.trendDirection {
        case .up: return PB.Semantic.ok
        case .down: return PB.Semantic.err
        case .stable: return PB.Text.tertiary
        }
    }

    var body: some View {
        HStack(spacing: 8) {
            Text("\(peptide.evidenceScore)")
                .font(PBType.mono(16, weight: .semibold))
                .tracking(-0.2)
                .foregroundColor(scoreColor)
                .frame(width: 36, alignment: .trailing)

            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 5) {
                    Text(peptide.name)
                        .font(PBType.sans(13.5, weight: .semibold))
                        .tracking(-0.1)
                        .foregroundColor(PB.Text.primary)
                        .lineLimit(1)
                    if peptide.isFree {
                        freeBadge
                    } else {
                        Image(systemName: "lock")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundColor(PB.Gold.g500)
                    }
                }
                Text("\(peptide.category.rawValue.uppercased()) · \(mechanism)")
                    .font(PBType.mono(9))
                    .tracking(1.0)
                    .foregroundColor(PB.Text.tertiary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Text(tier == .all ? "—" : tier.label)
                .font(PBType.mono(10, weight: .semibold))
                .tracking(1.0)
                .textCase(.uppercase)
                .foregroundColor(tierColor)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.xs)
                        .stroke(tierColor.opacity(0.35), lineWidth: 1)
                )

            Text(trendLabel)
                .font(PBType.mono(10))
                .foregroundColor(trendColor)
                .frame(minWidth: 20, alignment: .trailing)

            Image(systemName: "arrow.right")
                .font(.system(size: 9, weight: .semibold))
                .foregroundColor(PB.Text.quaternary)
        }
        .padding(.horizontal, 10)
        .frame(height: 60)
        .overlay(alignment: .bottom) {
            Rectangle().fill(PB.Hairline.regular).frame(height: 1)
        }
    }

    private var freeBadge: some View {
        Text("FREE")
            .font(PBType.mono(8, weight: .heavy))
            .tracking(1.0)
            .foregroundColor(PB.Semantic.ok)
            .padding(.horizontal, 4)
            .padding(.vertical, 1)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.xs)
                    .fill(PB.Semantic.okBg)
                    .overlay(
                        RoundedRectangle(cornerRadius: PB.Radius.xs)
                            .stroke(PB.Semantic.ok.opacity(0.30), lineWidth: 1)
                    )
            )
    }
}
