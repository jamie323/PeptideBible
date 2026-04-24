import SwiftUI

@Observable
final class PeptideListViewModel {
    private let service = SupabaseService.shared

    var peptides: [Peptide] = []
    var searchText = ""
    var selectedCategory: PeptideCategory?
    var isLoading = false

    var filteredPeptides: [Peptide] {
        var result = peptides
        if let category = selectedCategory {
            result = result.filter { $0.category == category }
        }
        if !searchText.isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.category.rawValue.localizedCaseInsensitiveContains(searchText) ||
                $0.elevatorPitch.localizedCaseInsensitiveContains(searchText)
            }
        }
        return result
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
}
