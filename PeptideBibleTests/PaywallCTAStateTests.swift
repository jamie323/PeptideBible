import XCTest
@testable import PeptideBible

final class PaywallCTAStateTests: XCTestCase {
    func testMissingProductsShowsRetryAction() {
        let state = PaywallCTAState.make(
            selectedPlan: .yearly,
            hasProduct: false,
            isPurchasing: false,
            isRestoring: false
        )

        XCTAssertEqual(state.title, "Retry App Store Pricing")
        XCTAssertEqual(state.detail, "Live pricing appears as soon as the App Store responds.")
        XCTAssertFalse(state.isDisabled)
    }

    func testReadyStateReflectsSelectedYearlyPlan() {
        let state = PaywallCTAState.make(
            selectedPlan: .yearly,
            hasProduct: true,
            isPurchasing: false,
            isRestoring: false
        )

        XCTAssertEqual(state.title, "Start Yearly Membership")
        XCTAssertEqual(state.detail, "Billed yearly through the App Store. Cancel anytime.")
        XCTAssertFalse(state.isDisabled)
    }

    func testYearlyIntroOfferUsesTrialCTA() {
        let state = PaywallCTAState.make(
            selectedPlan: .yearly,
            hasProduct: true,
            hasIntroOffer: true,
            isPurchasing: false,
            isRestoring: false
        )

        XCTAssertEqual(state.title, "Start 7-Day Free Trial")
        XCTAssertEqual(state.detail, "Then billed yearly through the App Store. Cancel anytime.")
        XCTAssertFalse(state.isDisabled)
    }

    func testLifetimePlanUsesOneTimeCTA() {
        let state = PaywallCTAState.make(
            selectedPlan: .lifetime,
            hasProduct: true,
            isPurchasing: false,
            isRestoring: false
        )

        XCTAssertEqual(state.title, "Unlock Lifetime Access")
        XCTAssertEqual(state.detail, "One-time App Store purchase.")
        XCTAssertFalse(state.isDisabled)
    }

    func testPurchasingStateShowsConfirmationCopy() {
        let state = PaywallCTAState.make(
            selectedPlan: .monthly,
            hasProduct: true,
            isPurchasing: true,
            isRestoring: false
        )

        XCTAssertEqual(state.title, "Purchasing…")
        XCTAssertEqual(state.detail, "Confirm the subscription in the App Store sheet.")
        XCTAssertTrue(state.isDisabled)
    }

    func testRestoringStateShowsRestoreCopy() {
        let state = PaywallCTAState.make(
            selectedPlan: .monthly,
            hasProduct: true,
            isPurchasing: false,
            isRestoring: true
        )

        XCTAssertEqual(state.title, "Restoring…")
        XCTAssertEqual(state.detail, "Checking your previous purchases.")
        XCTAssertTrue(state.isDisabled)
    }

    func testUnavailablePurchaseErrorUsesActionableSandboxCopy() {
        let message = PaywallPurchaseErrorMessage.make(from: "This item is not available.")

        XCTAssertEqual(
            message,
            "This plan is not available in the App Store sandbox yet. Check the product in App Store Connect, then tap Retry App Store Pricing."
        )
    }
}
