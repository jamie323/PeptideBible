import XCTest
@testable import PeptideBible

final class IntelDropViewModelTests: XCTestCase {
    func testUsesCuratedBriefingsInNewestFirstOrder() {
        let vm = IntelDropViewModel()

        XCTAssertEqual(vm.drops.count, 3)
        XCTAssertEqual(vm.drops.map(\.title), [
            "Semaglutide remains the approved benchmark in the library",
            "Retatrutide watch: late-stage obesity program stays one of the biggest pipeline stories",
            "Survodutide stays on the watchlist as a differentiated obesity contender"
        ])
        XCTAssertTrue(vm.drops.allSatisfy { $0.sourceURL != nil })
    }

    func testFrontierDropsExposeTierAndTruthSignal() {
        let vm = IntelDropViewModel()
        let frontierDrop = vm.drops.first { $0.frontierTier != nil }

        XCTAssertNotNil(frontierDrop)
        XCTAssertNotNil(frontierDrop?.frontierTier)
        XCTAssertNotNil(frontierDrop?.truthSignal)
        XCTAssertNotNil(frontierDrop?.credibilityScore)
        XCTAssertNotNil(frontierDrop?.hypeScore)
    }
}
