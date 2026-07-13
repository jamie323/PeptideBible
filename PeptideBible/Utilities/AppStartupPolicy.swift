import Foundation

enum AppStartupPolicy {
    static func shouldLoadProductsOnLaunch(for route: AppLaunchRoute?) -> Bool {
        false
    }

    static func shouldRefreshEntitlementsOnLaunch(for route: AppLaunchRoute?) -> Bool {
        route == nil
    }

    static func shouldConfigureRevenueCatOnLaunch(for route: AppLaunchRoute?) -> Bool {
        route == nil
    }
}
