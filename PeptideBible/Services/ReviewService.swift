import StoreKit
import SwiftUI

// MARK: - Review Service
// Prompts are reserved for real product value moments rather than
// onboarding or purchase flows.

@MainActor
final class ReviewService {
    static let shared = ReviewService()

    private let defaults = UserDefaults.standard

    private var peptidesViewed: Int {
        get { defaults.integer(forKey: "rv_peptidesViewed") }
        set { defaults.set(newValue, forKey: "rv_peptidesViewed") }
    }
    private var dosesLogged: Int {
        get { defaults.integer(forKey: "rv_dosesLogged") }
        set { defaults.set(newValue, forKey: "rv_dosesLogged") }
    }
    private var longestStreak: Int {
        get { defaults.integer(forKey: "rv_longestStreak") }
        set { defaults.set(newValue, forKey: "rv_longestStreak") }
    }
    private var lastReviewPromptTimestamp: Double {
        get { defaults.double(forKey: "rv_lastPromptTimestamp") }
        set { defaults.set(newValue, forKey: "rv_lastPromptTimestamp") }
    }
    private var reviewPromptsShown: Int {
        get { defaults.integer(forKey: "rv_promptsShown") }
        set { defaults.set(newValue, forKey: "rv_promptsShown") }
    }

    private init() {}

    // MARK: - Track Events

    func trackPeptideViewed() {
        peptidesViewed += 1
        checkAndPrompt(trigger: .peptideDeepDive)
    }

    func trackDoseLogged() {
        dosesLogged += 1
        checkAndPrompt(trigger: .doseLogged)
    }

    func trackStreakUpdate(_ days: Int) {
        longestStreak = max(longestStreak, days)
        checkAndPrompt(trigger: .streakMilestone)
    }

    func requestReviewNow() {
        requestReview()
    }

    // MARK: - Trigger Logic

    private enum Trigger {
        case peptideDeepDive
        case doseLogged
        case streakMilestone
    }

    private func checkAndPrompt(trigger: Trigger) {
        // Don't prompt more than once per 90 days
        let elapsed = Date.now.timeIntervalSince1970 - lastReviewPromptTimestamp
        guard elapsed > 90 * 86400 else { return }

        // Max 3 prompts per year (Apple's limit anyway)
        guard reviewPromptsShown < 3 else { return }

        let shouldPrompt = ReviewPromptPolicy(
            peptidesViewed: peptidesViewed,
            dosesLogged: dosesLogged,
            longestStreak: longestStreak
        )
        .shouldPrompt(for: reviewPromptTrigger(for: trigger))

        if shouldPrompt {
            requestReview()
        }
    }

    private func requestReview() {
        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first else { return }

        lastReviewPromptTimestamp = Date.now.timeIntervalSince1970
        reviewPromptsShown += 1
        AppStore.requestReview(in: scene)
    }

    private func reviewPromptTrigger(for trigger: Trigger) -> ReviewPromptTrigger {
        switch trigger {
        case .peptideDeepDive:
            .peptideDeepDive
        case .doseLogged:
            .doseLogged
        case .streakMilestone:
            .streakMilestone
        }
    }
}

enum ReviewPromptTrigger {
    case peptideDeepDive
    case doseLogged
    case streakMilestone
}

struct ReviewPromptPolicy {
    let peptidesViewed: Int
    let dosesLogged: Int
    let longestStreak: Int

    func shouldPrompt(for trigger: ReviewPromptTrigger) -> Bool {
        switch trigger {
        case .peptideDeepDive:
            peptidesViewed >= 5
        case .doseLogged:
            dosesLogged >= 10
        case .streakMilestone:
            longestStreak >= 14
        }
    }
}
