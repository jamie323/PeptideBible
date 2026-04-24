import XCTest
@testable import PeptideBible

final class ProductCopyTests: XCTestCase {
    func testOnboardingGoalCatalogIsTrimmedToFourCoreOutcomes() {
        XCTAssertEqual(OnboardingGoalCatalog.options.count, 4)
        XCTAssertEqual(
            OnboardingGoalCatalog.options.map(\.name),
            [
                "Weight Loss",
                "Recovery",
                "Performance",
                "Better Sleep"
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
        XCTAssertEqual(SecretLabScreenCopy.featuredCTA, "Open Watchlist")
        XCTAssertEqual(HomeScreenCopy.exploreTitle, "Start here")
    }

    func testMainTabsUseShortLabelsForReadability() {
        XCTAssertEqual(AppTab.home.title, "Home")
        XCTAssertEqual(AppTab.encyclopedia.title, "Bible")
        XCTAssertEqual(AppTab.journey.title, "Track")
        XCTAssertEqual(AppTab.secretLab.title, "Lab")
        XCTAssertEqual(AppTab.goalSearch.title, "Goals")
    }
}
