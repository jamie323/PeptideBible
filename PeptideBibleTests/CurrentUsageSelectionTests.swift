import XCTest
@testable import PeptideBible

final class CurrentUsageSelectionTests: XCTestCase {
    func testNoneYetClearsExistingSelections() {
        let selection = Set(["BPC-157", "Semaglutide"])

        let result = CurrentUsageSelection.noneYet(from: selection)

        XCTAssertTrue(result.isEmpty)
    }

    func testToggleAddsAndRemovesPeptide() {
        let selected = CurrentUsageSelection.toggled("BPC-157", in: [])
        let cleared = CurrentUsageSelection.toggled("BPC-157", in: selected)

        XCTAssertEqual(selected, ["BPC-157"])
        XCTAssertTrue(cleared.isEmpty)
    }
}
