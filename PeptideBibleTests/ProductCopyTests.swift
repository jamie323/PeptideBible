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

    func testStackDoseInputFormatsAmountWithSelectedUnit() {
        let input = StackDoseInput(amount: "2.5", unit: "mg")

        XCTAssertEqual(input.formattedDose, "2.5 mg")
    }

    func testStackDoseInputRejectsUnsafeOrUnclearAmounts() {
        XCTAssertNil(StackDoseInput(amount: "", unit: "mg").validationError)
        XCTAssertEqual(StackDoseInput(amount: "abc", unit: "mg").validationError, "Enter a number.")
        XCTAssertEqual(StackDoseInput(amount: "-1", unit: "mg").validationError, "Dose must be above zero.")
        XCTAssertEqual(StackDoseInput(amount: "100000", unit: "mg").validationError, "Dose looks too high. Check the unit.")
    }

    func testRouteDisplayNamesAvoidUnexplainedAcronyms() {
        XCTAssertEqual(AdministrationRoute.subcutaneous.displayName, "Subcutaneous")
        XCTAssertEqual(AdministrationRoute.intramuscular.displayName, "Intramuscular")
        XCTAssertEqual(AdministrationRoute.intravenous.displayName, "Intravenous")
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
