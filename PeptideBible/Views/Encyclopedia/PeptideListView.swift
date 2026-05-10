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
    @FocusState private var isSearchFocused: Bool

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
        vm.filteredPeptides
    }

    private func categoryCount(_ category: PeptideCategory?) -> Int {
        vm.categoryCount(category)
    }

    private var catalogCount: Int {
        vm.peptides.isEmpty ? PeptideCatalog.shippedCount : vm.peptides.count
    }

    // MARK: - Sticky header

    private var stickyHeader: some View {
        VStack(spacing: 0) {
            headerRow
            sortModeRow
            categoryChipsRow
            evidenceFilterRow
            routeTokenRow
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
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: PB.Space.s2) {
                Text("Peptidex")
                    .font(PBType.title1)
                    .tracking(-0.25)
                    .foregroundColor(PB.Text.primary)
                Text("\(catalogCount) cards").pbMicro(color: PB.Gold.g500)
                Spacer()
            }
            searchPill
        }
        .padding(.horizontal, PB.Space.s4)
        .safeAreaPadding(.top, PB.Space.s2)
        .padding(.top, 8)
        .padding(.bottom, 5)
    }

    private var dateLabel: String {
        Date.now.formatted(.dateTime.month(.abbreviated).day()).uppercased()
    }

    private var searchPill: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(PB.Text.tertiary)

            TextField("Search names, goals, routes", text: $vm.searchText)
                .font(PBType.body)
                .foregroundColor(PB.Text.primary)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .focused($isSearchFocused)

            if !vm.searchText.isEmpty {
                Button {
                    vm.searchText = ""
                    isSearchFocused = false
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(PB.Text.quaternary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.sm)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.sm).stroke(PB.Hairline.regular, lineWidth: 1))
        )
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
        .padding(.vertical, 3)
    }

    private var sortModeRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(PeptideSortMode.allCases, id: \.self) { mode in
                    sortModeChip(mode)
                }
            }
            .padding(.horizontal, PB.Space.s4)
        }
        .padding(.vertical, 3)
    }

    private func sortModeChip(_ mode: PeptideSortMode) -> some View {
        let isOn = vm.sortMode == mode
        return Button { vm.sortMode = mode } label: {
            HStack(spacing: 5) {
                Text(mode.shortLabel)
                    .font(PBType.mono(10, weight: .heavy))
                    .tracking(0.8)
                Text(mode.label)
                    .font(PBType.label)
            }
            .foregroundColor(isOn ? PB.Surface.bg0 : PB.Text.secondary)
            .padding(.horizontal, 10)
            .frame(height: 34)
            .background(
                Capsule()
                    .fill(isOn ? PB.Gold.g500 : PB.Surface.bg3)
                    .overlay(Capsule().stroke(isOn ? Color.clear : PB.Hairline.regular, lineWidth: 1))
            )
        }
        .buttonStyle(.plain)
    }

    private func categoryChip(_ category: PeptideCategory?, label: String) -> some View {
        let isOn = vm.selectedCategory == category
        return Button { vm.selectCategory(category) } label: {
            HStack(spacing: 4) {
                Text(label)
                    .font(PBType.label)
                Text("\(categoryCount(category))")
                    .font(PBType.mono(11))
                    .foregroundColor(isOn ? PB.Accent.a300 : PB.Text.quaternary)
            }
            .foregroundColor(isOn ? PB.Accent.a300 : PB.Text.secondary)
            .padding(.horizontal, 10)
            .frame(height: 36)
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

    private var evidenceFilterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 4) {
            ForEach(PeptideEvidenceFacet.allCases, id: \.self) { filter in
                evidenceFilterChip(filter)
            }
            }
            .padding(.horizontal, PB.Space.s4)
        }
        .padding(.vertical, 3)
    }

    private func evidenceFilterChip(_ filter: PeptideEvidenceFacet) -> some View {
        let isOn = vm.evidenceFacet == filter
        return Button { vm.evidenceFacet = filter } label: {
            HStack(spacing: 4) {
                Text(filter.label)
                .font(PBType.mono(11, weight: .semibold))
                .tracking(0.8)
                .textCase(.uppercase)
                Text("\(vm.evidenceFacetCount(filter))")
                    .font(PBType.mono(10, weight: .semibold))
                    .foregroundColor(isOn ? PB.Surface.bg0.opacity(0.78) : PB.Text.quaternary)
            }
            .foregroundColor(isOn ? PB.Surface.bg0 : PB.Text.tertiary)
            .padding(.horizontal, 9)
            .frame(height: 30)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.xs)
                    .fill(isOn ? PB.Accent.a300 : Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: PB.Radius.xs)
                            .stroke(isOn ? Color.clear : PB.Hairline.regular, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private var routeTokenRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 5) {
                sourceBackedChip
                ForEach(AdministrationRoute.allCases, id: \.self) { route in
                    routeChip(route)
                }
            }
            .padding(.horizontal, PB.Space.s4)
        }
        .padding(.top, 3)
        .padding(.bottom, 8)
    }

    private var sourceBackedChip: some View {
        Button { vm.sourceBackedOnly.toggle() } label: {
            HStack(spacing: 5) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 10, weight: .bold))
                Text("Source-backed")
                    .font(PBType.label)
            }
            .foregroundColor(vm.sourceBackedOnly ? PB.Surface.bg0 : PB.Text.secondary)
            .padding(.horizontal, 10)
            .frame(height: 32)
            .background(
                Capsule()
                    .fill(vm.sourceBackedOnly ? PB.Semantic.ok : PB.Surface.bg3)
                    .overlay(Capsule().stroke(vm.sourceBackedOnly ? Color.clear : PB.Hairline.regular, lineWidth: 1))
            )
        }
        .buttonStyle(.plain)
    }

    private func routeChip(_ route: AdministrationRoute) -> some View {
        let isOn = vm.selectedRoute == route
        return Button { vm.selectRoute(route) } label: {
            Text(route.displayName)
                .font(PBType.label)
                .foregroundColor(isOn ? PB.Surface.bg0 : PB.Text.secondary)
                .padding(.horizontal, 10)
                .frame(height: 32)
                .background(
                    Capsule()
                        .fill(isOn ? PB.Accent.a300 : PB.Surface.bg3)
                        .overlay(Capsule().stroke(isOn ? Color.clear : PB.Hairline.regular, lineWidth: 1))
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
                        PeptideListRow(peptide: peptide)
                    }
                    .buttonStyle(.plain)
                }
                unlockFooter
                Color.clear.frame(height: 150)
            }
            .padding(.horizontal, PB.Space.s4)
        }
        .scrollIndicators(.hidden)
    }

    private var stickyHeaderHeight: CGFloat {
        // Includes the status-safe top area because the glass header extends
        // under the notch.
        344
    }

    private var sortHeader: some View {
        HStack {
            Text("\(shownPeptides.count) shown").pbMicro()
            Spacer()
            Text(vm.sortMode.label.uppercased()).pbMicro(color: PB.Gold.g500)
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

}

// MARK: - PeptideListRow

private struct PeptideListRow: View {
    let peptide: Peptide

    private var scoreColor: Color {
        if peptide.verificationStatus == .draft { return PB.Semantic.warn }
        if peptide.evidenceScore >= 75 { return PB.Semantic.ok }
        if peptide.evidenceScore >= 55 { return PB.Accent.a300 }
        return PB.Semantic.warn
    }

    private var tierColor: Color {
        if peptide.verificationStatus == .blocked { return PB.Semantic.err }
        if peptide.verificationStatus == .draft { return PB.Semantic.warn }
        if peptide.evidenceScore >= 75 { return PB.Semantic.ok }
        if peptide.evidenceScore >= 45 { return PB.Accent.a300 }
        return PB.Text.tertiary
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
        HStack(spacing: 10) {
            PeptideOrb(peptide: peptide, size: 48)

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 5) {
                Text(peptide.name)
                        .font(PBType.title3)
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
                Text("\(peptide.category.rawValue) · \(mechanism)")
                    .font(PBType.sans(12, weight: .semibold))
                    .foregroundColor(PB.Text.secondary)
                    .lineLimit(2)

                HStack(spacing: 6) {
                    miniPill("Evidence \(scoreText)", color: scoreColor)
                    miniPill(statusLabel, color: tierColor)
                    if !peptide.administrationRoutes.isEmpty {
                        miniPill(peptide.administrationRoutes.prefix(1).map(\.displayName).joined(), color: PB.Accent.a300)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            VStack(alignment: .trailing, spacing: 5) {
                PBRarityBadge(rarity: peptide.pbRarity, showStars: false)
                Text("#\(peptide.popularityRank)")
                    .font(PBType.mono(11, weight: .semibold))
                    .foregroundColor(PB.Text.tertiary)
            }

            Text(trendLabel)
                .font(PBType.mono(10))
                .foregroundColor(trendColor)
                .frame(minWidth: 20, alignment: .trailing)

            Image(systemName: "arrow.right")
                .font(.system(size: 9, weight: .semibold))
                .foregroundColor(PB.Text.quaternary)
        }
        .padding(.horizontal, 10)
        .frame(minHeight: 106)
        .overlay(alignment: .bottom) {
            Rectangle().fill(PB.Hairline.regular).frame(height: 1)
        }
    }

    private var scoreText: String {
        peptide.verificationStatus == .draft ? "?" : "\(peptide.evidenceScore)"
    }

    private var statusLabel: String {
        switch peptide.verificationStatus {
        case .blocked: return "Caution"
        case .draft: return "Watchlist"
        case .verified, .partiallyVerified:
            switch peptide.evidenceBand {
            case .approvedHumanUse: return "Approved"
            case .lateStageClinical, .midStageClinical, .earlyStageClinical: return "Human data"
            case .preclinical: return "Early research"
            case .unclear: return "Watchlist"
            }
        }
    }

    private func miniPill(_ text: String, color: Color) -> some View {
        Text(text)
            .font(PBType.sans(10, weight: .heavy))
            .foregroundColor(color)
            .lineLimit(1)
            .padding(.horizontal, 6)
            .frame(height: 22)
            .background(
                Capsule()
                    .fill(color.opacity(0.11))
                    .overlay(Capsule().stroke(color.opacity(0.24), lineWidth: 1))
            )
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
