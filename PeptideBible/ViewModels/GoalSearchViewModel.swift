import SwiftUI

@MainActor
@Observable
final class GoalSearchViewModel {
    enum EvidencePreference: String, CaseIterable {
        case any
        case human
        case approved

        var label: String {
            switch self {
            case .any: "Any Lead"
            case .human: "Human Data"
            case .approved: "Approved"
            }
        }

        var shortLabel: String {
            switch self {
            case .any: "All"
            case .human: "Human+"
            case .approved: "FDA"
            }
        }

        func matches(_ peptide: Peptide) -> Bool {
            switch self {
            case .any:
                true
            case .human:
                peptide.evidenceBand == .approvedHumanUse ||
                    peptide.evidenceBand == .lateStageClinical ||
                    peptide.evidenceBand == .midStageClinical ||
                    peptide.evidenceBand == .earlyStageClinical
            case .approved:
                peptide.evidenceBand == .approvedHumanUse
            }
        }
    }

    nonisolated private static let goalCategoriesConfig: [(name: String, icon: String, emoji: String)] = [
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

    nonisolated private static let goalMappings: [String: Set<PeptideCategory>] = [
        "Anti-Aging": [.antiAging, .skinHair, .longevity],
        "Weight Loss": [.weightLoss, .experimental, .longevity],
        "Muscle Growth": [.muscleGrowth, .recovery],
        "Cognitive": [.cognitive, .moodAnxiety, .experimental],
        "Recovery": [.recovery, .immune, .muscleGrowth],
        "Sleep": [.sleep, .moodAnxiety],
        "Skin & Hair": [.skinHair, .antiAging],
        "Longevity": [.longevity, .antiAging, .experimental],
        "Mood": [.moodAnxiety, .cognitive, .sleep],
        "Sexual Health": [.sexualHealth, .moodAnxiety],
    ]

    var selectedGoals: Set<String> = []
    var evidencePreference: EvidencePreference = .any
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

        results = Self.matches(
            for: selectedGoals,
            in: service.peptides,
            evidencePreference: evidencePreference
        )

        isSearching = false
        hasSearched = true
    }

    func reset() {
        selectedGoals.removeAll()
        evidencePreference = .any
        results.removeAll()
        hasSearched = false
    }

    nonisolated static func matchingCategories(for goals: Set<String>) -> Set<PeptideCategory> {
        goals.reduce(into: Set<PeptideCategory>()) { categories, goal in
            categories.formUnion(goalMappings[goal] ?? [])
        }
    }

    nonisolated static func matches(
        for goals: Set<String>,
        in peptides: [Peptide],
        evidencePreference: EvidencePreference = .any
    ) -> [Peptide] {
        let matchingCategories = matchingCategories(for: goals)
        guard !matchingCategories.isEmpty else { return [] }

        return peptides
            .filter { matchingCategories.contains($0.category) }
            .filter { evidencePreference.matches($0) }
            .sorted { lhs, rhs in
                if lhs.verificationStatus == .blocked && rhs.verificationStatus != .blocked { return false }
                if lhs.verificationStatus != .blocked && rhs.verificationStatus == .blocked { return true }
                if lhs.verificationStatus == .draft && rhs.verificationStatus != .draft { return false }
                if lhs.verificationStatus != .draft && rhs.verificationStatus == .draft { return true }
                if lhs.evidenceScore != rhs.evidenceScore { return lhs.evidenceScore > rhs.evidenceScore }
                return lhs.popularityRank < rhs.popularityRank
            }
    }
}
