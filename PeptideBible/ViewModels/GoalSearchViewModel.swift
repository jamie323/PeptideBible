import SwiftUI

@MainActor
@Observable
final class GoalSearchViewModel {
    nonisolated(unsafe) private static let goalCategoriesConfig: [(name: String, icon: String, emoji: String)] = [
        ("Anti-Aging", "sparkles", "✨"),
        ("Weight Loss", "flame.fill", "🔥"),
        ("Muscle Growth", "figure.strengthtraining.traditional", "💪"),
        ("Cognitive", "brain.head.profile.fill", "🧠"),
        ("Recovery", "bandage.fill", "🩹"),
        ("Sleep", "moon.fill", "🌙"),
        ("Skin & Hair", "face.smiling.fill", "💕"),
        ("Longevity", "hourglass", "⏳"),
        ("Mood", "sun.max.fill", "☀️"),
        ("Sexual Health", "heart.fill", "❤️‍🔥"),
    ]

    nonisolated(unsafe) private static let goalMappings: [String: Set<PeptideCategory>] = [
        "Anti-Aging": [.antiAging],
        "Weight Loss": [.weightLoss],
        "Muscle Growth": [.muscleGrowth],
        "Cognitive": [.cognitive],
        "Recovery": [.recovery],
        "Sleep": [.sleep],
        "Skin & Hair": [.skinHair],
        "Longevity": [.longevity],
        "Mood": [.moodAnxiety],
        "Sexual Health": [.sexualHealth],
    ]

    var selectedGoals: Set<String> = []
    var results: [Peptide] = []
    var isSearching = false
    var hasSearched = false

    private let service = SupabaseService.shared

    let goalCategories = GoalSearchViewModel.goalCategoriesConfig

    func toggleGoal(_ goal: String) {
        if selectedGoals.contains(goal) {
            selectedGoals.remove(goal)
        } else {
            selectedGoals.insert(goal)
        }
    }

    func search() async {
        guard !selectedGoals.isEmpty else { return }
        isSearching = true

        // Ensure peptides are loaded
        if service.peptides.isEmpty {
            await service.fetchPeptides()
        }

        let matchingCategories = Self.matchingCategories(for: selectedGoals)

        // Filter peptides matching the selected goal buckets.
        results = service.peptides.filter { peptide in
            matchingCategories.contains(peptide.category)
        }.sorted { $0.evidenceScore > $1.evidenceScore }

        isSearching = false
        hasSearched = true
    }

    func reset() {
        selectedGoals.removeAll()
        results.removeAll()
        hasSearched = false
    }

    nonisolated static func matchingCategories(for goals: Set<String>) -> Set<PeptideCategory> {
        goals.reduce(into: Set<PeptideCategory>()) { categories, goal in
            categories.formUnion(goalMappings[goal] ?? [])
        }
    }
}
