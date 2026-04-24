import XCTest
@testable import PeptideBible

final class GoalSearchViewModelTests: XCTestCase {
    func testMoodGoalMapsToMoodAndAnxietyCategory() {
        let categories = GoalSearchViewModel.matchingCategories(for: ["Mood"])

        XCTAssertEqual(categories, [.moodAnxiety])
    }

    func testMultipleGoalsUnionTheirCategories() {
        let categories = GoalSearchViewModel.matchingCategories(for: ["Recovery", "Weight Loss", "Mood"])

        XCTAssertEqual(categories, [.recovery, .weightLoss, .moodAnxiety])
    }

    @MainActor
    func testSearchLoadsResultsAndMarksSearchComplete() async {
        let viewModel = GoalSearchViewModel()
        viewModel.toggleGoal("Recovery")

        await viewModel.search()

        XCTAssertTrue(viewModel.hasSearched)
        XCTAssertFalse(viewModel.isSearching)
        XCTAssertFalse(viewModel.results.isEmpty)
        XCTAssertTrue(viewModel.results.allSatisfy { $0.category == .recovery })
    }
}
