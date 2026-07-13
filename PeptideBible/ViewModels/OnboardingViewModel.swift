import SwiftUI
import SwiftData

@Observable
final class OnboardingViewModel {
    var currentPage = 0
    var knowledgeLevel = ""
    var currentPeptides: Set<String> = []
    var selectedGoals: Set<String> = []
    var interestedInSecret = false
    var onboardingRating: Int = 0

    let totalPages = 6

    var canAdvance: Bool {
        switch currentPage {
        case 1: return !knowledgeLevel.isEmpty
        case 2: return !selectedGoals.isEmpty
        default: return true
        }
    }

    var progressTitle: String {
        switch currentPage {
        case 0: return "Welcome"
        case 1...3: return "Personalize"
        case 4: return "Stay in the Loop"
        case 5: return "You're Ready"
        default: return "Onboarding"
        }
    }

    var progressDetail: String {
        switch currentPage {
        case 0: return "Start with the essentials"
        case 1...3: return "Shape the app around your goals"
        case 4: return "Choose how you want reminders"
        case 5: return "Start inside the app with a focused first step"
        default: return ""
        }
    }

    var continueLabel: String {
        switch currentPage {
        case 0: return "Start"
        default: return "Continue"
        }
    }

    var goalReportInput: GoalReportInput {
        let experience: GoalReportInput.Experience = switch knowledgeLevel.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "expert", "advanced": .advanced
        case "intermediate": .intermediate
        default: .beginner
        }

        return GoalReportInput(
            goals: selectedGoals.isEmpty ? GoalReportInput.starter.goals : Array(selectedGoals).sorted(),
            experience: experience,
            evidencePreference: interestedInSecret ? .frontierAllowed : .approvedOrHuman,
            routeComfort: .any,
            riskComfort: experience == .beginner ? .low : .medium,
            timeline: .twelveWeeks,
            currentPeptides: Array(currentPeptides).sorted(),
            avoidedEffects: [],
            doctorInvolvement: .researching
        )
    }

    func advance() {
        guard canAdvance, currentPage < totalPages - 1 else { return }
        currentPage += 1
    }

    func goBack() {
        guard currentPage > 0 else { return }
        currentPage -= 1
    }

    func saveProfile(modelContext: ModelContext) {
        let profile = UserProfile()
        profile.knowledgeLevel = knowledgeLevel
        profile.selectedGoals = Array(selectedGoals)
        profile.currentPeptides = Array(currentPeptides)
        profile.interestedInSecret = interestedInSecret
        profile.onboardingComplete = true
        profile.onboardingCompletedAt = .now
        modelContext.insert(profile)
        try? modelContext.save()
    }
}
