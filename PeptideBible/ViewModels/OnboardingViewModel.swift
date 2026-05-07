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

    let totalPages = 11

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
        case 4...6: return "How It Works"
        case 7...8: return "Premium Preview"
        case 9: return "Stay in the Loop"
        case 10: return "You're Ready"
        default: return "Onboarding"
        }
    }

    var progressDetail: String {
        switch currentPage {
        case 0: return "Start with the essentials"
        case 1...3: return "Shape the app around your goals"
        case 4...6: return "Research depth and practical tools"
        case 7...8: return "See what Bible Pass adds"
        case 9: return "Choose how you want reminders"
        case 10: return "Start inside the app with a focused first step"
        default: return ""
        }
    }

    var continueLabel: String {
        switch currentPage {
        case 0: return "Start"
        case 4...6: return "Keep Going"
        case 7: return "Show Me More"
        case 8: return "Almost There"
        default: return "Continue"
        }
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
