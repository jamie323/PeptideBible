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
        XCTAssertEqual(
            SubscriptionService.productID(for: .lifetime),
            SubscriptionService.lifetimeID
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

    func testPlanUsesLifetimeWhenLifetimeProductIsActive() {
        let plan = SubscriptionService.plan(forActiveProductIDs: [
            SubscriptionService.monthlyID,
            SubscriptionService.yearlyID,
            SubscriptionService.lifetimeID
        ])

        XCTAssertEqual(plan, .lifetime)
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

    func testPlanKeepsAccessWhenRevenueCatEntitlementIsActive() {
        let plan = SubscriptionService.plan(
            forActiveProductIDs: [
                "com.vulcanforged.peptidebible.unknown"
            ],
            activeEntitlementIDs: [
                SubscriptionService.premiumEntitlementID
            ]
        )

        XCTAssertNotEqual(plan, .free)
    }

    func testPremiumEntitlementMatchingToleratesRevenueCatFormattingDifferences() {
        XCTAssertTrue(SubscriptionService.isPremiumEntitlementID(" the peptide bible pro "))
        XCTAssertTrue(SubscriptionService.isPremiumEntitlementID("THE PEPTIDE BIBLE PRO"))
    }

    func testVerifiedStoreKitPurchaseKeepsAccessWhenRevenueCatIsStale() {
        let plan = SubscriptionService.resolvedPurchasePlan(
            verifiedStoreKitProductID: SubscriptionService.monthlyID,
            revenueCatProductIDs: [],
            activeEntitlementIDs: []
        )

        XCTAssertEqual(plan, .monthly)
    }

    func testVerifiedStoreKitPurchaseIsNotDowngradedByUnrelatedRevenueCatInfo() {
        let plan = SubscriptionService.resolvedPurchasePlan(
            verifiedStoreKitProductID: SubscriptionService.yearlyID,
            revenueCatProductIDs: ["com.vulcanforged.peptidebible.unknown"],
            activeEntitlementIDs: ["unrelated_entitlement"]
        )

        XCTAssertEqual(plan, .yearly)
    }

    func testVerifiedPurchasePathImmediatelyAppliesPaidAccessAndDisablesQAFreeMode() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let serviceURL = repositoryURL.appendingPathComponent("PeptideBible/Services/SubscriptionService.swift")
        let source = try String(contentsOf: serviceURL, encoding: .utf8)

        XCTAssertTrue(
            source.contains("applyPaidPurchasePlan(verifiedPlan)"),
            "A verified StoreKit purchase should unlock locally before waiting for RevenueCat to refresh."
        )
        XCTAssertTrue(
            source.contains("qaForceFreeMode = false"),
            "A verified paid purchase or restore should disable QA/free-mode gating so premium features unlock immediately."
        )
        XCTAssertTrue(
            source.contains("disableQAFreeModeForPaidPlan(plan)"),
            "A later RevenueCat entitlement refresh should also clear QA/free-mode gating instead of relocking paid testers."
        )
    }

    func testPlanFallsBackToFreeWhenOnlyUnrelatedRevenueCatEntitlementIsActive() {
        let plan = SubscriptionService.plan(
            forActiveProductIDs: [],
            activeEntitlementIDs: [
                "unrelated_entitlement"
            ]
        )

        XCTAssertEqual(plan, .free)
    }

    func testPremiumPeptideOpensPaywallForFreeUsers() {
        let peptide = PeptideCatalog.premiumRealProfiles.first { !$0.isFree }!

        XCTAssertEqual(
            SubscriptionService.accessAction(for: peptide, hasPremiumAccess: false),
            .presentPaywall
        )
        XCTAssertEqual(
            SubscriptionService.accessAction(for: peptide, hasPremiumAccess: true),
            .openDetail
        )
    }

    func testSecretLabRequiresPremiumAccess() {
        XCTAssertFalse(SubscriptionService.canAccessSecretLab(hasPremiumAccess: false))
        XCTAssertTrue(SubscriptionService.canAccessSecretLab(hasPremiumAccess: true))
    }

    func testQAFreeModeCanGatePremiumForTestFlightPurchaseFlow() {
        XCTAssertTrue(
            SubscriptionService.resolvedPremiumAccess(isSubscribed: true, qaForceFreeMode: false)
        )
        XCTAssertFalse(
            SubscriptionService.resolvedPremiumAccess(isSubscribed: true, qaForceFreeMode: true)
        )
        XCTAssertFalse(
            SubscriptionService.resolvedPremiumAccess(isSubscribed: false, qaForceFreeMode: false)
        )
    }

    func testPurchaseTestingDefaultsToFreeModeUntilTesterChoosesOtherwise() {
        XCTAssertTrue(
            SubscriptionService.initialQAForceFreeMode(
                isPurchaseTestingAvailable: true,
                hasSavedPreference: false,
                savedPreference: false
            )
        )
        XCTAssertFalse(
            SubscriptionService.initialQAForceFreeMode(
                isPurchaseTestingAvailable: false,
                hasSavedPreference: false,
                savedPreference: false
            )
        )
        XCTAssertFalse(
            SubscriptionService.initialQAForceFreeMode(
                isPurchaseTestingAvailable: true,
                hasSavedPreference: true,
                savedPreference: false
            )
        )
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
