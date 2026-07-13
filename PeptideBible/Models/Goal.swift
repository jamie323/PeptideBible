import Foundation

// MARK: - Goal (from Supabase)

struct Goal: Codable, Identifiable, Hashable {
    let id: UUID
    let name: String
    let icon: String
    let description: String
}

// MARK: - Peptide-Goal Mapping (from Supabase)

struct PeptideGoal: Codable, Identifiable {
    var id: String { "\(peptideID)-\(goalID)" }
    let peptideID: UUID
    let goalID: UUID
    let matchScore: Int // 1-100
    let recommendationText: String

    enum CodingKeys: String, CodingKey {
        case peptideID = "peptide_id"
        case goalID = "goal_id"
        case matchScore = "match_score"
        case recommendationText = "recommendation_text"
    }
}

// MARK: - Goal Report

struct GoalReportInput: Equatable {
    enum Experience: String, CaseIterable {
        case beginner
        case intermediate
        case advanced
    }

    enum EvidencePreference: String, CaseIterable {
        case approvedOrHuman
        case humanOrPromising
        case frontierAllowed
    }

    enum RouteComfort: String, CaseIterable {
        case any
        case noInjections
        case oralOnly
        case topicalOrNasal
    }

    enum RiskComfort: String, CaseIterable {
        case low
        case medium
        case high
    }

    enum Timeline: String, CaseIterable {
        case quickScan
        case twelveWeeks
        case longTerm
    }

    enum DoctorInvolvement: String, CaseIterable {
        case prescribed
        case clinicianSupervised
        case researching
    }

    var goals: [String]
    var experience: Experience
    var evidencePreference: EvidencePreference
    var routeComfort: RouteComfort
    var riskComfort: RiskComfort
    var timeline: Timeline
    var currentPeptides: [String]
    var avoidedEffects: [String]
    var doctorInvolvement: DoctorInvolvement

    static let starter = GoalReportInput(
        goals: ["Weight Loss"],
        experience: .beginner,
        evidencePreference: .approvedOrHuman,
        routeComfort: .any,
        riskComfort: .low,
        timeline: .twelveWeeks,
        currentPeptides: [],
        avoidedEffects: [],
        doctorInvolvement: .researching
    )
}

struct GoalReport: Equatable {
    struct Match: Identifiable, Equatable {
        var id: UUID { peptide.id }
        let peptide: Peptide
        let score: Int
        let reason: String
    }

    struct Section: Equatable {
        let title: String
        let bullets: [String]
    }

    let input: GoalReportInput
    let primaryMatches: [Match]
    let frontierMatches: [Match]
    let sections: [Section]
}

enum GoalReportEngine {
    static func generate(input: GoalReportInput, catalog: [Peptide] = PeptideCatalog.build()) -> GoalReport {
        let primary = catalog
            .filter { peptide in
                peptide.verificationStatus != .blocked &&
                    peptide.verificationStatus != .draft &&
                    !peptide.isSecret &&
                    routeMatches(peptide, input: input)
            }
            .map { scoredMatch(for: $0, input: input, frontier: false) }
            .filter { $0.score > 0 }
            .sorted(by: matchSort)

        let frontier = catalog
            .filter { peptide in
                peptide.verificationStatus != .blocked &&
                    routeMatches(peptide, input: input) &&
                    (peptide.isSecret ||
                     peptide.category == .experimental ||
                     peptide.verificationStatus == .draft ||
                     peptide.developmentStage == .phase3 ||
                     peptide.developmentStage == .phase2 ||
                     peptide.developmentStage == .phase1)
            }
            .map { scoredMatch(for: $0, input: input, frontier: true) }
            .filter { $0.score > 0 }
            .sorted(by: matchSort)

        return GoalReport(
            input: input,
            primaryMatches: Array(primary.prefix(8)),
            frontierMatches: input.evidencePreference == .frontierAllowed ? Array(frontier.prefix(6)) : Array(frontier.prefix(3)),
            sections: sections(for: input)
        )
    }

    private static func scoredMatch(for peptide: Peptide, input: GoalReportInput, frontier: Bool) -> GoalReport.Match {
        let goalSet = Set(input.goals)
        let categories = GoalSearchViewModel.matchingCategories(for: goalSet)
        var score = 0

        if categories.contains(peptide.category) { score += 75 }
        score += min(35, peptide.evidenceScore / 3)
        score += min(18, peptide.displaySourceCount * 3)
        score += stageScore(peptide.developmentStage)

        if peptide.verificationStatus == .verified { score += 18 }
        if peptide.verificationStatus == .partiallyVerified { score += 8 }
        if peptide.evidenceBand == .approvedHumanUse { score += 22 }
        if peptide.trendDirection == .up { score += 6 }
        if input.currentPeptides.contains(where: { peptide.name.localizedCaseInsensitiveContains($0) || $0.localizedCaseInsensitiveContains(peptide.name) }) {
            score -= 28
        }

        switch input.evidencePreference {
        case .approvedOrHuman:
            if peptide.evidenceBand != .approvedHumanUse { score -= 22 }
            if frontier { score -= 35 }
        case .humanOrPromising:
            if peptide.evidenceBand == .preclinical || peptide.evidenceBand == .unclear { score -= 16 }
        case .frontierAllowed:
            if frontier { score += 22 }
        }

        switch input.riskComfort {
        case .low:
            if peptide.verificationStatus != .verified { score -= 18 }
            if peptide.developmentStage != .approved { score -= 12 }
        case .medium:
            if peptide.verificationStatus == .draft { score -= 12 }
        case .high:
            if frontier { score += 14 }
        }

        let reason = reason(for: peptide, input: input, frontier: frontier)
        return GoalReport.Match(peptide: peptide, score: score, reason: reason)
    }

    private static func routeMatches(_ peptide: Peptide, input: GoalReportInput) -> Bool {
        guard !peptide.administrationRoutes.isEmpty else { return true }
        switch input.routeComfort {
        case .any:
            return true
        case .noInjections:
            return !peptide.administrationRoutes.contains(.subcutaneous) &&
                !peptide.administrationRoutes.contains(.intramuscular) &&
                !peptide.administrationRoutes.contains(.intravenous)
        case .oralOnly:
            return peptide.administrationRoutes.contains(.oral)
        case .topicalOrNasal:
            return peptide.administrationRoutes.contains(.topical) || peptide.administrationRoutes.contains(.nasal)
        }
    }

    private static func stageScore(_ stage: DevelopmentStage) -> Int {
        switch stage {
        case .approved: 28
        case .phase3: 18
        case .phase2: 12
        case .phase1: 7
        case .preclinical: 3
        case .experimental, .unclear: 0
        }
    }

    private static func matchSort(_ lhs: GoalReport.Match, _ rhs: GoalReport.Match) -> Bool {
        if lhs.score != rhs.score { return lhs.score > rhs.score }
        if lhs.peptide.evidenceScore != rhs.peptide.evidenceScore { return lhs.peptide.evidenceScore > rhs.peptide.evidenceScore }
        return lhs.peptide.popularityRank < rhs.peptide.popularityRank
    }

    private static func reason(for peptide: Peptide, input: GoalReportInput, frontier: Bool) -> String {
        if frontier {
            return "Frontier watch: matches \(input.goals.first ?? "your goal"), but treat it as research context rather than a protocol."
        }
        if peptide.evidenceBand == .approvedHumanUse {
            return "\(input.goals.first ?? "Goal") fit: approved or human-use evidence, source-backed context, and a stronger safety/evidence profile than hype-led picks."
        }
        return "\(input.goals.first ?? "Goal") fit: matches the goal category with \(peptide.evidenceScore)/100 evidence and \(peptide.displaySourceCount) linked sources."
    }

    private static func sections(for input: GoalReportInput) -> [GoalReport.Section] {
        [
            GoalReport.Section(
                title: "What to track",
                bullets: [
                    "Weight, appetite, hunger/cravings, and waist or progress notes for metabolic goals.",
                    "Mood, anxiety, sleep, energy, workout quality, and recovery notes when relevant.",
                    "Side effects, injection-site reactions, dose timing, skipped entries, and anything unusual."
                ]
            ),
            GoalReport.Section(
                title: "Timeline",
                bullets: [
                    "Week 1-2: track tolerance, sleep, appetite, and side-effect notes.",
                    "Week 4-8: review adherence and trend data rather than single-day changes.",
                    "Week 12+: compare diary patterns with goals and clinician guidance."
                ]
            ),
            GoalReport.Section(
                title: "Medical note",
                bullets: [
                    "Educational reference only. This is not a protocol, prescription, diagnosis, or medical advice.",
                    "Use the linked sources and licensed clinician guidance before making real-world decisions."
                ]
            )
        ]
    }
}
