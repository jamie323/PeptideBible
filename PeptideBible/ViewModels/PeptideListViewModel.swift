import SwiftUI

@Observable
final class PeptideListViewModel {
    private let service = SupabaseService.shared

    var peptides: [Peptide] = []
    var searchText = ""
    var selectedCategory: PeptideCategory?
    var evidenceFacet: PeptideEvidenceFacet = .all
    var selectedRoute: AdministrationRoute?
    var sourceBackedOnly = false
    var sortMode: PeptideSortMode = .mostDiscussed
    var isLoading = false

    var filteredPeptides: [Peptide] {
        PeptideDiscoveryEngine.apply(
            peptides: peptides,
            searchText: searchText,
            category: selectedCategory,
            evidenceFacet: evidenceFacet,
            route: selectedRoute,
            sourceBackedOnly: sourceBackedOnly,
            sortMode: sortMode
        )
    }

    var freePeptides: [Peptide] { peptides.filter { $0.isFree } }
    var trendingPeptides: [Peptide] { peptides.sorted { $0.popularityRank < $1.popularityRank } }

    func loadPeptides() async {
        isLoading = true
        await service.fetchPeptides()
        peptides = service.peptides
        isLoading = false
    }

    func selectCategory(_ category: PeptideCategory?) {
        selectedCategory = (selectedCategory == category) ? nil : category
    }

    func selectRoute(_ route: AdministrationRoute?) {
        selectedRoute = (selectedRoute == route) ? nil : route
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
            sourceBackedOnly: sourceBackedOnly
        )
    }
}
