import Foundation

enum AppLaunchRoute: String, Equatable {
    case home
    case encyclopedia
    case learn
    case goals
    case journey
    case secretLab
    case goalSearch
    case myStack
    case news
    case detail
    case paywall
    case onboardingWelcome
    case onboardingKnowledge
    case onboardingUsage
    case onboardingGoals
    case onboardingEvidence
    case onboardingDeepDive
    case onboardingJourney
    case onboardingSecret
    case onboardingRetatrutide
    case onboardingNotifications
    case onboardingGetStarted

    static func current(arguments: [String] = ProcessInfo.processInfo.arguments) -> AppLaunchRoute? {
        from(arguments: arguments)
    }

    static func from(arguments: [String]) -> AppLaunchRoute? {
        guard let routeFlagIndex = arguments.firstIndex(of: "--screenshot-route"),
              arguments.indices.contains(routeFlagIndex + 1) else {
            return nil
        }

        return AppLaunchRoute(rawValue: arguments[routeFlagIndex + 1])
    }

    var tab: AppTab? {
        switch self {
        case .home, .encyclopedia, .goalSearch:
            .peptideDex
        case .learn:
            .learn
        case .goals:
            .peptideDex
        case .journey:
            .stack
        case .secretLab:
            .secretLab
        case .myStack:
            nil
        case .detail, .paywall, .news,
             .onboardingWelcome, .onboardingKnowledge, .onboardingUsage, .onboardingGoals,
             .onboardingEvidence, .onboardingDeepDive, .onboardingJourney, .onboardingSecret,
             .onboardingRetatrutide, .onboardingNotifications, .onboardingGetStarted:
            nil
        }
    }
}
