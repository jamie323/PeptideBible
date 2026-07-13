import XCTest
@testable import PeptideBible

final class OnboardingViewModelTests: XCTestCase {
    func testKnowledgeStepRequiresSelection() {
        let viewModel = OnboardingViewModel()
        viewModel.currentPage = 1

        XCTAssertFalse(viewModel.canAdvance)

        viewModel.knowledgeLevel = "beginner"

        XCTAssertTrue(viewModel.canAdvance)
    }

    func testGoalsStepRequiresAtLeastOneGoal() {
        let viewModel = OnboardingViewModel()
        viewModel.currentPage = 2

        XCTAssertFalse(viewModel.canAdvance)

        viewModel.selectedGoals.insert("Recovery")

        XCTAssertTrue(viewModel.canAdvance)
    }

    func testAdvanceStopsWhenCurrentStepIsIncomplete() {
        let viewModel = OnboardingViewModel()
        viewModel.currentPage = 2

        viewModel.advance()

        XCTAssertEqual(viewModel.currentPage, 2)

        viewModel.selectedGoals.insert("Recovery")
        viewModel.advance()

        XCTAssertEqual(viewModel.currentPage, 3)
    }

    func testStageMetadataMatchesNarrativeFlow() {
        let viewModel = OnboardingViewModel()

        XCTAssertEqual(viewModel.totalPages, 6)
        XCTAssertEqual(viewModel.progressTitle, "Welcome")
        XCTAssertEqual(viewModel.progressDetail, "Start with the essentials")
        XCTAssertEqual(viewModel.continueLabel, "Start")

        viewModel.currentPage = 4
        XCTAssertEqual(viewModel.progressTitle, "Stay in the Loop")
        XCTAssertEqual(viewModel.progressDetail, "Choose how you want reminders")

        viewModel.currentPage = 5
        XCTAssertEqual(viewModel.progressTitle, "You're Ready")
        XCTAssertEqual(viewModel.progressDetail, "Start inside the app with a focused first step")
    }

    func testOnboardingAnswersBuildPersonalizedGoalReportInput() {
        let viewModel = OnboardingViewModel()
        viewModel.knowledgeLevel = "intermediate"
        viewModel.selectedGoals = ["Weight Loss", "Recovery"]
        viewModel.currentPeptides = ["Semaglutide"]
        viewModel.interestedInSecret = true

        let input = viewModel.goalReportInput

        XCTAssertEqual(input.experience, .intermediate)
        XCTAssertEqual(input.evidencePreference, .frontierAllowed)
        XCTAssertEqual(input.goals, ["Recovery", "Weight Loss"])
        XCTAssertEqual(input.currentPeptides, ["Semaglutide"])
    }
}
