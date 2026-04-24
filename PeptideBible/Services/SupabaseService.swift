import Foundation

// MARK: - Content Service
// The shipping build uses bundled curated content while backend integration remains out of scope.

@Observable
final class SupabaseService {
    static let shared = SupabaseService()

    private(set) var peptides: [Peptide] = []
    private(set) var goals: [Goal] = []
    private(set) var articles: [Article] = []
    private(set) var isLoading = false
    private(set) var error: String?

    private init() {}

    // MARK: - Peptides

    func fetchPeptides() async {
        isLoading = true
        error = nil

        if let data = loadSeedData() {
            peptides = data
        }

        isLoading = false
    }

    func fetchPeptide(by id: UUID) async -> Peptide? {
        peptides.first { $0.id == id }
    }

    func searchPeptides(query: String) -> [Peptide] {
        guard !query.isEmpty else { return peptides }
        return peptides.filter {
            $0.name.localizedCaseInsensitiveContains(query) ||
            $0.category.rawValue.localizedCaseInsensitiveContains(query)
        }
    }

    func filterPeptides(by category: PeptideCategory) -> [Peptide] {
        peptides.filter { $0.category == category }
    }

    // MARK: - Goals

    func fetchGoals() async {
        goals = []
    }

    func findPeptides(for goalIDs: [UUID]) async -> [Peptide] {
        _ = goalIDs
        return []
    }

    // MARK: - Articles

    func fetchArticles() async {
        articles = ArticleCatalog.build().sorted { $0.publishedAt > $1.publishedAt }
    }

    // MARK: - Seed Data

    private func loadSeedData() -> [Peptide]? {
        PeptideCatalog.build()
    }

    var totalPeptideCount: Int { peptides.count }
    var freePeptideCount: Int { peptides.filter { $0.isFree }.count }
    var lockedPeptideCount: Int { peptides.filter { !$0.isFree }.count }
}
