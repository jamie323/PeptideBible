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
