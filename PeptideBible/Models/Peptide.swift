import Foundation

// MARK: - Peptide (from Supabase)

struct Peptide: Codable, Identifiable, Hashable {
    let id: UUID
    let name: String
    let slug: String
    let category: PeptideCategory
    let overview: String
    let elevatorPitch: String
    let dosage: DosageInfo
    let evidenceScore: Int // 1-100
    let popularityRank: Int
    let trendDirection: TrendDirection
    let history: String
    let sideEffects: String
    let isSecret: Bool
    let isFree: Bool
    let imageURL: String?
    let benefits: [String]
    let administrationRoutes: [AdministrationRoute]
    let createdAt: Date
    let updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id, name, slug, category, overview
        case elevatorPitch = "elevator_pitch"
        case dosage
        case evidenceScore = "evidence_score"
        case popularityRank = "popularity_rank"
        case trendDirection = "trend_direction"
        case history
        case sideEffects = "side_effects"
        case isSecret = "is_secret"
        case isFree = "is_free"
        case imageURL = "image_url"
        case benefits
        case administrationRoutes = "administration_routes"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

// MARK: - Supporting Types

enum PeptideCategory: String, Codable, CaseIterable {
    case recovery = "Recovery"
    case antiAging = "Anti-Aging"
    case weightLoss = "Weight Loss"
    case muscleGrowth = "Muscle Growth"
    case cognitive = "Cognitive"
    case sleep = "Sleep"
    case sexualHealth = "Sexual Health"
    case skinHair = "Skin & Hair"
    case longevity = "Longevity"
    case moodAnxiety = "Mood & Anxiety"
    case immune = "Immune"
    case experimental = "Experimental"

    var icon: String {
        switch self {
        case .recovery: "bandage.fill"
        case .antiAging: "sparkles"
        case .weightLoss: "flame.fill"
        case .muscleGrowth: "figure.strengthtraining.traditional"
        case .cognitive: "brain.head.profile.fill"
        case .sleep: "moon.fill"
        case .sexualHealth: "heart.fill"
        case .skinHair: "face.smiling.fill"
        case .longevity: "hourglass"
        case .moodAnxiety: "sun.max.fill"
        case .immune: "shield.fill"
        case .experimental: "flask.fill"
        }
    }
}

enum TrendDirection: String, Codable {
    case up, down, stable
}

enum AdministrationRoute: String, Codable, CaseIterable {
    case subcutaneous = "SubQ"
    case intramuscular = "IM"
    case oral = "Oral"
    case nasal = "Nasal"
    case topical = "Topical"
    case intravenous = "IV"
}

struct DosageInfo: Codable, Hashable {
    let typicalDose: String
    let frequency: String
    let cycleLength: String
    let notes: String?

    enum CodingKeys: String, CodingKey {
        case typicalDose = "typical_dose"
        case frequency
        case cycleLength = "cycle_length"
        case notes
    }
}

// MARK: - Peptide Stack (from Supabase)

struct PeptideStack: Codable, Identifiable {
    let id: UUID
    let name: String
    let peptideIDs: [UUID]
    let purpose: String
    let evidenceNotes: String?

    enum CodingKeys: String, CodingKey {
        case id, name
        case peptideIDs = "peptide_ids"
        case purpose
        case evidenceNotes = "evidence_notes"
    }
}

// MARK: - Evidence (from Supabase)

struct Evidence: Codable, Identifiable {
    let id: UUID
    let peptideID: UUID
    let type: EvidenceType
    let title: String
    let summary: String
    let sourceURL: String?
    let strength: EvidenceStrength

    enum CodingKeys: String, CodingKey {
        case id
        case peptideID = "peptide_id"
        case type, title, summary
        case sourceURL = "source_url"
        case strength
    }
}

enum EvidenceType: String, Codable {
    case clinicalTrial = "clinical_trial"
    case peerReviewed = "peer_reviewed"
    case animalStudy = "animal_study"
    case anecdotal = "anecdotal"
    case metaAnalysis = "meta_analysis"
}

enum EvidenceStrength: String, Codable, Comparable {
    case weak, moderate, strong, veryStrong

    private var rank: Int {
        switch self {
        case .weak: 0
        case .moderate: 1
        case .strong: 2
        case .veryStrong: 3
        }
    }

    static func < (lhs: EvidenceStrength, rhs: EvidenceStrength) -> Bool {
        lhs.rank < rhs.rank
    }

    enum CodingKeys: String, CodingKey {
        case weak, moderate, strong
        case veryStrong = "very_strong"
    }
}
