import XCTest
@testable import PeptideBible

final class PaywallCTAStateTests: XCTestCase {
    func testLoadingStateDisablesPrimaryActionUntilProductsArrive() {
        let state = PaywallCTAState.make(
            selectedPlan: .yearly,
            hasProduct: false,
            isPurchasing: false,
            isRestoring: false
        )

        XCTAssertEqual(state.title, "Connecting to App Store…")
        XCTAssertEqual(state.detail, "Live pricing appears as soon as the App Store responds.")
        XCTAssertTrue(state.isDisabled)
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
}
