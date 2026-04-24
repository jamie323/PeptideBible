import Foundation

struct PaywallCTAState: Equatable {
    let title: String
    let detail: String
    let isDisabled: Bool

    static func make(
        selectedPlan: SubscriptionService.SubscriptionPlan,
        hasProduct: Bool,
        isPurchasing: Bool,
        isRestoring: Bool
    ) -> PaywallCTAState {
        if isPurchasing {
            return PaywallCTAState(
                title: "Purchasing…",
                detail: "Confirm the subscription in the App Store sheet.",
                isDisabled: true
            )
        }

        if isRestoring {
            return PaywallCTAState(
                title: "Restoring…",
                detail: "Checking your previous purchases.",
                isDisabled: true
            )
        }

        guard hasProduct else {
            return PaywallCTAState(
                title: "Connecting to App Store…",
                detail: "Live pricing appears as soon as the App Store responds.",
                isDisabled: true
            )
        }

        switch selectedPlan {
        case .yearly:
            return PaywallCTAState(
                title: "Start Yearly Membership",
                detail: "Billed yearly through the App Store. Cancel anytime.",
                isDisabled: false
            )
        case .monthly:
            return PaywallCTAState(
                title: "Start Monthly Membership",
                detail: "Billed monthly through the App Store. Cancel anytime.",
                isDisabled: false
            )
        case .free:
            return PaywallCTAState(
                title: "Continue Free",
                detail: "No subscription required.",
                isDisabled: false
            )
        }
    }
}
