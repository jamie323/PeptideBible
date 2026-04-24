import XCTest
@testable import PeptideBible

final class SupabaseServiceContentTests: XCTestCase {
    func testFetchArticlesLoadsCuratedLocalUpdates() async {
        let service = SupabaseService.shared

        await service.fetchArticles()

        XCTAssertFalse(service.articles.isEmpty)
        XCTAssertTrue(service.articles.contains { $0.category == .secretLab })
    }
}
