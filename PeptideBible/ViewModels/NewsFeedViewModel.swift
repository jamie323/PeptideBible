import Foundation

@Observable
final class NewsFeedViewModel {
    let articles: [Article]

    init() {
        self.articles = ArticleCatalog.build().sorted { $0.publishedAt > $1.publishedAt }
    }

    init(articles: [Article]) {
        self.articles = articles.sorted { $0.publishedAt > $1.publishedAt }
    }

    func shareText(for article: Article) -> String {
        var lines = [
            "\(article.title)",
            "",
            "From The Peptide Bible research updates."
        ]

        if let sourceURL = article.sourceURL {
            lines.append(sourceURL)
        }

        return lines.joined(separator: "\n")
    }

    func isPremiumPreview(_ article: Article) -> Bool {
        article.category == .secretLab
    }

    func teaser(for article: Article) -> String {
        article.body
            .replacingOccurrences(of: "\n", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
