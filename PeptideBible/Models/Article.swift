import Foundation

// MARK: - Article (from Supabase)

struct Article: Codable, Identifiable, Hashable {
    let id: UUID
    let peptideID: UUID?
    let title: String
    let body: String
    let sourceURL: String?
    let publishedAt: Date
    let category: ArticleCategory
    let frontierTier: FrontierTier?
    let truthSignal: TruthSignal?
    let credibilityScore: Int?
    let hypeScore: Int?
    let disclaimer: String?

    enum CodingKeys: String, CodingKey {
        case id
        case peptideID = "peptide_id"
        case title, body
        case sourceURL = "source_url"
        case publishedAt = "published_at"
        case category
        case frontierTier = "frontier_tier"
        case truthSignal = "truth_signal"
        case credibilityScore = "credibility_score"
        case hypeScore = "hype_score"
        case disclaimer
    }

    init(
        id: UUID,
        peptideID: UUID?,
        title: String,
        body: String,
        sourceURL: String?,
        publishedAt: Date,
        category: ArticleCategory,
        frontierTier: FrontierTier? = nil,
        truthSignal: TruthSignal? = nil,
        credibilityScore: Int? = nil,
        hypeScore: Int? = nil,
        disclaimer: String? = nil
    ) {
        self.id = id
        self.peptideID = peptideID
        self.title = title
        self.body = body
        self.sourceURL = sourceURL
        self.publishedAt = publishedAt
        self.category = category
        self.frontierTier = frontierTier
        self.truthSignal = truthSignal
        self.credibilityScore = credibilityScore
        self.hypeScore = hypeScore
        self.disclaimer = disclaimer
    }
}

enum ArticleCategory: String, Codable {
    case research = "Research"
    case news = "News"
    case rankingChange = "Ranking Change"
    case regulation = "Regulation"
    case secretLab = "Secret Lab"
}

enum FrontierTier: String, Codable {
    case verifiedFrontier = "verified_frontier"
    case speculativeFrontier = "speculative_frontier"
    case mythical = "mythical"

    var title: String {
        switch self {
        case .verifiedFrontier: "Verified Frontier"
        case .speculativeFrontier: "Speculative Frontier"
        case .mythical: "Mythical / Unconfirmed"
        }
    }
}

enum TruthSignal: String, Codable {
    case verified = "verified"
    case partiallyVerified = "partially_verified"
    case weakEvidence = "weak_evidence"
    case anecdotal = "anecdotal"
    case unconfirmed = "unconfirmed"
    case blocked = "blocked"

    var title: String {
        switch self {
        case .verified: "Verified"
        case .partiallyVerified: "Partially Verified"
        case .weakEvidence: "Weak Evidence"
        case .anecdotal: "Anecdotal"
        case .unconfirmed: "Unconfirmed"
        case .blocked: "Blocked"
        }
    }
}
