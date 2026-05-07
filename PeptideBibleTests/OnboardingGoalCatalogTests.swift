import XCTest
@testable import PeptideBible

final class OnboardingGoalCatalogTests: XCTestCase {
    func testGoalsMatchDiscoverTaxonomy() {
        let goals = OnboardingGoalCatalog.options

        XCTAssertEqual(goals.count, 10)
        XCTAssertEqual(
            goals.map(\.name),
            [
                "Anti-Aging",
                "Weight Loss",
                "Muscle Growth",
                "Cognitive",
                "Recovery",
                "Sleep",
                "Skin & Hair",
                "Longevity",
                "Mood",
                "Sexual Health"
            ]
        )
    }
}
