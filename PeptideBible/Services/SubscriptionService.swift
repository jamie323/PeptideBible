import Foundation
import StoreKit

// MARK: - Subscription Service

@Observable
final class SubscriptionService {
    static let shared = SubscriptionService()

    private(set) var isSubscribed = false
    private(set) var currentPlan: SubscriptionPlan = .free
    private(set) var products: [Product] = []

    enum SubscriptionPlan: String {
        case free
        case monthly
        case yearly
    }

    // Product IDs — must match App Store Connect
    static let monthlyID = "com.vulcanforged.peptidebible.monthly"
    static let yearlyID = "com.vulcanforged.peptidebible.yearly"

    private init() {}

    // MARK: - Load Products

    func loadProducts() async {
        do {
            products = try await Product.products(for: [
                Self.monthlyID,
                Self.yearlyID
            ])
        } catch {
            print("Failed to load products: \(error)")
        }
    }

    // MARK: - Purchase

    func purchase(_ product: Product) async throws -> Bool {
        let result = try await product.purchase()

        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            await transaction.finish()
            await updateSubscriptionStatus()
            return true
        case .userCancelled:
            return false
        case .pending:
            return false
        @unknown default:
            return false
        }
    }

    // MARK: - Restore

    func restorePurchases() async {
        try? await AppStore.sync()
        await updateSubscriptionStatus()
    }

    // MARK: - Check Status

    func updateSubscriptionStatus() async {
        for await result in Transaction.currentEntitlements {
            if let transaction = try? checkVerified(result) {
                if transaction.productID == Self.monthlyID {
                    isSubscribed = true
                    currentPlan = .monthly
                    return
                } else if transaction.productID == Self.yearlyID {
                    isSubscribed = true
                    currentPlan = .yearly
                    return
                }
            }
        }
        isSubscribed = false
        currentPlan = .free
    }

    // MARK: - Helpers

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw SubscriptionError.verificationFailed
        case .verified(let safe):
            return safe
        }
    }

    func canAccess(_ peptide: Peptide) -> Bool {
        peptide.isFree || isSubscribed
    }

    func canAccessSecretLab() -> Bool {
        isSubscribed
    }
}

enum SubscriptionError: LocalizedError {
    case verificationFailed

    var errorDescription: String? {
        switch self {
        case .verificationFailed: "Transaction verification failed"
        }
    }
}
