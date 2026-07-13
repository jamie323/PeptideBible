import XCTest
@testable import PeptideBible

final class AppStartupPolicyTests: XCTestCase {
    func testDoesNotPrefetchProductsDuringStandardAppLaunch() {
        XCTAssertFalse(AppStartupPolicy.shouldLoadProductsOnLaunch(for: nil))
    }

    func testDoesNotPrefetchProductsForJourneyScreenshotLaunch() {
        XCTAssertFalse(AppStartupPolicy.shouldLoadProductsOnLaunch(for: .journey))
    }

    func testRefreshesEntitlementsDuringStandardLaunchOnly() {
        XCTAssertTrue(AppStartupPolicy.shouldRefreshEntitlementsOnLaunch(for: nil))
        XCTAssertFalse(AppStartupPolicy.shouldRefreshEntitlementsOnLaunch(for: .detail))
    }

    func testConfiguresRevenueCatDuringStandardLaunchOnly() {
        XCTAssertTrue(AppStartupPolicy.shouldConfigureRevenueCatOnLaunch(for: nil))
        XCTAssertFalse(AppStartupPolicy.shouldConfigureRevenueCatOnLaunch(for: .paywall))
    }
}
