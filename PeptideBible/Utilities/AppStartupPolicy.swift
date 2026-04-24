import Foundation

enum AppStartupPolicy {
    static func shouldLoadProductsOnLaunch(for route: AppLaunchRoute?) -> Bool {
        false
    }
}
