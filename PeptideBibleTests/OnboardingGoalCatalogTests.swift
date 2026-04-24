import XCTest
@testable import PeptideBible

final class OnboardingGoalCatalogTests: XCTestCase {
    func testGoalsAreTrimmedToFourHighSignalOptions() {
        let goals = OnboardingGoalCatalog.options

        XCTAssertEqual(goals.count, 4)
        XCTAssertEqual(
            goals.map(\.name),
            [
                "Weight Loss",
                "Recovery",
                "Performance",
                "Better Sleep"
            ]
        )
    }
}
