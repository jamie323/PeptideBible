import SwiftUI
import SwiftData

// MARK: - PeptideListView (redesign v2)
// Implements `design-handoff/.../Phase 2 - Encyclopedia v2.html` / `EncyclopediaV2.jsx`.
// PeptideDex command center.
//
// Dense 60pt list rows, sticky glass header with search, category-chip row
// (with counts), and a mono tier filter row. Tier is derived from
// `Peptide.evidenceBand` since the model doesn't store an explicit A/B/C.

struct PeptideListView: View {
    @Query(sort: \UserProfile.createdAt, order: .reverse) private var profiles: [UserProfile]
    @State private var vm = PeptideListViewModel()
    @State private var subscriptionService = SubscriptionService.shared
    @State private var showPaywall = false
    @State private var showAdvancedFilters = false
    @State private var showSettings = false
    @State private var showSaved = false
    @State private var selectedPeptide: Peptide?
    @State private var dexNavigation = DexNavigationCoordinator.shared
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                PB.Surface.bg1.ignoresSafeArea()
                scrollList
                stickyHeader
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $selectedPeptide) { PeptideDetailView(peptide: $0) }
        }
        .task {
            await vm.loadPeptides()
            applyProfileDefaultsIfNeeded()
            applyPendingDexNavigationIfNeeded()
        }
        .onChange(of: dexNavigation.navigationTick) {
            applyPendingDexNavigationIfNeeded()
        }
        .fullScreenCover(isPresented: $showPaywall) { PaywallView() }
        .sheet(isPresented: $showSettings) { SettingsView() }
        .sheet(isPresented: $showSaved) {
            SavedPeptidesSheet(peptides: vm.peptides.isEmpty ? PeptideCatalog.build() : vm.peptides)
        }
        .sheet(isPresented: $showAdvancedFilters) {
            PeptideDexFilterSheet(vm: vm)
                .presentationDetents([.medium, .large])
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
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

    private func applyProfileDefaultsIfNeeded() {
        guard vm.selectedMode == .all,
              let goal = profiles.first?.selectedGoals.first,
              !goal.isEmpty else { return }
        vm.selectGoal(goal)
    }

    private func applyPendingDexNavigationIfNeeded() {
        guard let request = dexNavigation.pendingRequest else { return }
        vm.applyNavigationRequest(request)
        dexNavigation.pendingRequest = nil
    }

    // MARK: - Sticky header

    private var stickyHeader: some View {
        VStack(spacing: 0) {
            headerRow
        }
        .background(
            PB.Surface.bg1.opacity(0.97)
            .ignoresSafeArea(edges: .top)
        )
        .overlay(alignment: .bottom) {
            Rectangle().fill(PB.Hairline.regular).frame(height: 1)
        }
    }

    private var headerRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: PB.Space.s3) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("PEPTIDE DEX")
                        .pbMicro(color: PB.Gold.g500)
                }
                Spacer()
                Text("\(catalogCount) cards")
                    .font(PBType.sans(11.5, weight: .heavy, relativeTo: .caption))
                    .foregroundColor(PB.Text.primary)
                    .padding(.horizontal, 10)
                    .frame(height: 30)
                    .background(Capsule().fill(PB.Gold.g500.opacity(0.14)))
                Button { showSaved = true } label: {
                    Image(systemName: "bookmark.fill")
                        .font(.system(size: 13, weight: .heavy))
                        .foregroundColor(PB.Gold.g500)
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(PB.Surface.bg3))
                        .overlay(Circle().stroke(PB.Hairline.regular, lineWidth: 1))
                }
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
                .buttonStyle(.plain)
                .accessibilityLabel("Saved peptides")
                Button { showSettings = true } label: {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 13, weight: .heavy))
                        .foregroundColor(PB.Text.secondary)
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(PB.Surface.bg3))
                        .overlay(Circle().stroke(PB.Hairline.regular, lineWidth: 1))
                }
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
                .buttonStyle(.plain)
                .accessibilityLabel("Settings")
            }
            (
                Text("Find any peptide ")
                    .foregroundColor(PB.Text.primary)
                + Text("fast.")
                    .foregroundColor(PB.Accent.a300)
            )
            .font(PBType.sans(27, weight: .heavy, relativeTo: .title2))
            .lineLimit(2)
            .minimumScaleFactor(0.74)
            .allowsTightening(true)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .layoutPriority(1)
            HStack(spacing: PB.Space.s2) {
                searchPill
                Button { showAdvancedFilters = true } label: {
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: 17, weight: .heavy))
                            .foregroundColor(PB.Surface.bg0)
                            .frame(width: 48, height: 48)
                            .background(RoundedRectangle(cornerRadius: PB.Radius.md).fill(PB.Accent.a300))
                        if vm.hasActiveLibraryState {
                            Circle()
                                .fill(PB.Gold.g500)
                                .frame(width: 9, height: 9)
                                .padding(8)
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Filters")
            }
        }
        .padding(.horizontal, PB.Space.s4)
        .safeAreaPadding(.top, PB.Space.s2)
        .padding(.top, 8)
        .padding(.bottom, 6)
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
                .font(PBType.sans(15.5, weight: .medium, relativeTo: .body))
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
                .accessibilityLabel("Clear search")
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
                Text("Sources linked")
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
        let peptides = shownPeptides
        return ScrollView {
            LazyVStack(spacing: 0) {
                Color.clear.frame(height: stickyHeaderHeight)
                libraryControlStack
                sortHeader(count: peptides.count)
                ForEach(peptides) { peptide in
                    Button { open(peptide) } label: {
                        PeptideListRow(peptide: peptide, hasPremiumAccess: subscriptionService.hasPremiumAccess)
                            .equatable()
                    }
                    .buttonStyle(.plain)
                }
                if !subscriptionService.hasPremiumAccess {
                    unlockFooter
                }
                Color.clear.frame(height: 150)
            }
            .padding(.horizontal, PB.Space.s4)
        }
        .scrollIndicators(.hidden)
        .transaction { transaction in
            transaction.disablesAnimations = true
        }
    }

    private var stickyHeaderHeight: CGFloat {
        // Includes the status-safe top area because the glass header extends
        // under the notch.
        214
    }

    @ViewBuilder
    private var libraryControlStack: some View {
        VStack(spacing: 8) {
            if vm.hasActiveLibraryState {
                activeStateRow
            }
            if vm.shouldShowRankingShortcuts {
                rankingGateway
            }
        }
        .padding(.top, 8)
    }

    private var activeStateRow: some View {
        HStack(spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    if !vm.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        activeStateChip("Search")
                    }
                    ForEach(vm.activeFilterChips, id: \.self) { chip in
                        activeStateChip(chip)
                    }
                }
                .padding(.vertical, 1)
            }
            .frame(maxWidth: .infinity, minHeight: 38, alignment: .leading)
            Button {
                clearLibraryStateFromButton()
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 11, weight: .heavy))
                    Text("Clear")
                        .font(PBType.mono(10, weight: .heavy))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .foregroundColor(PB.Accent.a300)
                .frame(width: 76, height: 38)
                .background(Capsule().fill(PB.Accent.bg))
                .overlay(Capsule().stroke(PB.Accent.a500.opacity(0.28), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .layoutPriority(1)
            .contentShape(Capsule())
            .accessibilityLabel("Clear filters")
            .dynamicTypeSize(...DynamicTypeSize.medium)
        }
        .padding(.leading, 10)
        .padding(.trailing, 8)
        .padding(.vertical, 7)
        .dynamicTypeSize(...DynamicTypeSize.medium)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.sm)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.sm).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }

    private func clearLibraryStateFromButton() {
        isSearchFocused = false
        applyMainLibraryUpdate {
            vm.clearLibraryState()
        }
    }

    private func activeStateChip(_ title: String) -> some View {
        Text(title)
            .font(PBType.sans(11.5, weight: .heavy, relativeTo: .caption))
            .foregroundColor(PB.Accent.a300)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .allowsTightening(true)
            .padding(.horizontal, 9)
            .frame(height: 28)
            .background(Capsule().fill(PB.Accent.bg))
    }

    private func applyMainLibraryUpdate(_ update: @escaping () -> Void) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            update()
        }
    }

    private var rankingGateway: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text("Explore rankings")
                    .font(PBType.sans(15, weight: .heavy, relativeTo: .headline))
                    .foregroundColor(PB.Text.primary)
                Spacer()
                Text("Tap to sort")
                    .font(PBType.sans(11, weight: .semibold, relativeTo: .caption))
                    .foregroundColor(PB.Text.quaternary)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    rankingShortcut("Best Overall", icon: "chart.bar.fill", color: PB.Accent.a300, request: .ranking(.overall))
                    rankingShortcut("Weight Loss", icon: "flame.fill", color: PB.Semantic.warn, request: .weightLossRank())
                    rankingShortcut("Hype", icon: "bubble.left.and.bubble.right.fill", color: PB.Gold.g500, request: .ranking(.hype))
                    rankingShortcut("Trending", icon: "scope", color: PB.Section.neonCyan, request: .ranking(.frontier))
                }
            }
        }
        .padding(.top, 10)
    }

    private func rankingShortcut(_ title: String, icon: String, color: Color, request: DexNavigationRequest) -> some View {
        Button {
            vm.applyNavigationRequest(request)
        } label: {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .heavy))
                    .foregroundColor(color)
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(color.opacity(0.14)))
                Text(title)
                    .font(PBType.sans(11.5, weight: .heavy, relativeTo: .caption))
                    .foregroundColor(PB.Text.primary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.78)
                Spacer(minLength: 0)
            }
            .padding(10)
            .frame(width: 156, height: 52, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.sm)
                    .fill(PB.Surface.bg3)
                    .overlay(RoundedRectangle(cornerRadius: PB.Radius.sm).stroke(color.opacity(0.28), lineWidth: 1))
            )
        }
        .buttonStyle(.plain)
    }

    private func sortHeader(count: Int) -> some View {
        HStack {
            Text("\(count) results").pbMicro()
                .lineLimit(1)
                .minimumScaleFactor(0.85)
            Spacer()
        }
        .frame(minHeight: 22)
        .padding(.top, vm.shouldShowRankingShortcuts || vm.hasActiveLibraryState ? 10 : 4)
        .padding(.bottom, 5)
    }

    private var unlockFooter: some View {
        let lockedCount = vm.peptides.filter { !$0.isFree }.count
        return Button { showPaywall = true } label: {
            HStack(spacing: PB.Space.s2) {
                Image(systemName: "lock")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(PB.Gold.g500)
                    .frame(width: 20)
                Text("\(lockedCount) more · Peptide Pass")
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

    private func open(_ peptide: Peptide) {
        switch subscriptionService.accessAction(for: peptide) {
        case .openDetail:
            selectedPeptide = peptide
        case .presentPaywall:
            showPaywall = true
        }
    }

}

// MARK: - PeptideListRow

private struct PeptideListRow: View, Equatable {
    let peptide: Peptide
    let hasPremiumAccess: Bool

    static func == (lhs: PeptideListRow, rhs: PeptideListRow) -> Bool {
        lhs.peptide.id == rhs.peptide.id &&
            lhs.hasPremiumAccess == rhs.hasPremiumAccess
    }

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
        peptide.plainEnglishFunction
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

    private var purposeColor: Color {
        peptide.category.accentColor
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                PeptideOrb(peptide: peptide, size: 58)

                VStack(alignment: .leading, spacing: 7) {
                    HStack(alignment: .firstTextBaseline, spacing: 7) {
                        Text(peptide.name)
                            .font(PBType.sans(21, weight: .heavy, relativeTo: .title3))
                            .foregroundColor(.white)
                            .lineLimit(3)
                            .minimumScaleFactor(0.74)
                            .allowsTightening(true)
                            .fixedSize(horizontal: false, vertical: true)
                            .layoutPriority(2)
                        accessBadge
                            .layoutPriority(1)
                    }

                    Text(mechanism)
                        .font(PBType.bodySmall)
                        .foregroundColor(PB.Text.primary.opacity(0.86))
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .trailing, spacing: 8) {
                    Text("DEX #\(peptide.dexNumber)")
                        .font(PBType.mono(12, weight: .heavy))
                        .foregroundColor(PB.Text.primary)
                    PBRarityBadge(rarity: peptide.pbRarity, showStars: false)
                    Text(trendLabel)
                        .font(PBType.mono(14, weight: .heavy))
                        .foregroundColor(trendColor)
                }
            }

            FlowWrap(spacing: 7) {
                infoPill(peptide.category.rawValue, icon: peptide.category.icon, color: purposeColor)
                infoPill("Evidence \(scoreText)", icon: "checkmark.seal.fill", color: scoreColor)
                infoPill("Best \(PeptideRankingEngine.bestRanking(for: peptide).compactBadge)", icon: "chart.line.uptrend.xyaxis", color: PB.Gold.g500)
                infoPill(peptide.statusLabel, icon: statusIcon, color: tierColor)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [purposeColor.opacity(0.20), PB.Surface.bg3, PB.Surface.bg0.opacity(0.72)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(alignment: .leading) {
                    RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                        .fill(purposeColor)
                        .frame(width: 5)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                        .stroke(purposeColor.opacity(0.30), lineWidth: 1)
                )
        )
        .padding(.vertical, 6)
    }

    private var scoreText: String {
        peptide.verificationStatus == .draft ? "?" : "\(peptide.evidenceScore)"
    }

    private var statusIcon: String {
        switch peptide.verificationStatus {
        case .verified: "checkmark.seal.fill"
        case .partiallyVerified: "doc.text.magnifyingglass"
        case .draft: "binoculars.fill"
        case .blocked: "exclamationmark.triangle.fill"
        }
    }

    private func infoPill(_ text: String, icon: String, color: Color) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .heavy))
            Text(text)
                .font(PBType.sans(11, weight: .heavy, relativeTo: .caption))
                .lineLimit(1)
                .minimumScaleFactor(0.72)
                .allowsTightening(true)
        }
            .foregroundColor(color)
            .padding(.horizontal, 9)
            .frame(height: 30)
            .background(
                Capsule()
                    .fill(color.opacity(0.13))
                    .overlay(Capsule().stroke(color.opacity(0.28), lineWidth: 1))
            )
    }

    @ViewBuilder
    private var accessBadge: some View {
        Group {
            if peptide.isFree {
                Text("FREE")
                    .font(PBType.mono(9, weight: .heavy))
                    .tracking(1.0)
                    .foregroundColor(PB.Semantic.ok)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .frame(minWidth: 40, minHeight: 22)
                    .background(
                        RoundedRectangle(cornerRadius: PB.Radius.xs)
                            .fill(PB.Semantic.okBg)
                            .overlay(
                                RoundedRectangle(cornerRadius: PB.Radius.xs)
                                    .stroke(PB.Semantic.ok.opacity(0.30), lineWidth: 1)
                            )
                    )
            } else if hasPremiumAccess {
                Text("PASS")
                    .font(PBType.mono(9, weight: .heavy))
                    .tracking(1.0)
                    .foregroundColor(PB.Gold.g500)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .frame(minWidth: 40, minHeight: 22)
                    .background(
                        RoundedRectangle(cornerRadius: PB.Radius.xs)
                            .fill(PB.Gold.g500.opacity(0.13))
                            .overlay(
                                RoundedRectangle(cornerRadius: PB.Radius.xs)
                                    .stroke(PB.Gold.g500.opacity(0.30), lineWidth: 1)
                            )
                    )
            } else {
                Image(systemName: "lock.fill")
                    .font(.system(size: 11, weight: .heavy))
                    .foregroundColor(PB.Gold.g500)
                    .frame(width: 28, height: 22)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.medium)
    }

}

private struct SavedPeptidesSheet: View {
    let peptides: [Peptide]
    @Environment(\.dismiss) private var dismiss
    @State private var subscriptionService = SubscriptionService.shared

    private var savedPeptides: [Peptide] {
        SavedPeptideStore.savedPeptides(from: peptides)
            .sorted { $0.popularityRank < $1.popularityRank }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                PB.Surface.bg1.ignoresSafeArea()
                if savedPeptides.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        VStack(spacing: 0) {
                            ForEach(savedPeptides) { peptide in
                                NavigationLink(value: peptide) {
                                    PeptideListRow(peptide: peptide, hasPremiumAccess: subscriptionService.hasPremiumAccess)
                                        .equatable()
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, PB.Space.s4)
                        .padding(.top, PB.Space.s4)
                        .padding(.bottom, 40)
                    }
                    .scrollIndicators(.hidden)
                }
            }
            .navigationTitle("Saved")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: Peptide.self) { PeptideDetailView(peptide: $0) }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(PB.Accent.a300)
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: PB.Space.s3) {
            Image(systemName: "bookmark")
                .font(.system(size: 34, weight: .semibold))
                .foregroundColor(PB.Gold.g500)
                .frame(width: 72, height: 72)
                .background(Circle().fill(PB.Gold.g500.opacity(0.12)))

            Text("No saved cards yet")
                .font(PBType.title2)
                .foregroundColor(PB.Text.primary)

            Text("Tap the bookmark on any peptide profile to build your shortlist.")
                .font(PBType.body)
                .foregroundColor(PB.Text.secondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .frame(maxWidth: 280)
        }
        .padding(PB.Space.s5)
    }
}

private struct PeptideDexFilterSheet: View {
    @Bindable var vm: PeptideListViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var draftSortMode: PeptideSortMode
    @State private var draftSelectedGoal: String?
    @State private var draftSelectedCategory: PeptideCategory?
    @State private var draftEvidenceFacet: PeptideEvidenceFacet
    @State private var draftSelectedRoute: AdministrationRoute?
    @State private var draftSourceBackedOnly: Bool

    private static let cachedFilterGridColumns = [
        GridItem(.flexible(minimum: 104), spacing: 8, alignment: .top),
        GridItem(.flexible(minimum: 104), spacing: 8, alignment: .top)
    ]

    private static let cachedUnifiedDiscoveryOptions: [DiscoveryFilterOption] = {
        var seen = Set<String>()
        var options: [DiscoveryFilterOption] = []

        for goal in PeptideSearchIndex.goalOptions {
            seen.insert(discoveryKey(goal))
            options.append(DiscoveryFilterOption(title: goal, goal: goal, category: nil))
        }

        for category in PeptideCategory.allCases {
            let key = discoveryKey(category.rawValue)
            guard !seen.contains(key) else { continue }
            seen.insert(key)
            options.append(DiscoveryFilterOption(title: category.rawValue, goal: nil, category: category))
        }

        return options
    }()

    init(vm: PeptideListViewModel) {
        self.vm = vm
        _draftSortMode = State(initialValue: vm.sortMode)
        _draftSelectedGoal = State(initialValue: vm.selectedGoal)
        _draftSelectedCategory = State(initialValue: vm.selectedCategory)
        _draftEvidenceFacet = State(initialValue: vm.evidenceFacet)
        _draftSelectedRoute = State(initialValue: vm.selectedRoute)
        _draftSourceBackedOnly = State(initialValue: vm.sourceBackedOnly)
    }

    private var filterGridColumns: [GridItem] {
        Self.cachedFilterGridColumns
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PB.Space.s4) {
                    filterSection("Sort") {
                        LazyVGrid(columns: filterGridColumns, alignment: .leading, spacing: 8) {
                            ForEach(PeptideSortMode.allCases, id: \.self) { mode in
                                filterPill(mode.label, isOn: draftSortMode == mode) {
                                    setDraft {
                                        draftSortMode = mode
                                    }
                                }
                            }
                        }
                        Text(sortExplainer)
                            .font(PBType.bodySmall)
                            .foregroundColor(PB.Text.tertiary)
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    filterSection("Goals & Categories") {
                        Text("Choose one discovery tag. Goal tags include matching categories; category-only tags keep the view strict.")
                            .font(PBType.bodySmall)
                            .foregroundColor(PB.Text.tertiary)
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)

                        LazyVGrid(columns: filterGridColumns, alignment: .leading, spacing: 8) {
                            filterPill("All", isOn: draftSelectedGoal == nil && draftSelectedCategory == nil) {
                                setDraft {
                                    draftSelectedGoal = nil
                                    draftSelectedCategory = nil
                                }
                            }
                            ForEach(unifiedDiscoveryOptions, id: \.self) { option in
                                filterPill(option.title, isOn: option.isSelected(goal: draftSelectedGoal, category: draftSelectedCategory)) {
                                    setDraft {
                                        draftSelectedGoal = option.goal
                                        draftSelectedCategory = option.goal == nil ? option.category : nil
                                    }
                                }
                            }
                        }
                    }

                    filterSection("Evidence") {
                        LazyVGrid(columns: filterGridColumns, alignment: .leading, spacing: 8) {
                            ForEach(PeptideEvidenceFacet.allCases, id: \.self) { facet in
                                filterPill(facet.label, isOn: draftEvidenceFacet == facet) {
                                    setDraft {
                                        draftEvidenceFacet = facet
                                    }
                                }
                            }
                        }
                    }

                    filterSection("Route") {
                        LazyVGrid(columns: filterGridColumns, alignment: .leading, spacing: 8) {
                            filterPill("Any route", isOn: draftSelectedRoute == nil) {
                                setDraft {
                                    draftSelectedRoute = nil
                                }
                            }
                            ForEach(AdministrationRoute.allCases, id: \.self) { route in
                                filterPill(route.displayName, isOn: draftSelectedRoute == route) {
                                    setDraft {
                                        draftSelectedRoute = draftSelectedRoute == route ? nil : route
                                    }
                                }
                            }
                        }
                    }

                    Button {
                        setDraft {
                            draftSourceBackedOnly.toggle()
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: draftSourceBackedOnly ? "checkmark.seal.fill" : "seal")
                            Text("Sources linked only")
                            Spacer()
                        }
                        .font(PBType.title3)
                        .foregroundColor(draftSourceBackedOnly ? PB.Semantic.ok : PB.Text.primary)
                        .padding(PB.Space.s4)
                        .background(
                            RoundedRectangle(cornerRadius: PB.Radius.lg)
                                .fill(PB.Surface.bg3)
                                .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(draftSourceBackedOnly ? PB.Semantic.ok.opacity(0.34) : PB.Hairline.regular, lineWidth: 1))
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(PB.Space.s4)
            }
            .background(PB.Surface.bg1.ignoresSafeArea())
            .navigationTitle("Dex Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Reset") { resetDraft() }
                        .foregroundColor(PB.Text.secondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { applyDraft() }
                        .foregroundColor(PB.Accent.a300)
                }
            }
        }
    }

    private func setDraft(_ updates: () -> Void) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            updates()
        }
    }

    private func resetDraft() {
        setDraft {
            draftSortMode = PeptideDexMode.all.sortMode
            draftSelectedGoal = nil
            draftSelectedCategory = nil
            draftEvidenceFacet = .all
            draftSelectedRoute = nil
            draftSourceBackedOnly = false
        }
    }

    private func applyDraft() {
        let sortMode = draftSortMode
        let selectedGoal = draftSelectedGoal
        let selectedCategory = draftSelectedCategory
        let evidenceFacet = draftEvidenceFacet
        let selectedRoute = draftSelectedRoute
        let sourceBackedOnly = draftSourceBackedOnly

        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            vm.applyFilterSheetState(
                sortMode: sortMode,
                selectedGoal: selectedGoal,
                selectedCategory: selectedCategory,
                evidenceFacet: evidenceFacet,
                selectedRoute: selectedRoute,
                sourceBackedOnly: sourceBackedOnly
            )
        }
        dismiss()
    }

    private func filterSection<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: PB.Space.s3) {
            HStack(spacing: 9) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(PB.Gold.g500)
                    .frame(width: 4, height: 20)
                Text(title.uppercased())
                    .font(PBType.mono(15, weight: .heavy))
                    .tracking(1.0)
                    .foregroundColor(PB.Text.primary)
            }
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, PB.Space.s2)
    }

    private var unifiedDiscoveryOptions: [DiscoveryFilterOption] {
        Self.cachedUnifiedDiscoveryOptions
    }

    private static func discoveryKey(_ value: String) -> String {
        value
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            .lowercased()
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var sortExplainer: String {
        switch draftSortMode {
        case .bestOverall:
            "Best Overall balances evidence, source count, approval stage, verification status, and current attention. It is not the same as hype."
        case .mostDiscussed:
            "Hype sorts by editorial attention and community discussion. A top hype rank can still have weak evidence."
        case .strongestEvidence:
            "Evidence sorts by evidence score first, then source depth."
        case .alphabetical:
            "A-Z sorts names alphabetically."
        case .frontier:
            "Frontier lifts emerging, experimental, and watchlist cards."
        case .approved:
            "Approved puts regulated human-use profiles first."
        case .newest:
            "Newest sorts by the latest card update."
        case .rareCards:
            "Rare Cards sorts by collector tier, then evidence."
        }
    }

    private func filterPill(_ title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        DexFilterPill(title: title, isOn: isOn, action: action)
            .equatable()
    }
}

private struct DexFilterPill: View, Equatable {
    let title: String
    let isOn: Bool
    let action: () -> Void

    static func == (lhs: DexFilterPill, rhs: DexFilterPill) -> Bool {
        lhs.title == rhs.title && lhs.isOn == rhs.isOn
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(PBType.sans(13, weight: .heavy))
                .foregroundColor(isOn ? PB.Surface.bg0 : PB.Text.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.78)
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity, minHeight: 38)
                .background(
                    Capsule()
                        .fill(isOn ? PB.Accent.a300 : PB.Surface.bg3)
                        .overlay(Capsule().stroke(isOn ? Color.clear : PB.Hairline.regular, lineWidth: 1))
                )
        }
        .buttonStyle(.plain)
        .transaction { transaction in
            transaction.disablesAnimations = true
        }
    }
}

private struct DiscoveryFilterOption: Hashable {
    let title: String
    let goal: String?
    let category: PeptideCategory?

    func isSelected(goal selectedGoal: String?, category selectedCategory: PeptideCategory?) -> Bool {
        if let goal {
            return selectedGoal == goal
        }
        if let category {
            return selectedCategory == category
        }
        return false
    }
}

private struct FlowWrap: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? 320
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: maxWidth, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX, x > bounds.minX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
