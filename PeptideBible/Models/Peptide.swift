import Foundation
import Observation

// MARK: - Peptide (from Supabase)

struct Peptide: Codable, Identifiable, Hashable {
    let id: UUID
    let name: String
    let slug: String
    let category: PeptideCategory
    let overview: String
    let elevatorPitch: String
    let dosage: DosageInfo?
    let evidenceScore: Int // 1-100
    let popularityRank: Int
    let trendDirection: TrendDirection
    let history: String?
    let sideEffects: String?
    let isSecret: Bool
    let isFree: Bool
    let imageURL: String?
    let benefits: [String]
    let administrationRoutes: [AdministrationRoute]
    let evidenceBand: EvidenceBand
    let developmentStage: DevelopmentStage
    let verificationStatus: VerificationStatus
    let sourcePacket: [PeptideSource]
    let dosageSources: [PeptideSource]
    let safetySources: [PeptideSource]
    let historySources: [PeptideSource]
    let lastVerifiedAt: Date?
    let popularitySignal: String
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
        case evidenceBand = "evidence_band"
        case developmentStage = "development_stage"
        case verificationStatus = "verification_status"
        case sourcePacket = "source_packet"
        case dosageSources = "dosage_sources"
        case safetySources = "safety_sources"
        case historySources = "history_sources"
        case lastVerifiedAt = "last_verified_at"
        case popularitySignal = "popularity_signal"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }

    init(
        id: UUID,
        name: String,
        slug: String,
        category: PeptideCategory,
        overview: String,
        elevatorPitch: String,
        dosage: DosageInfo? = nil,
        evidenceScore: Int,
        popularityRank: Int,
        trendDirection: TrendDirection,
        history: String? = nil,
        sideEffects: String? = nil,
        isSecret: Bool,
        isFree: Bool,
        imageURL: String? = nil,
        benefits: [String],
        administrationRoutes: [AdministrationRoute],
        evidenceBand: EvidenceBand = .unclear,
        developmentStage: DevelopmentStage = .unclear,
        verificationStatus: VerificationStatus = .draft,
        sourcePacket: [PeptideSource] = [],
        dosageSources: [PeptideSource] = [],
        safetySources: [PeptideSource] = [],
        historySources: [PeptideSource] = [],
        lastVerifiedAt: Date? = nil,
        popularitySignal: String = "Editorial ranking",
        createdAt: Date,
        updatedAt: Date
    ) {
        self.id = id
        self.name = name
        self.slug = slug
        self.category = category
        self.overview = overview
        self.elevatorPitch = elevatorPitch
        self.dosage = dosage
        self.evidenceScore = evidenceScore
        self.popularityRank = popularityRank
        self.trendDirection = trendDirection
        self.history = history
        self.sideEffects = sideEffects
        self.isSecret = isSecret
        self.isFree = isFree
        self.imageURL = imageURL
        self.benefits = benefits
        self.administrationRoutes = administrationRoutes
        self.evidenceBand = evidenceBand
        self.developmentStage = developmentStage
        self.verificationStatus = verificationStatus
        self.sourcePacket = sourcePacket
        self.dosageSources = dosageSources
        self.safetySources = safetySources
        self.historySources = historySources
        self.lastVerifiedAt = lastVerifiedAt
        self.popularitySignal = popularitySignal
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var hasSourceBackedDosage: Bool {
        dosage != nil && !dosageSources.isEmpty
    }

    var hasSourceBackedSafety: Bool {
        sideEffects != nil && !safetySources.isEmpty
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

enum PeptideDisplayClass: String, CaseIterable, Hashable {
    case metabolic = "Metabolic"
    case repair = "Repair"
    case skin = "Skin"
    case sleep = "Sleep"
    case cognitive = "Cognitive"
    case hormonal = "Hormonal"
    case immune = "Immune"
    case mitochondrial = "Mitochondrial"
    case frontier = "Frontier"
    case caution = "Caution"

    var icon: String {
        switch self {
        case .metabolic: "flame.fill"
        case .repair: "bandage.fill"
        case .skin: "sparkles"
        case .sleep: "moon.fill"
        case .cognitive: "brain.head.profile.fill"
        case .hormonal: "waveform.path.ecg"
        case .immune: "shield.fill"
        case .mitochondrial: "bolt.heart.fill"
        case .frontier: "scope"
        case .caution: "exclamationmark.triangle.fill"
        }
    }
}

enum TrendDirection: String, Codable {
    case up, down, stable
}

enum EvidenceBand: String, Codable {
    case approvedHumanUse = "approved_human_use"
    case lateStageClinical = "late_stage_clinical"
    case midStageClinical = "mid_stage_clinical"
    case earlyStageClinical = "early_stage_clinical"
    case preclinical = "preclinical"
    case unclear = "unclear"
}

enum DevelopmentStage: String, Codable {
    case approved = "approved"
    case phase3 = "phase_3"
    case phase2 = "phase_2"
    case phase1 = "phase_1"
    case preclinical = "preclinical"
    case experimental = "experimental"
    case unclear = "unclear"
}

enum VerificationStatus: String, Codable {
    case verified = "verified"
    case partiallyVerified = "partially_verified"
    case draft = "draft"
    case blocked = "blocked"
}

struct PeptideSource: Codable, Hashable {
    let sourceType: SourceType
    let title: String
    let publisher: String
    let url: String
    let publishedDate: Date?
    let retrievedDate: Date
    let notes: String?
}

enum SourceType: String, Codable {
    case clinicalTrials = "clinical_trials"
    case fda = "fda"
    case dailyMed = "dailymed"
    case pubmed = "pubmed"
    case sponsor = "sponsor"
}

enum AdministrationRoute: String, Codable, CaseIterable {
    case subcutaneous = "SubQ"
    case intramuscular = "IM"
    case oral = "Oral"
    case nasal = "Nasal"
    case topical = "Topical"
    case intravenous = "IV"

    var displayName: String {
        switch self {
        case .subcutaneous: "SC injection"
        case .intramuscular: "IM injection"
        case .oral: "Oral"
        case .nasal: "Nasal"
        case .topical: "Topical"
        case .intravenous: "IV"
        }
    }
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

// MARK: - Discovery Intelligence

enum PeptideEvidenceFacet: String, CaseIterable, Hashable {
    case all
    case approved
    case human
    case early
    case watchlist
    case sourceBacked
    case caution

    var label: String {
        switch self {
        case .all: "All"
        case .approved: "Approved use"
        case .human: "Human evidence"
        case .early: "Early research"
        case .watchlist: "Watchlist"
        case .sourceBacked: "Sources linked"
        case .caution: "Safety caution"
        }
    }

    func matches(_ peptide: Peptide) -> Bool {
        switch self {
        case .all:
            true
        case .approved:
            peptide.evidenceBand == .approvedHumanUse
        case .human:
            peptide.evidenceBand == .lateStageClinical ||
                peptide.evidenceBand == .midStageClinical ||
                peptide.evidenceBand == .earlyStageClinical
        case .early:
            peptide.evidenceBand == .preclinical
        case .watchlist:
            peptide.verificationStatus == .draft || peptide.evidenceBand == .unclear
        case .sourceBacked:
            !peptide.sourcePacket.isEmpty
        case .caution:
            peptide.verificationStatus == .blocked
        }
    }
}

enum PeptideDexMode: String, CaseIterable, Hashable {
    case all = "All"
    case goals = "Goals"
    case popular = "Popular"
    case evidence = "Evidence"
    case frontier = "Frontier"
    case newest = "Newest"

    static let primaryCases: [PeptideDexMode] = [.all, .popular, .frontier, .newest]

    var icon: String {
        switch self {
        case .all: "square.grid.2x2.fill"
        case .goals: "target"
        case .popular: "flame.fill"
        case .evidence: "checkmark.seal.fill"
        case .frontier: "scope"
        case .newest: "sparkles"
        }
    }

    var sortMode: PeptideSortMode {
        switch self {
        case .all: .bestOverall
        case .popular, .goals: .mostDiscussed
        case .evidence: .strongestEvidence
        case .frontier: .frontier
        case .newest: .newest
        }
    }
}

enum PeptideSortMode: String, CaseIterable, Hashable {
    case bestOverall
    case mostDiscussed
    case strongestEvidence
    case alphabetical
    case frontier
    case approved
    case newest
    case rareCards

    var label: String {
        switch self {
        case .bestOverall: "Best Overall"
        case .mostDiscussed: "Hype"
        case .strongestEvidence: "Evidence"
        case .alphabetical: "A-Z"
        case .frontier: "Frontier"
        case .approved: "Approved"
        case .newest: "Newest"
        case .rareCards: "Rare Cards"
        }
    }

    var shortLabel: String {
        switch self {
        case .bestOverall: "BEST"
        case .mostDiscussed: "HYPE"
        case .strongestEvidence: "EVID"
        case .alphabetical: "A-Z"
        case .frontier: "LAB"
        case .approved: "FDA"
        case .newest: "NEW"
        case .rareCards: "RARE"
        }
    }

    func sort(_ peptides: [Peptide]) -> [Peptide] {
        switch self {
        case .bestOverall:
            peptides.sorted { lhs, rhs in
                let lhsScore = PeptideRankingEngine.overallScore(lhs)
                let rhsScore = PeptideRankingEngine.overallScore(rhs)
                if lhsScore != rhsScore { return lhsScore > rhsScore }
                return PeptideRankingEngine.hypeRank(for: lhs) < PeptideRankingEngine.hypeRank(for: rhs)
            }
        case .mostDiscussed:
            peptides.sorted { lhs, rhs in
                let lhsRank = PeptideRankingEngine.hypeRank(for: lhs)
                let rhsRank = PeptideRankingEngine.hypeRank(for: rhs)
                if lhsRank != rhsRank { return lhsRank < rhsRank }
                return lhs.evidenceScore > rhs.evidenceScore
            }
        case .strongestEvidence:
            peptides.sorted { lhs, rhs in
                if lhs.evidenceScore != rhs.evidenceScore { return lhs.evidenceScore > rhs.evidenceScore }
                return lhs.displaySourceCount > rhs.displaySourceCount
            }
        case .alphabetical:
            peptides.sorted { lhs, rhs in
                lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
            }
        case .frontier:
            peptides.sorted { lhs, rhs in
                let lhsScore = PeptideRankingEngine.frontierScore(lhs)
                let rhsScore = PeptideRankingEngine.frontierScore(rhs)
                if lhsScore != rhsScore { return lhsScore > rhsScore }
                return PeptideRankingEngine.hypeRank(for: lhs) < PeptideRankingEngine.hypeRank(for: rhs)
            }
        case .approved:
            peptides.sorted { lhs, rhs in
                if lhs.evidenceBand == .approvedHumanUse && rhs.evidenceBand != .approvedHumanUse { return true }
                if lhs.evidenceBand != .approvedHumanUse && rhs.evidenceBand == .approvedHumanUse { return false }
                return lhs.evidenceScore > rhs.evidenceScore
            }
        case .newest:
            peptides.sorted { $0.updatedAt > $1.updatedAt }
        case .rareCards:
            peptides.sorted { lhs, rhs in
                if lhs.pbRarity.rank != rhs.pbRarity.rank { return lhs.pbRarity.rank > rhs.pbRarity.rank }
                return lhs.evidenceScore > rhs.evidenceScore
            }
        }
    }

}

enum PeptideRankingMetric: String, CaseIterable, Hashable {
    case overall
    case hype
    case evidence
    case frontier

    var label: String {
        switch self {
        case .overall: "Overall"
        case .hype: "Hype"
        case .evidence: "Evidence"
        case .frontier: "Frontier"
        }
    }
}

struct DexNavigationRequest: Equatable, Identifiable {
    let id = UUID()
    var mode: PeptideDexMode
    var sortMode: PeptideSortMode
    var category: PeptideCategory?
    var selectedGoal: String?
    var displayLabel: String

    static func ranking(_ metric: PeptideRankingMetric) -> DexNavigationRequest {
        switch metric {
        case .overall:
            DexNavigationRequest(mode: .all, sortMode: .bestOverall, displayLabel: "Best Overall")
        case .hype:
            DexNavigationRequest(mode: .popular, sortMode: .mostDiscussed, displayLabel: "Hype")
        case .evidence:
            DexNavigationRequest(mode: .evidence, sortMode: .strongestEvidence, displayLabel: "Evidence")
        case .frontier:
            DexNavigationRequest(mode: .frontier, sortMode: .frontier, displayLabel: "Frontier")
        }
    }

    static func weightLossRank() -> DexNavigationRequest {
        DexNavigationRequest(
            mode: .goals,
            sortMode: .bestOverall,
            category: .weightLoss,
            selectedGoal: "Weight Loss",
            displayLabel: "Weight Loss"
        )
    }

    static func category(_ category: PeptideCategory, sortMode: PeptideSortMode = .bestOverall) -> DexNavigationRequest {
        DexNavigationRequest(
            mode: .all,
            sortMode: sortMode,
            category: category,
            displayLabel: category.rawValue
        )
    }
}

@Observable
final class DexNavigationCoordinator {
    static let shared = DexNavigationCoordinator()
    var pendingRequest: DexNavigationRequest?
    var navigationTick = UUID()

    private init() {}

    func open(_ request: DexNavigationRequest) {
        pendingRequest = request
        navigationTick = UUID()
    }
}

struct PeptideRankingResult: Equatable {
    let metric: PeptideRankingMetric
    let rank: Int
    let score: Int

    var badge: String {
        "\(metric.label) #\(rank)"
    }

    var compactBadge: String {
        "\(metric.label) #\(rank)"
    }
}

enum PeptideRankingEngine {
    static let researchedAt = "May 22, 2026"
    private static let defaultCatalog = PeptideCatalog.build()

    static func bestRanking(for peptide: Peptide, catalog: [Peptide]? = nil) -> PeptideRankingResult {
        let catalog = catalog ?? defaultCatalog
        let ranks = metricRanks(for: peptide, catalog: catalog)
        return ranks.min { lhs, rhs in
            if lhs.rank != rhs.rank { return lhs.rank < rhs.rank }
            return priority(lhs.metric) < priority(rhs.metric)
        } ?? PeptideRankingResult(metric: .hype, rank: peptide.popularityRank, score: peptide.pbHypeScore)
    }

    static func metricRanks(for peptide: Peptide, catalog: [Peptide]? = nil) -> [PeptideRankingResult] {
        let catalog = catalog ?? defaultCatalog
        return [
            PeptideRankingResult(
                metric: .overall,
                rank: rank(of: peptide, in: catalog, using: overallScore),
                score: overallScore(peptide)
            ),
            PeptideRankingResult(
                metric: .hype,
                rank: hypeRank(for: peptide),
                score: hypeScore(for: peptide)
            ),
            PeptideRankingResult(
                metric: .evidence,
                rank: rank(of: peptide, in: catalog, using: evidenceScore),
                score: evidenceScore(peptide)
            ),
            PeptideRankingResult(
                metric: .frontier,
                rank: rank(of: peptide, in: catalog, using: frontierScore),
                score: frontierScore(peptide)
            )
        ]
    }

    static func explanation(for peptide: Peptide, catalog: [Peptide]? = nil) -> String {
        let catalog = catalog ?? defaultCatalog
        let best = bestRanking(for: peptide, catalog: catalog)
        let ranks = Dictionary(uniqueKeysWithValues: metricRanks(for: peptide, catalog: catalog).map { ($0.metric, $0) })
        let overall = ranks[.overall]?.rank ?? 0
        let evidence = ranks[.evidence]?.rank ?? 0
        let frontier = ranks[.frontier]?.rank ?? 0
        let hype = hypeRank(for: peptide)
        let researchedNote = researchNote(for: peptide)

        return """
        Best Ranking shows the strongest category for this peptide, not a claim that it is best overall.

        \(peptide.name)'s best ranking is \(best.badge). Overall rank #\(overall) is calculated from evidence score, source depth, approval stage, verification status, and a smaller hype signal. Evidence rank #\(evidence) is based on evidence score and linked source depth. Frontier rank #\(frontier) favors newer investigational or high-momentum research items. Hype rank #\(hype) is a curated current-attention rank reviewed against search/news/community signals.

        Research checked: \(researchedNote)

        Last reviewed: \(researchedAt). These rankings are designed to be refreshed by the ranking database job, not treated as permanent medical guidance.
        """
    }

    static func methodologySummary() -> String {
        """
        Overall = evidence-heavy score plus source depth, approval stage, verification status, and a smaller hype signal.
        Hype = curated current-attention rank checked against search/news/community and regulatory movement.
        Evidence = evidence score plus linked source depth.
        Frontier = investigational momentum, recent development stage, trend direction, and Secret Lab/watchlist status.
        """
    }

    static func researchNote(for peptide: Peptide) -> String {
        researchNotesBySlug[peptide.slug] ??
        "Bundled catalog score reviewed from the peptide's evidence band, linked sources, verification state, and curated current-attention rank."
    }

    static func hypeRank(for peptide: Peptide) -> Int {
        researchedHypeRanksBySlug[peptide.slug] ?? peptide.popularityRank
    }

    static func hypeScore(for peptide: Peptide) -> Int {
        max(1, min(99, 100 - hypeRank(for: peptide)))
    }

    static var reviewedTopThirtyHypeSlugs: Set<String> {
        Set(researchedHypeRanksBySlug.keys)
    }

    static func overallScore(_ peptide: Peptide) -> Int {
        var score = peptide.evidenceScore * 2
        score += min(99, hypeScore(for: peptide)) / 2
        score += min(36, peptide.displaySourceCount * 6)
        switch peptide.developmentStage {
        case .approved: score += 70
        case .phase3: score += 44
        case .phase2: score += 28
        case .phase1: score += 16
        case .preclinical: score -= 6
        case .experimental: score -= 12
        case .unclear: score -= 24
        }
        switch peptide.verificationStatus {
        case .verified: score += 34
        case .partiallyVerified: score += 14
        case .draft: score -= 22
        case .blocked: score -= 90
        }
        return score
    }

    static func evidenceScore(_ peptide: Peptide) -> Int {
        var score = peptide.evidenceScore * 4
        score += min(48, peptide.displaySourceCount * 8)
        switch peptide.evidenceBand {
        case .approvedHumanUse: score += 70
        case .lateStageClinical: score += 48
        case .midStageClinical: score += 32
        case .earlyStageClinical: score += 20
        case .preclinical: score += 4
        case .unclear: score -= 24
        }
        if peptide.verificationStatus == .blocked { score -= 100 }
        return score
    }

    static func frontierScore(_ peptide: Peptide) -> Int {
        var score = 0
        if peptide.isSecret { score += 46 }
        if peptide.trendDirection == .up { score += 20 }
        if peptide.developmentStage == .phase3 { score += 34 }
        if peptide.developmentStage == .phase2 { score += 24 }
        if peptide.developmentStage == .phase1 { score += 14 }
        if peptide.developmentStage == .preclinical { score += 8 }
        if peptide.category == .experimental { score += 18 }
        score += min(30, hypeScore(for: peptide) / 2)
        score += min(24, peptide.displaySourceCount * 4)
        if peptide.developmentStage == .approved { score -= 18 }
        if peptide.verificationStatus == .blocked { score -= 80 }
        return score
    }

    private static func rank(of peptide: Peptide, in catalog: [Peptide], using score: (Peptide) -> Int) -> Int {
        let sorted = catalog.sorted { lhs, rhs in
            let lhsScore = score(lhs)
            let rhsScore = score(rhs)
            if lhsScore != rhsScore { return lhsScore > rhsScore }
            let lhsRank = hypeRank(for: lhs)
            let rhsRank = hypeRank(for: rhs)
            if lhsRank != rhsRank { return lhsRank < rhsRank }
            return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
        }
        guard let index = sorted.firstIndex(where: { $0.id == peptide.id }) else { return catalog.count }
        return index + 1
    }

    private static func priority(_ metric: PeptideRankingMetric) -> Int {
        switch metric {
        case .overall: 0
        case .evidence: 1
        case .frontier: 2
        case .hype: 3
        }
    }

    private static let researchNotesBySlug: [String: String] = [
        "bpc-157": "BPC-157 remains a high-attention recovery peptide in 2026. Current review literature and regulatory discussion describe broad public/athlete interest while also emphasizing sparse human efficacy data, so it is valid as Hype #1 but not Overall #1.",
        "semaglutide": "Semaglutide remains one of the strongest overall entries because it combines approved human use, large obesity/diabetes trial programs, high public awareness, and deep source availability.",
        "tirzepatide": "Tirzepatide remains a high overall/evidence metabolic entry because of approved human use, SURMOUNT/Mounjaro/Zepbound visibility, and continuing GLP-1 market attention.",
        "retatrutide": "Retatrutide is a Frontier leader after 2026 phase 3 obesity news and ongoing Lilly TRIUMPH-program attention, but it remains investigational until approval.",
        "ghk-cu": "GHK-Cu has persistent skin/wound/regenerative attention, with FDA 503A discussion for non-injectable use and a source trail that is still more preclinical/topical than broad approved human therapy.",
        "tb-500": "TB-500 stays high-hype in recovery communities and recent compounding/regulatory discussion, but controlled human evidence remains limited.",
        "cjc-1295": "CJC-1295 remains heavily discussed in growth-hormone-axis communities, with hype stronger than source-backed clinical certainty.",
        "ipamorelin": "Ipamorelin remains a common GH-secretagogue discussion item in recovery/body-composition communities, with current attention exceeding source-backed clinical depth.",
        "epithalon": "Epithalon/Epitalon remains visible in longevity peptide discussion and recent compounding/regulatory chatter, but the app should keep it evidence-cautious.",
        "pt-141-bremelanotide": "Bremelanotide is ranked from approved human-use context and sexual-health relevance rather than peptide-hype chatter alone.",
        "wolverine-stack-bpc-157-+-tb-500": "The Wolverine Stack is ranked as a high-hype combination because BPC-157 and TB-500 are discussed together, while combination-specific controlled evidence remains weak.",
        "selank": "Selank remains a nootropic/anxiolytic curiosity with persistent community attention and limited mainstream clinical translation.",
        "semax": "Semax remains a cognitive/nootropic watch item with community attention and limited mainstream clinical translation.",
        "dsip": "DSIP remains a sleep-curiosity peptide, but hype and history exceed modern clinical certainty.",
        "aod-9604": "AOD-9604 remains a fat-loss discussion item with mixed evidence and visible body-composition interest.",
        "kpv": "KPV remains an anti-inflammatory/gut/skin watch item and part of the 2026 compounding/regulatory discussion.",
        "thymosin-alpha-1": "Thymosin alpha-1 has stronger international human-use/evidence context than most wellness-hype peptides.",
        "mots-c": "MOTS-c remains a mitochondrial/longevity/metabolic watch item with active public attention but still limited human-use certainty.",
        "humanin": "Humanin is ranked as a mitochondrial/longevity research peptide with interest more research-oriented than mainstream clinical.",
        "ss-31-elamipretide": "Elamipretide remains a real clinical-development watch item because of mitochondrial-program trials and source-backed translational history.",
        "dihexa": "Dihexa remains high curiosity in cognitive communities, but evidence quality keeps it away from top overall ranking.",
        "pe-22-28": "PE-22-28 remains an early mood-research watch item with limited mainstream evidence depth.",
        "cerebrolysin": "Cerebrolysin has broader human-use discussion than many nootropic peptides, but evidence interpretation remains uneven.",
        "kisspeptin": "Kisspeptin has real reproductive-endocrine human-study relevance, while some compounded forms remain regulatory-sensitive.",
        "follistatin": "Follistatin remains high-attention in muscle-growth/myostatin communities with source depth lagging behind interest.",
        "mgf": "MGF remains a hypertrophy/recovery discussion peptide with limited clinically grounded use context.",
        "ghrp-6": "GHRP-6 remains an older GH-secretagogue discussion item in physique communities.",
        "hexarelin": "Hexarelin remains a niche but visible GH-secretagogue watch item.",
        "tesamorelin": "Tesamorelin ranks better on evidence than hype because it has labeled human-use context and a clearer clinical source trail.",
        "sermorelin": "Sermorelin has more established GH-axis clinical history than many newer secretagogue discussions."
    ]

    private static let researchedHypeRanksBySlug: [String: Int] = [
        "bpc-157": 1,
        "semaglutide": 2,
        "ghk-cu": 3,
        "tb-500": 4,
        "retatrutide": 5,
        "epithalon": 6,
        "cjc-1295": 7,
        "ipamorelin": 8,
        "pt-141-bremelanotide": 9,
        "wolverine-stack-bpc-157-+-tb-500": 10,
        "selank": 11,
        "semax": 12,
        "dsip": 13,
        "melanotan-ii": 14,
        "aod-9604": 15,
        "kpv": 16,
        "thymosin-alpha-1": 17,
        "mots-c": 18,
        "humanin": 19,
        "ss-31-elamipretide": 20,
        "dihexa": 21,
        "pe-22-28": 22,
        "cerebrolysin": 23,
        "kisspeptin": 24,
        "follistatin": 25,
        "mgf": 26,
        "ghrp-6": 27,
        "hexarelin": 28,
        "tesamorelin": 29,
        "sermorelin": 30
    ]
}

struct PeptideDiscoveryEngine {
    static func apply(
        peptides: [Peptide],
        searchText: String = "",
        category: PeptideCategory? = nil,
        evidenceFacet: PeptideEvidenceFacet = .all,
        route: AdministrationRoute? = nil,
        sourceBackedOnly: Bool = false,
        sortMode: PeptideSortMode = .mostDiscussed,
        dexMode: PeptideDexMode = .all,
        selectedGoal: String? = nil
    ) -> [Peptide] {
        var result = peptides

        switch dexMode {
        case .all, .popular, .evidence, .newest:
            break
        case .goals:
            if let selectedGoal, !selectedGoal.isEmpty {
                let categories = GoalSearchViewModel.matchingCategories(for: Set([selectedGoal]))
                result = result.filter { categories.contains($0.category) || $0.searchAliases.contains { alias in alias.localizedCaseInsensitiveContains(selectedGoal) } }
            }
        case .frontier:
            result = result.filter {
                $0.isSecret ||
                $0.verificationStatus == .draft ||
                $0.category == .experimental ||
                $0.developmentStage == .phase3 ||
                $0.developmentStage == .phase2
            }
        }

        if let category {
            result = result.filter { $0.category == category }
        }

        if evidenceFacet != .all {
            result = result.filter { evidenceFacet.matches($0) }
        }

        if let route {
            result = result.filter { $0.administrationRoutes.contains(route) }
        }

        if sourceBackedOnly {
            result = result.filter { !$0.sourcePacket.isEmpty }
        }

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !query.isEmpty {
            result = result
                .map { peptide in (peptide, PeptideSearchIndex.score(query: query, peptide: peptide)) }
                .filter { $0.1 > 0 }
                .sorted { lhs, rhs in
                    if lhs.1 != rhs.1 { return lhs.1 > rhs.1 }
                    return lhs.0.popularityRank < rhs.0.popularityRank
                }
                .map(\.0)
            return result
        }

        if dexMode == .goals, let selectedGoal, !selectedGoal.isEmpty {
            return PeptideSearchIndex.rankForGoal(selectedGoal, peptides: result)
        }

        return sortMode.sort(result)
    }

    static func matches(query: String, peptide: Peptide) -> Bool {
        PeptideSearchIndex.score(query: query, peptide: peptide) > 0
    }

    static func facetCount(
        _ facet: PeptideEvidenceFacet,
        peptides: [Peptide],
        searchText: String = "",
        category: PeptideCategory? = nil,
        route: AdministrationRoute? = nil,
        sourceBackedOnly: Bool = false,
        dexMode: PeptideDexMode = .all,
        selectedGoal: String? = nil
    ) -> Int {
        apply(
            peptides: peptides,
            searchText: searchText,
            category: category,
            evidenceFacet: facet,
            route: route,
            sourceBackedOnly: sourceBackedOnly,
            sortMode: .mostDiscussed,
            dexMode: dexMode,
            selectedGoal: selectedGoal
        )
        .count
    }

    static func matchReasons(for peptide: Peptide, goals: [String] = []) -> [String] {
        var reasons: [String] = []

        if !goals.isEmpty {
            let categories = GoalSearchViewModel.matchingCategories(for: Set(goals))
            if categories.contains(peptide.category) {
                reasons.append(peptide.category.rawValue)
            }
        }

        switch peptide.evidenceBand {
        case .approvedHumanUse:
            reasons.append("Approved use")
        case .lateStageClinical, .midStageClinical, .earlyStageClinical:
            reasons.append("Human evidence")
        case .preclinical:
            reasons.append("Early research")
        case .unclear:
            reasons.append("Watchlist")
        }

        if peptide.displaySourceCount >= 2 {
            reasons.append("\(peptide.displaySourceCount) sources")
        }

        if peptide.trendDirection == .up {
            reasons.append("Trending up")
        }

        if peptide.isSecret || peptide.verificationStatus == .draft {
            reasons.append("Frontier")
        }

        return Array(reasons.prefix(4))
    }
}

struct PeptideSearchIndex {
    static let goalOptions = [
        "Weight Loss", "Recovery", "Sleep", "Skin & Hair", "Longevity",
        "Cognitive", "Hormonal", "Mood", "Sexual Health", "Immune"
    ]

    private static let aliasMap: [String: [String]] = [
        "bremelanotide": ["pt-141", "pt141", "vyleesi", "libido", "sexual desire"],
        "pt-141-bremelanotide": ["pt-141", "pt141", "vyleesi", "bremelanotide", "libido", "sexual desire"],
        "semaglutide": ["ozempic", "wegovy", "rybelsus", "glp-1", "glp1", "fat loss", "weight loss", "oral semaglutide", "semaglutide oral"],
        "tirzepatide": ["mounjaro", "zepbound", "glp-1", "gip", "weight loss", "fat loss"],
        "retatrutide": ["triple agonist", "glp-1", "gip", "glucagon", "weight loss", "fat loss"],
        "brenipatide": ["lilly", "alcohol use disorder", "addiction", "smoking", "tobacco", "bipolar", "mood", "gip", "glp-1", "monthly incretin"],
        "eloralintide": ["amylin", "ly3841136", "obesity", "weight loss", "enlighten", "lilly"],
        "mazdutide": ["glp-1 glucagon", "glp1 glucagon", "alcohol use disorder", "addiction", "metabolic", "lilly"],
        "ss-31-elamipretide": ["ss-31", "ss31", "elamipretide", "mitochondria", "mitochondrial"],
        "bpc-157": ["bpc157", "body protection compound", "injury", "recovery", "repair"],
        "wolverine-stack-bpc-157-+-tb-500": ["wolverine", "wolverine stack", "regen stack", "bpc tb", "bpc tb500", "bpc-157 tb-500", "bpc-157 tb500", "injury stack", "recovery stack", "repair stack"],
        "ghk-cu": ["ghk", "ghkcu", "copper peptide", "skin", "hair", "wound"],
        "selank": ["anxiety", "mood", "cognitive"],
        "semax": ["cognitive", "focus", "brain"],
        "melanotan ii": ["melanotan 2", "mt2", "tan", "pigmentation"],
        "cagrisema": ["cagrilintide semaglutide", "semaglutide cagri combo", "redefine", "amylin glp-1", "weight loss"],
        "zenagamtide-amycretin": ["zenagamtide", "amycretin", "nn9487", "nn9490", "glp-1 amylin", "oral amycretin", "weight loss"],
        "vk2735": ["viking", "gip glp-1", "dual incretin", "venture", "vanquish", "weight loss"],
        "petrelintide": ["zp8396", "zealand", "amylin analog", "zupreme", "weight loss"],
        "survodutide": ["bi 456906", "glp-1 glucagon", "nash", "mash", "liver fat", "weight loss"],
        "pemvidutide": ["alt-801", "glp-1 glucagon", "mash", "nash", "liver fat", "weight loss"],
        "setmelanotide": ["imcivree", "melanocortin", "rare genetic obesity", "mc4r"],
        "pramlintide": ["symlin", "symlinpen", "amylin", "diabetes", "mealtime"],
        "afamelanotide": ["scenesse", "melanocortin", "epp", "phototoxicity", "melanotan 1"]
    ]

    private static let synonymMap: [String: [String]] = [
        "fat": ["weight", "metabolic", "glp-1", "glp1"],
        "weight": ["fat", "metabolic", "glp-1", "glp1", "amylin"],
        "injury": ["recovery", "repair", "healing"],
        "wolverine": ["bpc-157", "tb-500", "repair", "recovery"],
        "skin": ["hair", "copper", "ghk-cu"],
        "brain": ["cognitive", "focus", "neuro"],
        "muscle": ["repair", "growth", "recovery", "follistatin"],
        "mitochondria": ["mitochondrial", "elamipretide", "ss-31"],
        "libido": ["sexual", "bremelanotide", "pt-141"],
        "addiction": ["alcohol", "smoking", "brenipatide", "mazdutide", "reward"],
        "sleep": ["circadian", "melatonin"],
        "anti": ["longevity", "aging", "skin"]
    ]

    static func score(query: String, peptide: Peptide) -> Int {
        let terms = expandedTerms(for: query)
        guard !terms.isEmpty else { return 1 }

        let haystack = peptide.searchHaystack
        var score = 0
        for term in terms {
            if peptide.name.normalizedSearchText.contains(term) { score += 20 }
            if peptide.slug.normalizedSearchText.contains(term) { score += 18 }
            if peptide.searchAliases.contains(where: { $0.normalizedSearchText.contains(term) }) { score += 16 }
            if peptide.searchAliases.contains(where: { $0.normalizedSearchText == term }) { score += 8 }
            if peptide.category.rawValue.normalizedSearchText.contains(term) { score += 10 }
            if peptide.peptideClass.rawValue.normalizedSearchText.contains(term) { score += 10 }
            if haystack.contains(term) { score += 6 }
            if haystack.split(separator: " ").contains(where: { levenshteinWithinOne(String($0), term) }) { score += 4 }
        }

        if score > 0 {
            if peptide.verificationStatus == .partiallyVerified && !peptide.sourcePacket.isEmpty { score += 4 }
            if peptide.developmentStage == .phase3 { score += 8 }
            if peptide.trendDirection == .up { score += 3 }
        }
        return score
    }

    static func rankForGoal(_ goal: String, peptides: [Peptide]) -> [Peptide] {
        let categories = GoalSearchViewModel.matchingCategories(for: Set([goal]))
        return peptides.sorted { lhs, rhs in
            let lhsScore = goalScore(lhs, goal: goal, categories: categories)
            let rhsScore = goalScore(rhs, goal: goal, categories: categories)
            if lhsScore != rhsScore { return lhsScore > rhsScore }
            if lhs.evidenceScore != rhs.evidenceScore { return lhs.evidenceScore > rhs.evidenceScore }
            return lhs.popularityRank < rhs.popularityRank
        }
    }

    static func matchReason(for peptide: Peptide, goal: String?) -> String {
        if let goal, GoalSearchViewModel.matchingCategories(for: Set([goal])).contains(peptide.category) {
            return "Matched \(goal)"
        }
        if peptide.evidenceScore >= 75 { return "Higher evidence" }
        if peptide.verificationStatus == .draft { return "Frontier watchlist" }
        if !peptide.sourcePacket.isEmpty { return "Sources linked" }
        return peptide.peptideClass.rawValue
    }

    static func aliases(for slug: String) -> [String] {
        aliasMap[slug] ?? []
    }

    private static func goalScore(_ peptide: Peptide, goal: String, categories: Set<PeptideCategory>) -> Int {
        var total = 0
        if categories.contains(peptide.category) { total += 60 }
        total += min(25, peptide.evidenceScore / 4)
        if peptide.verificationStatus == .verified { total += 10 }
        if peptide.verificationStatus == .blocked { total -= 80 }
        if peptide.verificationStatus == .draft { total -= 20 }
        total += score(query: goal, peptide: peptide)
        return total
    }

    private static func expandedTerms(for query: String) -> [String] {
        let base = query.normalizedSearchText
            .split(separator: " ")
            .map(String.init)
        let expanded = base.flatMap { term in
            [term] + (synonymMap[term] ?? [])
        }
        return Array(Set(expanded.filter { !$0.isEmpty }))
    }

    private static func levenshteinWithinOne(_ lhs: String, _ rhs: String) -> Bool {
        guard abs(lhs.count - rhs.count) <= 1, lhs.count > 4, rhs.count > 4 else { return false }
        if lhs == rhs { return true }
        let a = Array(lhs)
        let b = Array(rhs)
        var edits = 0
        var i = 0
        var j = 0
        while i < a.count && j < b.count {
            if a[i] == b[j] {
                i += 1
                j += 1
            } else {
                edits += 1
                if edits > 1 { return false }
                if a.count > b.count { i += 1 }
                else if b.count > a.count { j += 1 }
                else {
                    i += 1
                    j += 1
                }
            }
        }
        return true
    }
}

extension Peptide {
    var dexNumber: Int {
        PeptideDexNumber.number(for: slug)
    }

    var peptideClass: PeptideDisplayClass {
        if verificationStatus == .blocked { return .caution }
        if verificationStatus == .draft || isSecret || category == .experimental { return .frontier }
        switch category {
        case .weightLoss: return .metabolic
        case .recovery, .muscleGrowth: return .repair
        case .skinHair, .antiAging: return .skin
        case .sleep: return .sleep
        case .cognitive, .moodAnxiety: return .cognitive
        case .sexualHealth: return .hormonal
        case .immune: return .immune
        case .longevity: return name.localizedCaseInsensitiveContains("elamipretide") ? .mitochondrial : .metabolic
        case .experimental: return .frontier
        }
    }

    var plainEnglishFunction: String {
        if let specificFunction = specificPlainEnglishFunction {
            return specificFunction
        }

        if let purpose = categoryPurposeLine {
            return purpose
        }

        if let overviewSentence = firstUsefulSentence(from: overview) {
            return overviewSentence
        }

        if let pitchSentence = firstUsefulSentence(from: elevatorPitch) {
            return pitchSentence
        }

        if let firstBenefit = benefits.first(where: { !$0.isGenericBenefitLabel }) {
            return firstBenefit
        }

        return elevatorPitch
    }

    private var specificPlainEnglishFunction: String? {
        switch slug {
        case "retatrutide":
            return "reduces appetite, slows stomach emptying, and affects blood sugar/metabolism through GIP, GLP-1, and glucagon receptor activity."
        case "semaglutide":
            return "reduces appetite, slows stomach emptying, and supports blood-sugar control through GLP-1 receptor activity."
        case "tirzepatide":
            return "reduces appetite and supports blood-sugar control through GIP and GLP-1 receptor activity."
        case "liraglutide":
            return "reduces appetite, slows stomach emptying, and supports blood-sugar control through GLP-1 receptor activity."
        default:
            return nil
        }
    }

    var bodyEffectBullets: [String] {
        switch slug {
        case "retatrutide":
            return [
                "Lowers appetite signals through GIP, GLP-1, and glucagon receptor activity.",
                "Slows stomach emptying, which may help people feel full for longer.",
                "Affects blood sugar and energy metabolism through incretin and glucagon pathways."
            ]
        case "semaglutide":
            return [
                "Lowers appetite signals through GLP-1 receptor activity.",
                "Slows stomach emptying, which may help people feel full for longer.",
                "Supports blood-sugar control in approved diabetes and weight-management contexts."
            ]
        case "tirzepatide":
            return [
                "Lowers appetite signals through GIP and GLP-1 receptor activity.",
                "Can help people feel full faster and reduce food cravings.",
                "Supports blood-sugar control in approved diabetes and weight-management contexts."
            ]
        case "liraglutide":
            return [
                "Lowers appetite signals through GLP-1 receptor activity.",
                "Slows stomach emptying, which may help fullness last longer.",
                "Supports blood-sugar control in approved GLP-1 use contexts."
            ]
        default:
            if category == .recovery || category == .muscleGrowth {
                return [
                    "Discussed for tissue-repair and recovery biology.",
                    "Evidence strength depends heavily on source quality and human data.",
                    "Use case remains educational; tracker entries are user-entered only."
                ]
            }
            return [plainEnglishFunction]
        }
    }

    var displaySources: [PeptideSource] {
        var seen = Set<String>()
        let allSources = sourcePacket + dosageSources + safetySources + historySources
        return allSources.compactMap { source in
            let key = source.url.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            guard !key.isEmpty, !seen.contains(key) else { return nil }
            seen.insert(key)
            return source
        }
    }

    var displaySourceCount: Int {
        displaySources.count
    }

    private var categoryPurposeLine: String? {
        let lower = "\(overview) \(elevatorPitch) \(benefits.joined(separator: " "))".lowercased()

        switch category {
        case .weightLoss:
            if lower.contains("diabetes") {
                return "weight management and type 2 diabetes context."
            }
            return "weight-management and metabolic research context."
        case .recovery:
            return "recovery, injury-support, and tissue-repair research."
        case .antiAging:
            return "skin, repair, and healthy-aging research."
        case .muscleGrowth:
            return "muscle, recovery, and growth-hormone-axis research."
        case .cognitive:
            return "cognitive and neuro-research context."
        case .sleep:
            return "sleep and circadian-rhythm support context."
        case .sexualHealth:
            return "sexual-health and libido-related clinical context."
        case .skinHair:
            return "skin, hair, and repair-focused research."
        case .longevity:
            return "longevity, mitochondrial, and aging-biology research."
        case .moodAnxiety:
            return "mood, stress, and anxiety-related research."
        case .immune:
            return "immune-system research and clinical-use context."
        case .experimental:
            return nil
        }
    }

    private func firstUsefulSentence(from text: String) -> String? {
        let firstSentence = text
            .split(separator: ".")
            .map(String.init)
            .first?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard let firstSentence, !firstSentence.isEmpty else { return nil }
        return firstSentence.hasSuffix(".") ? firstSentence : "\(firstSentence)."
    }

    var useCaseLine: String {
        switch verificationStatus {
        case .blocked:
            return plainEnglishFunction.isEmpty
                ? "Caution-only research entry. Not for active tracking."
                : plainEnglishFunction
        case .draft:
            return plainEnglishFunction
        case .verified, .partiallyVerified:
            return plainEnglishFunction
        }
    }

    var statusLabel: String {
        switch verificationStatus {
        case .blocked: return "Safety caution"
        case .draft: return "Watchlist only"
        case .verified, .partiallyVerified:
            switch evidenceBand {
            case .approvedHumanUse: return "Approved use"
            case .lateStageClinical, .midStageClinical, .earlyStageClinical: return "Human evidence"
            case .preclinical: return "Early research"
            case .unclear: return "Needs verification"
            }
        }
    }

    var isTrackableInPersonalLog: Bool {
        verificationStatus != .draft &&
            verificationStatus != .blocked &&
            !sourcePacket.isEmpty &&
            !isSecret &&
            hasSourceBackedDosage
    }

    var searchAliases: [String] {
        var aliases = [
            name,
            slug,
            category.rawValue,
            peptideClass.rawValue
        ]
        aliases.append(contentsOf: PeptideSearchIndex.aliases(for: slug))
        return aliases
    }

    fileprivate var searchHaystack: String {
        [
            name,
            slug,
            category.rawValue,
            peptideClass.rawValue,
            overview,
            elevatorPitch,
            plainEnglishFunction,
            popularitySignal,
            administrationRoutes.map(\.displayName).joined(separator: " "),
            administrationRoutes.map(\.rawValue).joined(separator: " "),
            benefits.joined(separator: " "),
            sourcePacket.map { "\($0.title) \($0.publisher)" }.joined(separator: " "),
            searchAliases.joined(separator: " ")
        ]
        .joined(separator: " ")
        .normalizedSearchText
    }
}

private extension String {
    var isGenericBenefitLabel: Bool {
        let lower = lowercased()
        let genericFragments = [
            "approved glp",
            "comparator drug",
            "human-use evidence",
            "clinical trial base",
            "phase 3 evidence",
            "approved-brand context",
            "mechanism comparison"
        ]
        return genericFragments.contains { lower.contains($0) }
    }
}

enum PeptideDexNumber {
    static let numbersBySlug: [String: Int] = [
        "semaglutide": 1,
        "tirzepatide": 2,
        "bpc-157": 3,
        "ghk-cu": 4,
        "retatrutide": 5,
        "pt-141-bremelanotide": 6,
        "cagrilintide": 7,
        "tesamorelin": 8,
        "liraglutide": 9,
        "ss-31-elamipretide": 10,
        "selank": 11,
        "semax": 12,
        "melanotan-ii": 13,
        "5-amino-1mq": 100,
        "abaloparatide": 101,
        "abarelix": 102,
        "ace-031": 103,
        "adipotide": 104,
        "adrenomedullin": 105,
        "adrenomedullin-2": 106,
        "afamelanotide": 107,
        "albiglutide": 108,
        "amylin": 109,
        "amylin-analog": 110,
        "angiotensin-1-7": 111,
        "angiotensin-ii": 112,
        "aod-9604": 113,
        "apelin": 114,
        "apraglutide": 115,
        "aprotinin": 116,
        "atosiban": 117,
        "atrial-natriuretic-peptide": 118,
        "avexitide": 119,
        "b-type-natriuretic-peptide": 120,
        "bivalirudin": 121,
        "bradykinin": 122,
        "brenipatide": 123,
        "buserelin": 124,
        "c-type-natriuretic-peptide": 125,
        "cagrisema": 126,
        "calcitonin-human": 127,
        "calcitonin-salmon": 128,
        "cangrelor": 129,
        "carbetocin": 130,
        "carperitide": 131,
        "cenderitide": 132,
        "cerebrolysin": 133,
        "cetrorelix": 134,
        "cgrp": 135,
        "cinacalcet": 136,
        "cjc-1295": 137,
        "cjc-1295-dac": 138,
        "cjc-1295-no-dac": 139,
        "cjc-ipamorelin-stack": 140,
        "conivaptan": 141,
        "cotadutide": 142,
        "danuglipron": 143,
        "dasiglucagon": 144,
        "davunetide": 145,
        "degarelix": 146,
        "delta-sleep-inducing-peptide": 147,
        "deltorphin": 148,
        "dermaseptin": 149,
        "dermorphin": 150,
        "desirudin": 151,
        "deslorelin": 152,
        "desmopressin": 153,
        "dihexa": 154,
        "dsip": 155,
        "dulaglutide": 156,
        "ecallantide": 157,
        "efpeglenatide": 158,
        "elagolix": 159,
        "eloralintide": 160,
        "endorphin": 161,
        "enfuvirtide": 162,
        "enkephalin": 163,
        "epitalon": 164,
        "epitalon-blend": 165,
        "epithalamin": 166,
        "epithalon": 167,
        "eptifibatide": 168,
        "etelcalcetide": 169,
        "exenatide": 170,
        "exenatide-er": 171,
        "follistatin": 172,
        "follistatin-315": 173,
        "follistatin-344": 174,
        "foxo4-dri": 175,
        "fragment-176-191": 176,
        "galanin": 177,
        "ganirelix": 178,
        "ghrelin": 179,
        "ghrp-2": 180,
        "ghrp-6": 181,
        "gip": 182,
        "glepaglutide": 183,
        "glp-2": 184,
        "glucagon": 185,
        "glucagon-like-peptide-1": 186,
        "gonadorelin": 187,
        "goserelin": 188,
        "hexarelin": 189,
        "hgh-fragment": 190,
        "hirudin": 191,
        "histrelin": 192,
        "humanin": 193,
        "icatibant": 194,
        "igf-1-des": 195,
        "igf-1-lr3": 196,
        "insulin-aspart": 197,
        "insulin-degludec": 198,
        "insulin-detemir": 199,
        "insulin-glargine": 200,
        "insulin-glulisine": 201,
        "insulin-lispro": 202,
        "ipamorelin": 203,
        "ipamorelin-cjc-1295-stack": 204,
        "ipamorelin-+-cjc-1295-stack": 302,
        "wolverine-stack-bpc-157-+-tb-500": 303,
        "kisspeptin": 205,
        "kisspeptin-10": 206,
        "kisspeptin-54": 207,
        "kisspeptin-analog": 208,
        "kpv": 209,
        "lanreotide": 210,
        "lepirudin": 211,
        "leptin": 212,
        "leuprolide": 213,
        "leuprorelin": 214,
        "lixisenatide": 215,
        "ll-37": 216,
        "ll-37-fragment": 217,
        "ll-37-topical": 218,
        "lypressin": 219,
        "macimorelin": 220,
        "maritide": 221,
        "matrixyl": 222,
        "mazdutide": 223,
        "mechano-growth-factor": 224,
        "melanotan-i": 225,
        "metreleptin": 226,
        "mgf": 227,
        "mots-c": 228,
        "mt-ii": 229,
        "myo-inositol-peptide": 230,
        "myostatin-propeptide": 231,
        "na-selank": 232,
        "na-semax": 233,
        "nafarelin": 234,
        "nap-peptide": 235,
        "natriuretic-peptide": 236,
        "nesiritide": 237,
        "neuromedin-s": 238,
        "neuromedin-u": 239,
        "neuropeptide-s": 240,
        "neuropeptide-y": 241,
        "noopept": 242,
        "obestatin": 243,
        "octreotide": 244,
        "orexin-a": 245,
        "orexin-b": 246,
        "orforglipron": 247,
        "oxyntomodulin": 248,
        "oxytocin": 249,
        "p21": 250,
        "pacap": 251,
        "palmitoyl-pentapeptide-4": 252,
        "palmitoyl-tetrapeptide-7": 253,
        "palmitoyl-tripeptide-1": 254,
        "parathyroid-hormone": 255,
        "pasireotide": 256,
        "pe-22-28": 257,
        "peg-mgf": 258,
        "pemvidutide": 259,
        "pentosan-polysulfate": 260,
        "peptide-yy": 261,
        "petrelintide": 262,
        "pinealon": 263,
        "pramlintide": 264,
        "pramlintide-acetate": 265,
        "pyy3-36": 266,
        "relugolix": 267,
        "selank-amidate": 268,
        "selepressin": 269,
        "semaglutide-cagri-combo": 270,
        "semax-amidate": 271,
        "sermorelin": 272,
        "setmelanotide": 273,
        "shlp2": 274,
        "somatostatin": 275,
        "substance-p": 276,
        "survodutide": 277,
        "t20": 278,
        "tb-500": 279,
        "tb-500-fragment": 280,
        "teduglutide": 281,
        "teriparatide": 282,
        "terlipressin": 283,
        "thymogen": 284,
        "thymosin-alpha-1": 285,
        "thymosin-beta-4": 286,
        "thymosin-beta-4-full": 287,
        "thymulin": 288,
        "tirofiban": 289,
        "tolvaptan": 290,
        "triptorelin": 291,
        "tuftsin": 292,
        "ularitide": 293,
        "urocortin": 294,
        "urocortin-ii": 295,
        "urocortin-iii": 296,
        "vapreotide": 297,
        "vasopressin": 298,
        "vip": 299,
        "vk2735": 300,
        "ziconotide": 301,
        "zenagamtide-amycretin": 304,
        "met-097": 305,
        "met-233-met-097": 306,
        "azd6234": 307,
    ]

    static func number(for slug: String) -> Int {
        numbersBySlug[slug] ?? 9_999
    }

    static func label(for slug: String) -> String {
        String(format: "#%03d", number(for: slug))
    }
}

enum SavedPeptideStore {
    private static let prefix = "savedPeptide."

    static func key(for peptide: Peptide) -> String {
        "\(prefix)\(peptide.id.uuidString)"
    }

    static func isSaved(_ peptide: Peptide, defaults: UserDefaults = .standard) -> Bool {
        defaults.bool(forKey: key(for: peptide))
    }

    static func setSaved(_ isSaved: Bool, for peptide: Peptide, defaults: UserDefaults = .standard) {
        defaults.set(isSaved, forKey: key(for: peptide))
    }

    static func savedPeptides(from peptides: [Peptide], defaults: UserDefaults = .standard) -> [Peptide] {
        peptides.filter { isSaved($0, defaults: defaults) }
    }
}

private extension String {
    var normalizedSearchText: String {
        folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .lowercased()
            .replacingOccurrences(of: "-", with: " ")
            .replacingOccurrences(of: "/", with: " ")
            .replacingOccurrences(of: "_", with: " ")
    }
}

private extension PBRarity {
    var rank: Int {
        switch self {
        case .common: 1
        case .uncommon: 2
        case .rare: 3
        case .legendary: 4
        case .watch: 2
        case .caution: 0
        }
    }
}
