import XCTest
@testable import PeptideBible

final class AppStartupPolicyTests: XCTestCase {
    func testDoesNotPrefetchProductsDuringStandardAppLaunch() {
        XCTAssertFalse(AppStartupPolicy.shouldLoadProductsOnLaunch(for: nil))
    }

    func testDoesNotPrefetchProductsForJourneyScreenshotLaunch() {
        XCTAssertFalse(AppStartupPolicy.shouldLoadProductsOnLaunch(for: .journey))
    }
}
