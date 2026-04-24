import XCTest
@testable import PeptideBible

final class SubscriptionServiceTests: XCTestCase {
    func testMapsProductIDsForPaidPlans() {
        XCTAssertEqual(
            SubscriptionService.productID(for: .monthly),
            SubscriptionService.monthlyID
        )
        XCTAssertEqual(
            SubscriptionService.productID(for: .yearly),
            SubscriptionService.yearlyID
        )
    }

    func testFreePlanHasNoProductID() {
        XCTAssertNil(SubscriptionService.productID(for: .free))
    }

    func testPlanUsesYearlyWhenYearlyProductIsActive() {
        let plan = SubscriptionService.plan(forActiveProductIDs: [
            SubscriptionService.monthlyID,
            SubscriptionService.yearlyID
        ])

        XCTAssertEqual(plan, .yearly)
    }

    func testPlanUsesMonthlyWhenOnlyMonthlyProductIsActive() {
        let plan = SubscriptionService.plan(forActiveProductIDs: [
            SubscriptionService.monthlyID
        ])

        XCTAssertEqual(plan, .monthly)
    }

    func testPlanFallsBackToFreeWhenNoKnownProductsAreActive() {
        let plan = SubscriptionService.plan(forActiveProductIDs: [
            "com.vulcanforged.peptidebible.unknown"
        ])

        XCTAssertEqual(plan, .free)
    }

    func testNormalizeRevenueCatPublicAPIKeyTrimsWhitespace() {
        let key = RevenueCatConfiguration.normalizedPublicAPIKey("  appl_test_key  ")

        XCTAssertEqual(key, "appl_test_key")
    }

    func testNormalizeRevenueCatPublicAPIKeyRejectsBlankValues() {
        XCTAssertNil(RevenueCatConfiguration.normalizedPublicAPIKey("   "))
    }

    func testRevenueCatConfigurationRejectsTestStoreKeysForShippingBuilds() {
        XCTAssertTrue(RevenueCatConfiguration.isTestStorePublicAPIKey("test_NEIyUDSOJBFdvIDtqGhTYwhTmJI"))
        XCTAssertFalse(RevenueCatConfiguration.isTestStorePublicAPIKey("appl_live_123"))
    }
}
