import XCTest
@testable import PeptideBible

final class NewsFeedViewModelTests: XCTestCase {
    func testArticlesAreSortedNewestFirst() {
        let vm = NewsFeedViewModel()

        let articles = vm.articles
        let sortedIDs = articles.sorted { $0.publishedAt > $1.publishedAt }.map(\.id)

        XCTAssertFalse(articles.isEmpty)
        XCTAssertEqual(articles.map(\.id), sortedIDs)
    }

    func testShareTextIncludesSourceLinkWhenAvailable() {
        let vm = NewsFeedViewModel()
        let article = Article(
            id: UUID(),
            peptideID: nil,
            title: "Retatrutide update",
            body: "A new study update.",
            sourceURL: "https://example.com/update",
            publishedAt: .now,
            category: .research,
            frontierTier: nil,
            truthSignal: nil,
            credibilityScore: nil,
            hypeScore: nil,
            disclaimer: nil
        )

        let shareText = vm.shareText(for: article)

        XCTAssertTrue(shareText.contains("Retatrutide update"))
        XCTAssertTrue(shareText.contains("https://example.com/update"))
    }

    func testSecretLabEntriesCarrySourceLinks() {
        let secretLabArticles = ArticleCatalog.build().filter { $0.category == .secretLab }

        XCTAssertFalse(secretLabArticles.isEmpty)
        XCTAssertTrue(secretLabArticles.filter { $0.truthSignal != .unconfirmed }.allSatisfy { $0.sourceURL != nil })
    }

    func testSecretLabEntriesCarryFrontierMetadata() {
        let secretLabArticles = ArticleCatalog.build().filter { $0.category == .secretLab }

        XCTAssertFalse(secretLabArticles.isEmpty)
        XCTAssertTrue(secretLabArticles.allSatisfy { $0.frontierTier != nil })
        XCTAssertTrue(secretLabArticles.allSatisfy { $0.truthSignal != nil })
        XCTAssertTrue(secretLabArticles.allSatisfy { $0.credibilityScore != nil })
        XCTAssertTrue(secretLabArticles.allSatisfy { $0.hypeScore != nil })
        XCTAssertTrue(secretLabArticles.allSatisfy { $0.disclaimer != nil })
    }

    func testUnconfirmedFrontierItemCanExistWithoutPrimarySourceLink() {
        let article = ArticleCatalog.build().first { $0.title.contains("Muscle plus brain-power") }

        XCTAssertNotNil(article)
        XCTAssertEqual(article?.frontierTier, .mythical)
        XCTAssertEqual(article?.truthSignal, .unconfirmed)
        XCTAssertNil(article?.sourceURL)
    }

    func testBrenipatideFrontierItemIsNowSourceAnchored() {
        let article = ArticleCatalog.build().first { $0.title.contains("Brenipatide") }

        XCTAssertNotNil(article)
        XCTAssertEqual(article?.frontierTier, .verifiedFrontier)
        XCTAssertEqual(article?.truthSignal, .partiallyVerified)
        XCTAssertNotNil(article?.sourceURL)
    }
}
