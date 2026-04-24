import Foundation
import RevenueCat
import StoreKit

enum RevenueCatConfiguration {
    static let publicAPIKeyInfoPlistKey = "RevenueCatAPIKey"
    private static let migrationSyncFlagKey = "RevenueCatDidSyncLegacyPurchases"

    static func normalizedPublicAPIKey(_ rawValue: String?) -> String? {
        guard let trimmed = rawValue?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty else {
            return nil
        }

        return trimmed
    }

    static func publicAPIKey(bundle: Bundle = .main) -> String? {
        guard let key = normalizedPublicAPIKey(
            bundle.object(forInfoDictionaryKey: publicAPIKeyInfoPlistKey) as? String
        ) else {
            return nil
        }

        guard !isTestStorePublicAPIKey(key) else {
            print("RevenueCat Test Store API key detected. Add the Apple app-specific public SDK key before shipping.")
            return nil
        }

        return key
    }

    static var isConfigured: Bool {
        Purchases.isConfigured
    }

    static func isTestStorePublicAPIKey(_ key: String) -> Bool {
        key.hasPrefix("test_")
    }

    static func configureIfNeeded(bundle: Bundle = .main) {
        guard !isConfigured else { return }
        guard let apiKey = publicAPIKey(bundle: bundle) else {
            print("RevenueCat API key missing from Info.plist")
            return
        }

        #if DEBUG
        Purchases.logLevel = .debug
        #else
        Purchases.logLevel = .info
        #endif

        let configuration = Configuration.Builder(withAPIKey: apiKey)
            .with(purchasesAreCompletedBy: PurchasesAreCompletedBy.myApp, storeKitVersion: .storeKit2)
            .build()

        Purchases.configure(with: configuration)
    }

    static func performInitialMigrationSyncIfNeeded(
        defaults: UserDefaults = .standard
    ) async {
        guard isConfigured, !defaults.bool(forKey: migrationSyncFlagKey) else { return }

        do {
            _ = try await Purchases.shared.syncPurchases()
            defaults.set(true, forKey: migrationSyncFlagKey)
        } catch {
            print("RevenueCat migration sync failed: \(error)")
        }
    }
}
