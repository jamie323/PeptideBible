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
    private(set) var qaForceFreeMode = false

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
    static let premiumEntitlementID = "The Peptide Bible Pro"
    private static let qaForceFreeModeKey = "qaForceFreeMode"

    enum PeptideAccessAction: Equatable {
        case openDetail
        case presentPaywall
    }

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

    static func plan(
        forActiveProductIDs productIDs: [String],
        activeEntitlementIDs: [String] = []
    ) -> SubscriptionPlan {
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

        if activeEntitlementIDs.contains(where: isPremiumEntitlementID) {
            // RevenueCat entitlement state is the source of truth for access.
            // If the entitlement is active but StoreKit product IDs are not yet
            // mirrored locally, keep the user unlocked instead of showing stale
            // Peptide Pass gates after a successful purchase/restore.
            return .yearly
        }

        return .free
    }

    static func isPremiumEntitlementID(_ entitlementID: String) -> Bool {
        entitlementID
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .localizedCaseInsensitiveCompare(premiumEntitlementID) == .orderedSame
    }

    static func plan(forVerifiedStoreKitProductID productID: String) -> SubscriptionPlan {
        plan(forActiveProductIDs: [productID])
    }

    static func resolvedPurchasePlan(
        verifiedStoreKitProductID productID: String,
        revenueCatProductIDs: [String],
        activeEntitlementIDs: [String]
    ) -> SubscriptionPlan {
        strongestPlan(
            plan(forVerifiedStoreKitProductID: productID),
            plan(forActiveProductIDs: revenueCatProductIDs, activeEntitlementIDs: activeEntitlementIDs)
        )
    }

    static func accessAction(for peptide: Peptide, hasPremiumAccess: Bool) -> PeptideAccessAction {
        peptide.isFree || hasPremiumAccess ? .openDetail : .presentPaywall
    }

    static func canAccessSecretLab(hasPremiumAccess: Bool) -> Bool {
        hasPremiumAccess
    }

    static func resolvedPremiumAccess(isSubscribed: Bool, qaForceFreeMode: Bool) -> Bool {
        isSubscribed && !qaForceFreeMode
    }

    static func initialQAForceFreeMode(
        isPurchaseTestingAvailable: Bool,
        hasSavedPreference: Bool,
        savedPreference: Bool
    ) -> Bool {
        #if DEBUG
        guard isPurchaseTestingAvailable else { return false }
        return hasSavedPreference ? savedPreference : true
        #else
        return false
        #endif
    }

    static var isPurchaseTestingAvailable: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }

    var hasPremiumAccess: Bool {
        Self.resolvedPremiumAccess(isSubscribed: isSubscribed, qaForceFreeMode: qaForceFreeMode)
    }

    private init() {
        let defaults = UserDefaults.standard
        qaForceFreeMode = Self.initialQAForceFreeMode(
            isPurchaseTestingAvailable: Self.isPurchaseTestingAvailable,
            hasSavedPreference: defaults.object(forKey: Self.qaForceFreeModeKey) != nil,
            savedPreference: defaults.bool(forKey: Self.qaForceFreeModeKey)
        )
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
            let verifiedPlan = Self.plan(forVerifiedStoreKitProductID: transaction.productID)
            await applyPaidPurchasePlan(verifiedPlan)
            await syncRevenueCatPurchaseIfPossible(result, verifiedStoreKitProductID: transaction.productID)
            await transaction.finish()
            if !RevenueCatConfiguration.isConfigured {
                await updateSubscriptionStatus()
            }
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
                let plan = await apply(customerInfo: customerInfo)
                await disableQAFreeModeForPaidPlan(plan)
                return
            } catch {
                print("RevenueCat restore failed: \(error)")
            }
        }

        try? await AppStore.sync()
        await updateSubscriptionStatus()
        let restoredPlan = await MainActor.run { currentPlan }
        await disableQAFreeModeForPaidPlan(restoredPlan)
    }

    // MARK: - Check Status

    func updateSubscriptionStatus() async {
        if RevenueCatConfiguration.isConfigured {
            do {
                let customerInfo = try await Purchases.shared.customerInfo()
                let plan = Self.plan(
                    forActiveProductIDs: Array(customerInfo.activeSubscriptions),
                    activeEntitlementIDs: Array(customerInfo.entitlements.active.keys)
                )
                if plan != .free {
                    await MainActor.run {
                        apply(plan: plan)
                        disableQAFreeModeForPaidPlan(plan)
                    }
                    return
                }
                await updateSubscriptionStatusFromStoreKit()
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
                        apply(plan: .lifetime)
                        disableQAFreeModeForPaidPlan(.lifetime)
                    }
                    return
                } else if transaction.productID == Self.monthlyID {
                    await MainActor.run {
                        apply(plan: .monthly)
                        disableQAFreeModeForPaidPlan(.monthly)
                    }
                    return
                } else if transaction.productID == Self.yearlyID {
                    await MainActor.run {
                        apply(plan: .yearly)
                        disableQAFreeModeForPaidPlan(.yearly)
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

    func accessAction(for peptide: Peptide) -> PeptideAccessAction {
        Self.accessAction(for: peptide, hasPremiumAccess: hasPremiumAccess)
    }

    func canAccessSecretLab() -> Bool {
        Self.canAccessSecretLab(hasPremiumAccess: hasPremiumAccess)
    }

    @MainActor
    func setQAForceFreeMode(_ enabled: Bool) {
        guard Self.isPurchaseTestingAvailable else { return }
        qaForceFreeMode = enabled
        UserDefaults.standard.set(enabled, forKey: Self.qaForceFreeModeKey)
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

    private func apply(customerInfo: CustomerInfo) async -> SubscriptionPlan {
        let plan = Self.plan(
            forActiveProductIDs: Array(customerInfo.activeSubscriptions),
            activeEntitlementIDs: Array(customerInfo.entitlements.active.keys)
        )
        await MainActor.run {
            apply(plan: plan)
        }
        return plan
    }

    @MainActor
    private func disableQAFreeModeForPaidPlan(_ plan: SubscriptionPlan) {
        guard plan != .free, Self.isPurchaseTestingAvailable else { return }
        qaForceFreeMode = false
        UserDefaults.standard.set(false, forKey: Self.qaForceFreeModeKey)
    }

    private func applyPaidPurchasePlan(_ plan: SubscriptionPlan) async {
        guard plan != .free else { return }
        await MainActor.run {
            apply(plan: plan)
            disableQAFreeModeForPaidPlan(plan)
        }
    }

    private func syncRevenueCatPurchaseIfPossible(_ result: Product.PurchaseResult, verifiedStoreKitProductID: String) async {
        guard RevenueCatConfiguration.isConfigured else { return }

        do {
            _ = try await Purchases.shared.recordPurchase(result)
            let customerInfo = try await Purchases.shared.customerInfo()
            let plan = Self.resolvedPurchasePlan(
                verifiedStoreKitProductID: verifiedStoreKitProductID,
                revenueCatProductIDs: Array(customerInfo.activeSubscriptions),
                activeEntitlementIDs: Array(customerInfo.entitlements.active.keys)
            )
            await applyPaidPurchasePlan(plan)
        } catch {
            print("RevenueCat purchase sync failed: \(error)")
        }
    }

    private static func strongestPlan(_ lhs: SubscriptionPlan, _ rhs: SubscriptionPlan) -> SubscriptionPlan {
        rank(lhs) >= rank(rhs) ? lhs : rhs
    }

    private static func rank(_ plan: SubscriptionPlan) -> Int {
        switch plan {
        case .free: 0
        case .monthly: 1
        case .yearly: 2
        case .lifetime: 3
        }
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
