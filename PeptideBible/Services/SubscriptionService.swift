import Foundation
import RevenueCat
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
        case lifetime
    }

    // Product IDs — must match App Store Connect
    static let monthlyID = "com.vulcanforged.peptidebible.monthly"
    static let yearlyID = "com.vulcanforged.peptidebible.yearly"
    static let lifetimeID = "com.vulcanforged.peptidebible.lifetime"
    private static let testerPremiumOverrideKey = "testerPremiumOverrideEnabled"

    private(set) var testerPremiumOverrideEnabled: Bool

    static func productID(for plan: SubscriptionPlan) -> String? {
        switch plan {
        case .free:
            nil
        case .monthly:
            monthlyID
        case .yearly:
            yearlyID
        case .lifetime:
            lifetimeID
        }
    }

    static func plan(forActiveProductIDs productIDs: [String]) -> SubscriptionPlan {
        let identifiers = Set(productIDs)

        if identifiers.contains(lifetimeID) {
            return .lifetime
        }

        if identifiers.contains(yearlyID) {
            return .yearly
        }

        if identifiers.contains(monthlyID) {
            return .monthly
        }

        return .free
    }

    var isTesterOverrideAvailable: Bool {
        Self.testerOverrideAvailable()
    }

    var hasPremiumAccess: Bool {
        isSubscribed || (isTesterOverrideAvailable && testerPremiumOverrideEnabled)
    }

    private init() {
        let storedOverride = UserDefaults.standard.bool(forKey: Self.testerPremiumOverrideKey)
        let allowedOverride = Self.testerOverrideAvailable() && storedOverride
        testerPremiumOverrideEnabled = allowedOverride

        if storedOverride != allowedOverride {
            UserDefaults.standard.set(allowedOverride, forKey: Self.testerPremiumOverrideKey)
        }
    }

    // MARK: - Load Products

    func loadProducts() async {
        do {
            let loadedProducts = try await Product.products(for: [
                Self.monthlyID,
                Self.yearlyID,
                Self.lifetimeID
            ])
            let sortedProducts = loadedProducts.sorted { lhs, rhs in
                let order = [Self.yearlyID, Self.monthlyID, Self.lifetimeID]
                let lhsIndex = order.firstIndex(of: lhs.id) ?? .max
                let rhsIndex = order.firstIndex(of: rhs.id) ?? .max
                return lhsIndex < rhsIndex
            }
            await MainActor.run {
                products = sortedProducts
            }
        } catch {
            print("Failed to load products: \(error)")
        }
    }

    // MARK: - Purchase

    func purchase(_ product: Product) async throws -> Bool {
        let wasSubscribedBefore = isSubscribed
        let result = try await product.purchase()

        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            await syncRevenueCatPurchaseIfPossible(result)
            await transaction.finish()
            await updateSubscriptionStatus()
            if !wasSubscribedBefore && isSubscribed {
                await MainActor.run {
                    CelebrationManager.shared.trigger(.subscribed)
                }
            }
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
        if RevenueCatConfiguration.isConfigured {
            do {
                let customerInfo = try await Purchases.shared.restorePurchases()
                await apply(customerInfo: customerInfo)
                return
            } catch {
                print("RevenueCat restore failed: \(error)")
            }
        }

        try? await AppStore.sync()
        await updateSubscriptionStatus()
    }

    // MARK: - Check Status

    func updateSubscriptionStatus() async {
        if RevenueCatConfiguration.isConfigured {
            do {
                let customerInfo = try await Purchases.shared.customerInfo()
                await apply(customerInfo: customerInfo)
                return
            } catch {
                print("RevenueCat customer info fetch failed: \(error)")
            }
        }

        await updateSubscriptionStatusFromStoreKit()
    }

    private func updateSubscriptionStatusFromStoreKit() async {
        for await result in Transaction.currentEntitlements {
            if let transaction = try? checkVerified(result) {
                if transaction.productID == Self.lifetimeID {
                    await MainActor.run {
                        isSubscribed = true
                        currentPlan = .lifetime
                    }
                    return
                } else if transaction.productID == Self.monthlyID {
                    await MainActor.run {
                        isSubscribed = true
                        currentPlan = .monthly
                    }
                    return
                } else if transaction.productID == Self.yearlyID {
                    await MainActor.run {
                        isSubscribed = true
                        currentPlan = .yearly
                    }
                    return
                }
            }
        }
        await MainActor.run {
            isSubscribed = false
            currentPlan = .free
        }
    }

    // MARK: - Helpers

    private func checkVerified<T>(_ result: StoreKit.VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw SubscriptionError.verificationFailed
        case .verified(let safe):
            return safe
        }
    }

    func canAccess(_ peptide: Peptide) -> Bool {
        peptide.isFree || hasPremiumAccess
    }

    func canAccessSecretLab() -> Bool {
        hasPremiumAccess
    }

    @MainActor
    func setTesterPremiumOverride(_ enabled: Bool) {
        let allowedOverride = isTesterOverrideAvailable && enabled
        testerPremiumOverrideEnabled = allowedOverride
        UserDefaults.standard.set(allowedOverride, forKey: Self.testerPremiumOverrideKey)
    }

    func product(for plan: SubscriptionPlan) -> Product? {
        guard let productID = Self.productID(for: plan) else { return nil }
        return products.first { $0.id == productID }
    }

    @MainActor
    private func apply(plan: SubscriptionPlan) {
        isSubscribed = plan != .free
        currentPlan = plan
    }

    private func apply(customerInfo: CustomerInfo) async {
        let plan = Self.plan(forActiveProductIDs: Array(customerInfo.activeSubscriptions))
        await MainActor.run {
            apply(plan: plan)
        }
    }

    private func syncRevenueCatPurchaseIfPossible(_ result: Product.PurchaseResult) async {
        guard RevenueCatConfiguration.isConfigured else { return }

        do {
            _ = try await Purchases.shared.recordPurchase(result)
            let customerInfo = try await Purchases.shared.customerInfo()
            await apply(customerInfo: customerInfo)
        } catch {
            print("RevenueCat purchase sync failed: \(error)")
        }
    }

    static func isSandboxReceipt(_ url: URL?) -> Bool {
        url?.lastPathComponent == "sandboxReceipt"
    }

    static func testerOverrideAvailable(receiptURL: URL? = Bundle.main.appStoreReceiptURL) -> Bool {
        #if DEBUG
        return true
        #else
        return isSandboxReceipt(receiptURL)
        #endif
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
