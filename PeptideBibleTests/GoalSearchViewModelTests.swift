import XCTest
@testable import PeptideBible

final class GoalSearchViewModelTests: XCTestCase {
    func testMoodGoalMapsToMoodCluster() {
        let categories = GoalSearchViewModel.matchingCategories(for: ["Mood"])

        XCTAssertEqual(categories, [.moodAnxiety, .cognitive, .sleep])
    }

    func testMultipleGoalsUnionTheirCategories() {
        let categories = GoalSearchViewModel.matchingCategories(for: ["Recovery", "Weight Loss", "Mood"])

        XCTAssertEqual(categories, [.recovery, .immune, .muscleGrowth, .weightLoss, .experimental, .longevity, .moodAnxiety, .cognitive, .sleep])
    }

    func testWeightLossDiscoveryReturnsFullCatalogMatchesNotJustPreview() {
        let matches = GoalSearchViewModel.matches(
            for: ["Weight Loss"],
            in: PeptideCatalog.build()
        )

        XCTAssertGreaterThan(matches.count, 4)
        XCTAssertTrue(matches.allSatisfy { [.weightLoss, .experimental, .longevity].contains($0.category) })
    }

    func testApprovedEvidencePreferenceFiltersToApprovedEntries() {
        let matches = GoalSearchViewModel.matches(
            for: ["Weight Loss"],
            in: PeptideCatalog.build(),
            evidencePreference: .approved
        )

        XCTAssertFalse(matches.isEmpty)
        XCTAssertTrue(matches.allSatisfy { $0.evidenceBand == .approvedHumanUse })
    }

    @MainActor
    func testSearchLoadsResultsAndMarksSearchComplete() async {
        let viewModel = GoalSearchViewModel()
        viewModel.toggleGoal("Recovery")

        await viewModel.search()

        XCTAssertTrue(viewModel.hasSearched)
        XCTAssertFalse(viewModel.isSearching)
        XCTAssertFalse(viewModel.results.isEmpty)
        XCTAssertTrue(viewModel.results.allSatisfy { [.recovery, .immune, .muscleGrowth].contains($0.category) })
    }
}
