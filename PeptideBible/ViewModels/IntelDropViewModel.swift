import Foundation

struct IntelDropPreview: Identifiable {
    let id: UUID
    let publishedAt: Date
    let title: String
    let summary: String
    let sourceURL: String?
    let frontierTier: FrontierTier?
    let truthSignal: TruthSignal?
    let credibilityScore: Int?
    let hypeScore: Int?
}

@Observable
final class IntelDropViewModel {
    let drops: [IntelDropPreview]

    init(articles: [Article] = ArticleCatalog.build()) {
        let allowedCategories: Set<ArticleCategory> = [.research, .regulation, .secretLab]

        self.drops = articles
            .filter { allowedCategories.contains($0.category) }
            .sorted { $0.publishedAt > $1.publishedAt }
            .prefix(3)
            .map {
                IntelDropPreview(
                    id: $0.id,
                    publishedAt: $0.publishedAt,
                    title: $0.title,
                    summary: $0.body,
                    sourceURL: $0.sourceURL,
                    frontierTier: $0.frontierTier,
                    truthSignal: $0.truthSignal,
                    credibilityScore: $0.credibilityScore,
                    hypeScore: $0.hypeScore
                )
            }
    }
}
