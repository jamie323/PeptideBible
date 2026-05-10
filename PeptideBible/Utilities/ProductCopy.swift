import Foundation

struct OnboardingGoalOption: Equatable {
    let name: String
    let icon: String
}

enum OnboardingGoalCatalog {
    static let options: [OnboardingGoalOption] = [
        .init(name: "Anti-Aging", icon: "sparkles"),
        .init(name: "Weight Loss", icon: "flame.fill"),
        .init(name: "Muscle Growth", icon: "figure.strengthtraining.traditional"),
        .init(name: "Cognitive", icon: "brain.head.profile.fill"),
        .init(name: "Recovery", icon: "bandage.fill"),
        .init(name: "Sleep", icon: "moon.fill"),
        .init(name: "Skin & Hair", icon: "face.smiling.fill"),
        .init(name: "Longevity", icon: "hourglass"),
        .init(name: "Mood", icon: "sun.max.fill"),
        .init(name: "Sexual Health", icon: "heart.fill")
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
    static let doseUnits = ["mg", "mcg", "IU", "units"]
}

struct StackDoseInput: Equatable {
    var amount: String
    var unit: String

    var formattedDose: String {
        "\(normalizedAmount) \(unit)"
    }

    var validationError: String? {
        let trimmed = normalizedAmount
        guard !trimmed.isEmpty else { return nil }
        guard let value = Double(trimmed) else { return "Enter a number." }
        guard value > 0 else { return "Dose must be above zero." }
        guard value < 10_000 else { return "Dose looks too high. Check the unit." }
        return nil
    }

    var isReadyToSave: Bool {
        !normalizedAmount.isEmpty && validationError == nil
    }

    private var normalizedAmount: String {
        amount.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

enum HomeScreenCopy {
    static let heroTitle = "Welcome to the Bible"
    static let exploreTitle = "Start here"
    static let premiumTitle = "Bible Pass"
    static let premiumSubtitle = "Full library and frontier tracking."
    static let secretLabEyebrow = "SECRET LAB"
    static let secretLabTitle = "Frontier Radar"
    static let secretLabBody = "Before it goes mainstream."
    static let secretLabCTA = "Open Lab"
}

enum SecretLabScreenCopy {
    static let intro = "Before it goes mainstream."
    static let featuredTitle = "Frontier Radar"
    static let featuredCTA = "Open Radar"
    static let featuredUnlockLine = "Unlock source trail and weekly briefs."
}
