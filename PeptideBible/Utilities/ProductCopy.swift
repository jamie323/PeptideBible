import Foundation

struct OnboardingGoalOption: Equatable {
    let name: String
    let icon: String
}

enum OnboardingGoalCatalog {
    static let options: [OnboardingGoalOption] = [
        .init(name: "Weight Loss", icon: "flame.fill"),
        .init(name: "Recovery", icon: "bandage.fill"),
        .init(name: "Performance", icon: "figure.run"),
        .init(name: "Better Sleep", icon: "moon.fill")
    ]

    static let featured = options
}

enum JourneyScreenCopy {
    static let emptyStateTitle = "No active peptides"
    static let emptyStateDetail = "Tap below to add your first peptide."
    static let emptyStateActionTitle = "Build My Stack"
    static let emptyStateHint = "Fast setup. Start with one."
    static let stackHeaderTitle = "Your active stack"
    static let stackHeaderEmptyTitle = "Start your stack"
    static let stackHeaderDetail = "Add, log, and manage your current peptides."
}

enum StackEntryCatalog {
    static let frequencies: [(key: String, label: String)] = [
        ("daily", "Daily"),
        ("eod", "Every Other Day"),
        ("weekly", "Weekly")
    ]

    static let routes = ["SubQ", "IM", "Oral"]
}

enum HomeScreenCopy {
    static let heroTitle = "Learn. Track. Repeat."
    static let exploreTitle = "Start here"
    static let premiumTitle = "Bible Pass"
    static let premiumSubtitle = "Full library and frontier tracking."
    static let secretLabEyebrow = "SECRET LAB"
    static let secretLabTitle = "Future peptides"
    static let secretLabBody = "Watch what's next."
    static let secretLabCTA = "Open Lab"
}

enum SecretLabScreenCopy {
    static let intro = "Frontier compounds ranked by credibility."
    static let featuredTitle = "Watch next"
    static let featuredCTA = "Open Watchlist"
    static let featuredUnlockLine = "Open the watchlist or unlock the full brief."
}
