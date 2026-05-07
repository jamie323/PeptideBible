import XCTest
@testable import PeptideBible

final class ProductCopyTests: XCTestCase {
    func testOnboardingGoalCatalogMatchesDiscoverOutcomes() {
        XCTAssertEqual(OnboardingGoalCatalog.options.count, 10)
        XCTAssertEqual(
            OnboardingGoalCatalog.options.map(\.name),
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

    func testJourneyEmptyStateHasClearPrimaryAction() {
        XCTAssertEqual(JourneyScreenCopy.emptyStateActionTitle, "Build My Stack")
        XCTAssertEqual(JourneyScreenCopy.emptyStateDetail, "Tap below to add your first peptide.")
    }

    func testStackEntryCatalogKeepsOnlyThreeFrequencyChoices() {
        XCTAssertEqual(
            StackEntryCatalog.frequencies.map(\.label),
            ["Daily", "Every Other Day", "Weekly"]
        )
        XCTAssertEqual(StackEntryCatalog.routes, ["SubQ", "IM", "Oral"])
    }

    func testSecretLabFeaturedCardHasSharperExplorationCTA() {
        XCTAssertEqual(SecretLabScreenCopy.featuredCTA, "Open Radar")
        XCTAssertEqual(HomeScreenCopy.exploreTitle, "Start here")
    }

    func testMainTabsUseShortLabelsForReadability() {
        XCTAssertEqual(AppTab.home.title, "Home")
        XCTAssertEqual(AppTab.encyclopedia.title, "Bible")
        XCTAssertEqual(AppTab.goalSearch.title, "Discover")
        XCTAssertEqual(AppTab.secretLab.title, "Lab")
        XCTAssertEqual(AppTab.journey.title, "Track")
    }
}
