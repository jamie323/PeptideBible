import Foundation

struct PaywallCTAState: Equatable {
    let title: String
    let detail: String
    let isDisabled: Bool

    static func make(
        selectedPlan: SubscriptionService.SubscriptionPlan,
        hasProduct: Bool,
        hasIntroOffer: Bool = false,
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
                title: "Retry App Store Pricing",
                detail: "Live pricing appears as soon as the App Store responds.",
                isDisabled: false
            )
        }

        switch selectedPlan {
        case .yearly:
            return PaywallCTAState(
                title: hasIntroOffer ? "Start 7-Day Free Trial" : "Start Yearly Membership",
                detail: hasIntroOffer ? "Then billed yearly through the App Store. Cancel anytime." : "Billed yearly through the App Store. Cancel anytime.",
                isDisabled: false
            )
        case .monthly:
            return PaywallCTAState(
                title: "Start Monthly Membership",
                detail: "Billed monthly through the App Store. Cancel anytime.",
                isDisabled: false
            )
        case .lifetime:
            return PaywallCTAState(
                title: "Unlock Lifetime Access",
                detail: "One-time App Store purchase.",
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

enum PaywallPurchaseErrorMessage {
    static func make(from message: String) -> String {
        let normalized = message.lowercased()

        if normalized.contains("not available") || normalized.contains("unavailable") {
            return "This plan is not available in the App Store sandbox yet. Check the product in App Store Connect, then tap Retry App Store Pricing."
        }

        if normalized.contains("network") || normalized.contains("internet") {
            return "The App Store could not be reached. Check your connection and try again."
        }

        return message.isEmpty ? "Purchase failed. Please try again." : message
    }
}
