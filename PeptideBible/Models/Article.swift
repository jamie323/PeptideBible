import Foundation

// MARK: - Article (from Supabase)

struct Article: Codable, Identifiable {
    let id: UUID
    let peptideID: UUID?
    let title: String
    let body: String
    let sourceURL: String?
    let publishedAt: Date
    let category: ArticleCategory

    enum CodingKeys: String, CodingKey {
        case id
        case peptideID = "peptide_id"
        case title, body
        case sourceURL = "source_url"
        case publishedAt = "published_at"
        case category
    }
}

enum ArticleCategory: String, Codable {
    case research = "Research"
    case news = "News"
    case rankingChange = "Ranking Change"
    case regulation = "Regulation"
    case secretLab = "Secret Lab"
}
