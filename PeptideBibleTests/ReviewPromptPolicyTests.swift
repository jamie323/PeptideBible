import XCTest
@testable import PeptideBible

final class ReviewPromptPolicyTests: XCTestCase {
    func testPeptideDeepDiveRequiresFiveViews() {
        let policy = ReviewPromptPolicy(
            peptidesViewed: 4,
            dosesLogged: 0,
            longestStreak: 0
        )

        XCTAssertFalse(policy.shouldPrompt(for: .peptideDeepDive))
        XCTAssertTrue(
            ReviewPromptPolicy(
                peptidesViewed: 5,
                dosesLogged: 0,
                longestStreak: 0
            )
            .shouldPrompt(for: .peptideDeepDive)
        )
    }

    func testDoseLoggedRequiresTenEntries() {
        let policy = ReviewPromptPolicy(
            peptidesViewed: 0,
            dosesLogged: 9,
            longestStreak: 0
        )

        XCTAssertFalse(policy.shouldPrompt(for: .doseLogged))
        XCTAssertTrue(
            ReviewPromptPolicy(
                peptidesViewed: 0,
                dosesLogged: 10,
                longestStreak: 0
            )
            .shouldPrompt(for: .doseLogged)
        )
    }

    func testStreakMilestoneRequiresFourteenDays() {
        let policy = ReviewPromptPolicy(
            peptidesViewed: 0,
            dosesLogged: 0,
            longestStreak: 13
        )

        XCTAssertFalse(policy.shouldPrompt(for: .streakMilestone))
        XCTAssertTrue(
            ReviewPromptPolicy(
                peptidesViewed: 0,
                dosesLogged: 0,
                longestStreak: 14
            )
            .shouldPrompt(for: .streakMilestone)
        )
    }
}
