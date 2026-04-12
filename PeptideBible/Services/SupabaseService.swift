import Foundation

// MARK: - Supabase Service
// TODO: Add Supabase Swift SDK dependency and implement real client

@Observable
final class SupabaseService {
    static let shared = SupabaseService()

    private(set) var peptides: [Peptide] = []
    private(set) var goals: [Goal] = []
    private(set) var articles: [Article] = []
    private(set) var isLoading = false
    private(set) var error: String?

    private init() {}

    // MARK: - Peptides

    func fetchPeptides() async {
        isLoading = true
        error = nil

        // TODO: Replace with Supabase client call
        // let response = try await supabase.from("peptides").select().execute()
        // For now, load from seed data
        if let data = loadSeedData() {
            peptides = data
        }

        isLoading = false
    }

    func fetchPeptide(by id: UUID) async -> Peptide? {
        peptides.first { $0.id == id }
    }

    func searchPeptides(query: String) -> [Peptide] {
        guard !query.isEmpty else { return peptides }
        return peptides.filter {
            $0.name.localizedCaseInsensitiveContains(query) ||
            $0.category.rawValue.localizedCaseInsensitiveContains(query)
        }
    }

    func filterPeptides(by category: PeptideCategory) -> [Peptide] {
        peptides.filter { $0.category == category }
    }

    // MARK: - Goals

    func fetchGoals() async {
        // TODO: Supabase fetch
    }

    func findPeptides(for goalIDs: [UUID]) async -> [Peptide] {
        // TODO: Join query on peptide_goals
        return []
    }

    // MARK: - Articles

    func fetchArticles() async {
        // TODO: Supabase fetch
    }

    // MARK: - Seed Data

    private func loadSeedData() -> [Peptide]? {
        guard let url = Bundle.main.url(forResource: "SeedData", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            return samplePeptides()
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode([Peptide].self, from: data)
    }

    // Hardcoded sample data for development
    private func samplePeptides() -> [Peptide] {
        [
            Peptide(
                id: UUID(),
                name: "BPC-157",
                slug: "bpc-157",
                category: .recovery,
                overview: "Body Protection Compound-157 is a synthetic peptide derived from a protein found in human gastric juice. It has shown remarkable healing properties across multiple body systems.",
                elevatorPitch: "The body's repair peptide — heals gut, tendons, muscles, and more",
                dosage: DosageInfo(typicalDose: "250-500 mcg", frequency: "1-2x daily", cycleLength: "4-8 weeks", notes: "SubQ near injury site for localised healing"),
                evidenceScore: 87,
                popularityRank: 1,
                trendDirection: .up,
                history: "Discovered in 1991 from human gastric juice. Over 100 research papers published. Studied extensively for wound healing, gut protection, and tissue repair.",
                sideEffects: "Generally well-tolerated. Rare reports of mild nausea or dizziness. No significant adverse effects in studies.",
                isSecret: false,
                isFree: true,
                imageURL: nil,
                benefits: ["Gut healing", "Tendon repair", "Muscle recovery", "Anti-inflammatory", "Neuroprotective"],
                administrationRoutes: [.subcutaneous, .intramuscular, .oral],
                createdAt: .now,
                updatedAt: .now
            ),
            Peptide(
                id: UUID(),
                name: "GHK-Cu",
                slug: "ghk-cu",
                category: .antiAging,
                overview: "GHK-Cu (Copper Peptide) is a naturally occurring tripeptide with a high affinity for copper ions. It declines with age and plays a key role in skin remodelling and wound healing.",
                elevatorPitch: "Nature's anti-aging molecule — reverses skin aging at the cellular level",
                dosage: DosageInfo(typicalDose: "1-2 mg", frequency: "Daily", cycleLength: "4-12 weeks", notes: "SubQ or topical application"),
                evidenceScore: 78,
                popularityRank: 3,
                trendDirection: .stable,
                history: "Discovered in 1973 by Dr. Loren Pickart. Found naturally in human plasma, saliva, and urine. Concentration drops significantly after age 20.",
                sideEffects: "Minimal side effects. Topical use may cause mild skin irritation in sensitive individuals.",
                isSecret: false,
                isFree: true,
                imageURL: nil,
                benefits: ["Skin rejuvenation", "Collagen synthesis", "Hair growth", "Wound healing", "Anti-wrinkle"],
                administrationRoutes: [.subcutaneous, .topical],
                createdAt: .now,
                updatedAt: .now
            ),
            Peptide(
                id: UUID(),
                name: "Semaglutide",
                slug: "semaglutide",
                category: .weightLoss,
                overview: "Semaglutide is a GLP-1 receptor agonist that mimics the hormone GLP-1. Originally developed for type 2 diabetes, it has become the most prominent weight loss peptide.",
                elevatorPitch: "The weight loss revolution — FDA-approved GLP-1 that rewires appetite",
                dosage: DosageInfo(typicalDose: "0.25-2.4 mg", frequency: "Weekly", cycleLength: "Ongoing", notes: "Gradual dose escalation over 16-20 weeks"),
                evidenceScore: 98,
                popularityRank: 2,
                trendDirection: .up,
                history: "Developed by Novo Nordisk. FDA-approved as Ozempic (2017) for diabetes and Wegovy (2021) for weight management. Largest clinical trials in obesity history.",
                sideEffects: "Common: nausea, vomiting, diarrhea (usually diminish). Rare: pancreatitis, gallbladder issues.",
                isSecret: false,
                isFree: true,
                imageURL: nil,
                benefits: ["Weight loss", "Appetite suppression", "Blood sugar control", "Cardiovascular protection", "Reduced food noise"],
                administrationRoutes: [.subcutaneous, .oral],
                createdAt: .now,
                updatedAt: .now
            ),
            Peptide(
                id: UUID(),
                name: "TB-500",
                slug: "tb-500",
                category: .recovery,
                overview: "TB-500 is a synthetic version of Thymosin Beta-4, a naturally occurring peptide present in almost all human cells. It plays a critical role in tissue repair and regeneration.",
                elevatorPitch: "Universal repair peptide — accelerates healing of muscles, tendons, and ligaments",
                dosage: DosageInfo(typicalDose: "2-5 mg", frequency: "2x per week", cycleLength: "4-6 weeks loading, then maintenance", notes: "Often stacked with BPC-157 for synergistic healing"),
                evidenceScore: 72,
                popularityRank: 4,
                trendDirection: .stable,
                history: "Thymosin Beta-4 was discovered in the thymus gland in the 1960s. TB-500 is a synthetic fragment that retains the active healing properties.",
                sideEffects: "Generally well-tolerated. Head rush, temporary lethargy reported. Theoretical cancer concerns debated.",
                isSecret: false,
                isFree: false,
                imageURL: nil,
                benefits: ["Muscle repair", "Tendon healing", "Flexibility", "Hair regrowth", "Anti-inflammatory"],
                administrationRoutes: [.subcutaneous, .intramuscular],
                createdAt: .now,
                updatedAt: .now
            ),
            Peptide(
                id: UUID(),
                name: "Epithalon",
                slug: "epithalon",
                category: .longevity,
                overview: "Epithalon (Epitalon) is a synthetic tetrapeptide based on Epithalamin, produced by the pineal gland. It activates telomerase, potentially extending cellular lifespan.",
                elevatorPitch: "The longevity peptide — activates telomerase to slow cellular aging",
                dosage: DosageInfo(typicalDose: "5-10 mg", frequency: "Daily for 10-20 days", cycleLength: "10-20 day cycles, 2-3x per year", notes: "SubQ injection, typically before bed"),
                evidenceScore: 65,
                popularityRank: 5,
                trendDirection: .up,
                history: "Developed by Professor Vladimir Khavinson at the St. Petersburg Institute of Bioregulation and Gerontology. Over 35 years of research.",
                sideEffects: "Very few reported side effects. Occasional injection site reactions.",
                isSecret: false,
                isFree: false,
                imageURL: nil,
                benefits: ["Telomere extension", "Anti-aging", "Sleep regulation", "Melatonin production", "Antioxidant"],
                administrationRoutes: [.subcutaneous],
                createdAt: .now,
                updatedAt: .now
            ),
        ]
    }
}
