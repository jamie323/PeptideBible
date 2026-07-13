import SwiftUI

struct PeptideLibraryState: Equatable {
    var searchText = ""
    var selectedMode: PeptideDexMode = .all
    var selectedGoal: String?
    var selectedCategory: PeptideCategory?
    var evidenceFacet: PeptideEvidenceFacet = .all
    var selectedRoute: AdministrationRoute?
    var sourceBackedOnly = false
    var sortMode: PeptideSortMode = PeptideDexMode.all.sortMode
    var isExplicitSortActive = false

    static let cleared = PeptideLibraryState()
}

@Observable
final class PeptideListViewModel {
    private let service = SupabaseService.shared

    var peptides: [Peptide] = []
    var libraryState = PeptideLibraryState()
    var isLoading = false

    @ObservationIgnored private var catalogRevision = 0
    @ObservationIgnored private var cachedFilterKey: FilterCacheKey?
    @ObservationIgnored private var cachedFilteredPeptides: [Peptide] = []
    @ObservationIgnored private(set) var filterComputationCount = 0

    private struct FilterCacheKey: Equatable {
        let catalogRevision: Int
        let state: PeptideLibraryState
    }

    var searchText: String {
        get { libraryState.searchText }
        set {
            guard libraryState.searchText != newValue else { return }
            var next = libraryState
            next.searchText = newValue
            libraryState = next
        }
    }

    var selectedMode: PeptideDexMode {
        get { libraryState.selectedMode }
        set {
            guard libraryState.selectedMode != newValue else { return }
            var next = libraryState
            next.selectedMode = newValue
            libraryState = next
        }
    }

    var selectedGoal: String? {
        get { libraryState.selectedGoal }
        set {
            guard libraryState.selectedGoal != newValue else { return }
            var next = libraryState
            next.selectedGoal = newValue
            libraryState = next
        }
    }

    var selectedCategory: PeptideCategory? {
        get { libraryState.selectedCategory }
        set {
            guard libraryState.selectedCategory != newValue else { return }
            var next = libraryState
            next.selectedCategory = newValue
            libraryState = next
        }
    }

    var evidenceFacet: PeptideEvidenceFacet {
        get { libraryState.evidenceFacet }
        set {
            guard libraryState.evidenceFacet != newValue else { return }
            var next = libraryState
            next.evidenceFacet = newValue
            libraryState = next
        }
    }

    var selectedRoute: AdministrationRoute? {
        get { libraryState.selectedRoute }
        set {
            guard libraryState.selectedRoute != newValue else { return }
            var next = libraryState
            next.selectedRoute = newValue
            libraryState = next
        }
    }

    var sourceBackedOnly: Bool {
        get { libraryState.sourceBackedOnly }
        set {
            guard libraryState.sourceBackedOnly != newValue else { return }
            var next = libraryState
            next.sourceBackedOnly = newValue
            libraryState = next
        }
    }

    var sortMode: PeptideSortMode {
        get { libraryState.sortMode }
        set {
            guard libraryState.sortMode != newValue else { return }
            var next = libraryState
            next.sortMode = newValue
            libraryState = next
        }
    }

    var isExplicitSortActive: Bool {
        get { libraryState.isExplicitSortActive }
        set {
            guard libraryState.isExplicitSortActive != newValue else { return }
            var next = libraryState
            next.isExplicitSortActive = newValue
            libraryState = next
        }
    }

    var filteredPeptides: [Peptide] {
        filteredPeptides(for: libraryState)
    }

    @discardableResult
    private func filteredPeptides(for state: PeptideLibraryState) -> [Peptide] {
        let cacheKey = FilterCacheKey(catalogRevision: catalogRevision, state: state)
        if cachedFilterKey == cacheKey {
            return cachedFilteredPeptides
        }

        filterComputationCount += 1
        let filtered = PeptideDiscoveryEngine.apply(
            peptides: peptides,
            searchText: state.searchText,
            category: state.selectedCategory,
            evidenceFacet: state.evidenceFacet,
            route: state.selectedRoute,
            sourceBackedOnly: state.sourceBackedOnly,
            sortMode: state.sortMode,
            dexMode: state.selectedMode,
            selectedGoal: state.selectedGoal
        )
        cachedFilterKey = cacheKey
        cachedFilteredPeptides = filtered
        return filtered
    }

    var freePeptides: [Peptide] { peptides.filter { $0.isFree } }
    var trendingPeptides: [Peptide] { peptides.sorted { $0.popularityRank < $1.popularityRank } }

    func loadPeptides() async {
        isLoading = true
        await service.fetchPeptides()
        peptides = service.peptides
        catalogRevision += 1
        cachedFilterKey = nil
        isLoading = false
    }

    func selectCategory(_ category: PeptideCategory?) {
        var next = libraryState
        let newCategory = (selectedCategory == category) ? nil : category
        next.selectedCategory = newCategory
        if next.selectedGoal != nil || next.selectedMode == .goals {
            next.selectedGoal = nil
            next.selectedMode = .all
        }
        libraryState = next
    }

    func selectMode(_ mode: PeptideDexMode) {
        var next = libraryState
        next.selectedMode = mode
        next.sortMode = mode.sortMode
        next.isExplicitSortActive = mode != .all
        if mode != .goals {
            next.selectedGoal = nil
        } else if next.selectedGoal == nil {
            next.selectedGoal = PeptideSearchIndex.goalOptions.first
        }
        libraryState = next
    }

    func selectSortMode(_ mode: PeptideSortMode) {
        var next = libraryState
        next.sortMode = mode
        next.isExplicitSortActive = true
        switch mode {
        case .mostDiscussed:
            next.selectedMode = .popular
        case .strongestEvidence:
            next.selectedMode = .evidence
        case .frontier:
            next.selectedMode = .frontier
        case .newest:
            next.selectedMode = .newest
        case .bestOverall, .alphabetical, .approved, .rareCards:
            if next.selectedMode != .goals {
                next.selectedMode = .all
            }
        }
        if next.selectedMode != .goals {
            next.selectedGoal = nil
        }
        libraryState = next
    }

    func applyFilterSheetState(
        sortMode: PeptideSortMode,
        selectedGoal: String?,
        selectedCategory: PeptideCategory?,
        evidenceFacet: PeptideEvidenceFacet,
        selectedRoute: AdministrationRoute?,
        sourceBackedOnly: Bool
    ) {
        var next = libraryState
        next.sortMode = sortMode
        next.selectedGoal = selectedGoal
        next.selectedCategory = selectedGoal == nil ? selectedCategory : nil
        next.evidenceFacet = evidenceFacet
        next.selectedRoute = selectedRoute
        next.sourceBackedOnly = sourceBackedOnly

        if selectedGoal != nil {
            next.selectedMode = .goals
        } else {
            switch sortMode {
            case .mostDiscussed:
                next.selectedMode = .popular
            case .strongestEvidence:
                next.selectedMode = .evidence
            case .frontier:
                next.selectedMode = .frontier
            case .newest:
                next.selectedMode = .newest
            case .bestOverall, .alphabetical, .approved, .rareCards:
                next.selectedMode = .all
            }
        }

        next.isExplicitSortActive = sortMode != PeptideDexMode.all.sortMode || selectedGoal != nil
        libraryState = next
    }

    func selectGoal(_ goal: String?) {
        var next = libraryState
        next.selectedGoal = goal
        next.selectedCategory = nil
        next.selectedMode = goal == nil ? .all : .goals
        next.isExplicitSortActive = goal != nil
        if goal != nil, next.sortMode == PeptideDexMode.all.sortMode {
            next.sortMode = .bestOverall
        }
        libraryState = next
    }

    func applyNavigationRequest(_ request: DexNavigationRequest) {
        libraryState = PeptideLibraryState(
            searchText: "",
            selectedMode: request.mode,
            selectedGoal: request.selectedGoal,
            selectedCategory: request.selectedGoal == nil ? request.category : nil,
            evidenceFacet: .all,
            selectedRoute: nil,
            sourceBackedOnly: false,
            sortMode: request.sortMode,
            isExplicitSortActive: true
        )
    }

    func clearLibraryState() {
        guard libraryState != .cleared else { return }
        libraryState = .cleared
    }

    var activeFilterChips: [String] {
        var parts: [String] = []
        if let selectedGoal {
            parts.append(selectedGoal)
        } else if let selectedCategory {
            parts.append(selectedCategory.rawValue)
        }
        if isExplicitSortActive || sortMode != PeptideDexMode.all.sortMode || selectedMode != .all {
            parts.append("Sort: \(sortDisplayLabel)")
        }
        if evidenceFacet != .all {
            parts.append(evidenceFacet.label)
        }
        if let selectedRoute {
            parts.append(selectedRoute.displayName)
        }
        if sourceBackedOnly {
            parts.append("Sources linked")
        }
        return parts
    }

    var hasActiveLibraryState: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || !activeFilterChips.isEmpty
    }

    var shouldShowRankingShortcuts: Bool {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !hasActiveLibraryState
    }

    var sortDisplayLabel: String {
        if selectedMode == .goals, selectedGoal != nil, sortMode == .bestOverall {
            return "Best for Goal"
        }
        return sortMode.label
    }

    func resetAdvancedFilters() {
        var next = libraryState
        next.selectedCategory = nil
        next.evidenceFacet = .all
        next.selectedRoute = nil
        next.sourceBackedOnly = false
        libraryState = next
    }

    func selectRoute(_ route: AdministrationRoute?) {
        var next = libraryState
        next.selectedRoute = (selectedRoute == route) ? nil : route
        libraryState = next
    }

    func categoryCount(_ category: PeptideCategory?) -> Int {
        guard let category else { return peptides.isEmpty ? PeptideCatalog.shippedCount : peptides.count }
        return peptides.filter { $0.category == category }.count
    }

    func evidenceFacetCount(_ facet: PeptideEvidenceFacet) -> Int {
        PeptideDiscoveryEngine.facetCount(
            facet,
            peptides: peptides,
            searchText: searchText,
            category: selectedCategory,
            route: selectedRoute,
            sourceBackedOnly: sourceBackedOnly,
            dexMode: selectedMode,
            selectedGoal: selectedGoal
        )
    }
}
