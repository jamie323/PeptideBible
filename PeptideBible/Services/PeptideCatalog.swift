import Foundation

// MARK: - Peptide Catalog
// Bundled seed dataset for the encyclopedia. Only source-backed fields should ship as visible content.

enum PeptideCatalog {
    static var shippedCount: Int { build().count }
    static var sourceBackedProfileCount: Int {
        build().filter { !$0.sourcePacket.isEmpty && $0.verificationStatus != .draft }.count
    }
    static var doseReadyProfileCount: Int {
        build().filter { $0.isTrackableInPersonalLog }.count
    }

    static func build() -> [Peptide] {
        featuredFree + premiumRealProfiles + watchlistProfiles
    }

    private static func stableID(_ seed: String) -> UUID {
        // Stable FNV-1a-derived UUID so saved stack/favorite IDs do not change between launches.
        let bytes = Array(seed.utf8)
        func hash(_ salt: UInt64) -> UInt64 {
            var value: UInt64 = 0xcbf29ce484222325 ^ salt
            for byte in bytes {
                value ^= UInt64(byte)
                value &*= 0x100000001b3
            }
            return value
        }
        let hi = hash(0x70657074696465)
        let lo = hash(0x6269626c65)
        let uuid = uuid_t(
            UInt8((hi >> 56) & 0xff), UInt8((hi >> 48) & 0xff),
            UInt8((hi >> 40) & 0xff), UInt8((hi >> 32) & 0xff),
            UInt8((hi >> 24) & 0xff), UInt8((hi >> 16) & 0xff),
            UInt8((hi >> 8) & 0xff), UInt8(hi & 0xff),
            UInt8((lo >> 56) & 0xff), UInt8((lo >> 48) & 0xff),
            UInt8((lo >> 40) & 0xff), UInt8((lo >> 32) & 0xff),
            UInt8((lo >> 24) & 0xff), UInt8((lo >> 16) & 0xff),
            UInt8((lo >> 8) & 0xff), UInt8(lo & 0xff)
        )
        return UUID(uuid: uuid)
    }

    // MARK: - Free Tier

    static let featuredFree: [Peptide] = [
        Peptide(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
            name: "BPC-157",
            slug: "bpc-157",
            category: .recovery,
            overview: "BPC-157 is an experimental pentadecapeptide discussed mainly in preclinical musculoskeletal and gastrointestinal healing literature. Human evidence remains sparse, so the encyclopedia treats it as an early-stage research topic rather than an established therapy.",
            elevatorPitch: "Experimental repair peptide with heavy public attention but limited human evidence",
            evidenceScore: 34,
            popularityRank: 1,
            trendDirection: .up,
            history: "The peptide was originally described in gastric peptide research and remains best known through preclinical healing papers and more recent narrative reviews that highlight the lack of robust human data.",
            isSecret: false,
            isFree: true,
            imageURL: nil,
            benefits: ["Preclinical repair signal", "Gastrointestinal healing research", "High public curiosity"],
            administrationRoutes: [.subcutaneous, .oral, .intramuscular],
            evidenceBand: .preclinical,
            developmentStage: .experimental,
            verificationStatus: .partiallyVerified,
            sourcePacket: [
                source(
                    .pubmed,
                    title: "Regeneration or Risk? A Narrative Review of BPC-157 for Musculoskeletal Healing",
                    publisher: "PubMed",
                    url: "https://pubmed.ncbi.nlm.nih.gov/40789979/",
                    publishedDate: date("2025-08-10"),
                    notes: "Narrative review summarizing strong preclinical interest and limited human evidence."
                ),
                source(
                    .pubmed,
                    title: "Safety of Intravenous Infusion of BPC157 in Humans: A Pilot Study",
                    publisher: "PubMed",
                    url: "https://pubmed.ncbi.nlm.nih.gov/40131143/",
                    publishedDate: date("2025-03-26"),
                    notes: "Very small human pilot; not enough to establish broad clinical safety or dosing guidance."
                ),
            ],
            historySources: [
                source(
                    .pubmed,
                    title: "Regeneration or Risk? A Narrative Review of BPC-157 for Musculoskeletal Healing",
                    publisher: "PubMed",
                    url: "https://pubmed.ncbi.nlm.nih.gov/40789979/",
                    publishedDate: date("2025-08-10"),
                    notes: "Used for historical framing and evidence limitations."
                ),
            ],
            lastVerifiedAt: dateTime("2026-04-21T09:00:00Z"),
            popularitySignal: "Strong public interest, but the current evidence base is still dominated by preclinical and review literature.",
            createdAt: seededAt,
            updatedAt: seededAt
        ),
        Peptide(
            id: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!,
            name: "GHK-Cu",
            slug: "ghk-cu",
            category: .antiAging,
            overview: "GHK-Cu is a naturally occurring copper-binding tripeptide most often discussed in wound-healing and dermatology-adjacent research. The public narrative is broader than the evidence base, so the app keeps it framed as an experimental regenerative topic.",
            elevatorPitch: "Copper peptide with regenerative skin and wound-healing research interest",
            evidenceScore: 41,
            popularityRank: 3,
            trendDirection: .stable,
            history: "GHK was identified in human plasma decades ago, and later work explored copper-bound GHK-Cu in wound-healing and fibrosis models. Most of the interesting signal is still preclinical or topical-model work.",
            isSecret: false,
            isFree: true,
            imageURL: nil,
            benefits: ["Dermatology research", "Wound-healing research", "Fibrosis and inflammation studies"],
            administrationRoutes: [.topical, .subcutaneous],
            evidenceBand: .preclinical,
            developmentStage: .experimental,
            verificationStatus: .partiallyVerified,
            sourcePacket: [
                source(
                    .pubmed,
                    title: "Effects of topical copper tripeptide complex on wound healing in an irradiated rat model",
                    publisher: "PubMed",
                    url: "https://pubmed.ncbi.nlm.nih.gov/23744835/",
                    publishedDate: date("2013-06-07"),
                    notes: "Animal topical wound-healing model."
                ),
                source(
                    .pubmed,
                    title: "GHK-Cu-liposomes accelerate scald wound healing in mice by promoting cell proliferation and angiogenesis",
                    publisher: "PubMed",
                    url: "https://pubmed.ncbi.nlm.nih.gov/28370978/",
                    publishedDate: date("2017-04-04"),
                    notes: "Preclinical wound-healing model supporting regenerative interest."
                ),
                source(
                    .pubmed,
                    title: "Protective effects of GHK-Cu in bleomycin-induced pulmonary fibrosis via anti-oxidative stress and anti-inflammation pathways",
                    publisher: "PubMed",
                    url: "https://pubmed.ncbi.nlm.nih.gov/31809714/",
                    publishedDate: date("2019-12-06"),
                    notes: "Preclinical fibrosis model showing broader experimental interest."
                ),
            ],
            historySources: [
                source(
                    .pubmed,
                    title: "Protective effects of GHK-Cu in bleomycin-induced pulmonary fibrosis via anti-oxidative stress and anti-inflammation pathways",
                    publisher: "PubMed",
                    url: "https://pubmed.ncbi.nlm.nih.gov/31809714/",
                    publishedDate: date("2019-12-06"),
                    notes: "Used to support experimental-research framing."
                ),
            ],
            lastVerifiedAt: dateTime("2026-04-21T09:00:00Z"),
            popularitySignal: "Persistent aesthetic and regeneration interest, with most cited evidence still coming from animal or topical-model literature.",
            createdAt: seededAt,
            updatedAt: seededAt
        ),
        Peptide(
            id: UUID(uuidString: "33333333-3333-3333-3333-333333333333")!,
            name: "Semaglutide",
            slug: "semaglutide",
            category: .weightLoss,
            overview: "Semaglutide is a GLP-1 receptor agonist with approved human uses in diabetes and chronic weight management. It is one of the most source-backed compounds in the catalog, with FDA-linked labeling and major obesity trials.",
            elevatorPitch: "Approved GLP-1 with strong clinical evidence in diabetes and weight management",
            dosage: DosageInfo(
                typicalDose: "Weekly dose escalation from 0.25 mg to 2.4 mg in obesity trials and labeling",
                frequency: "Once weekly",
                cycleLength: "Long-term use in approved indications",
                notes: "Educational reference only. Titration and maintenance depend on the labeled product and clinical context."
            ),
            evidenceScore: 96,
            popularityRank: 2,
            trendDirection: .up,
            history: "Semaglutide was developed by Novo Nordisk and advanced through large diabetes and obesity programs before approval in multiple branded products, including Ozempic and Wegovy.",
            sideEffects: "Labeling and major trials commonly report gastrointestinal adverse reactions such as nausea, vomiting, diarrhea, abdominal pain, and constipation, especially during dose escalation.",
            isSecret: false,
            isFree: true,
            imageURL: nil,
            benefits: ["Approved weight-management use", "Approved type 2 diabetes use", "Strong clinical trial base"],
            administrationRoutes: [.subcutaneous],
            evidenceBand: .approvedHumanUse,
            developmentStage: .approved,
            verificationStatus: .verified,
            sourcePacket: [
                source(
                    .dailyMed,
                    title: "Wegovy- semaglutide injection, solution",
                    publisher: "DailyMed",
                    url: "https://dailymed.nlm.nih.gov/dailymed/drugInfo.cfm?setid=f5e548d0-cc79-4c34-a3f5-e20a5b8b6564",
                    publishedDate: date("2026-02-10"),
                    notes: "Primary labeling source for approved dosing and adverse reactions."
                ),
                source(
                    .clinicalTrials,
                    title: "Research Study of How Well Semaglutide Works in People Living With Overweight or Obesity (STEP 1)",
                    publisher: "ClinicalTrials.gov",
                    url: "https://clinicaltrials.gov/study/NCT03548935",
                    publishedDate: date("2018-06-11"),
                    notes: "Landmark obesity trial record supporting late-stage/approved human use framing."
                ),
                source(
                    .pubmed,
                    title: "Once-Weekly Semaglutide in Adults with Overweight or Obesity",
                    publisher: "PubMed",
                    url: "https://pubmed.ncbi.nlm.nih.gov/33567185/",
                    publishedDate: date("2021-03-18"),
                    notes: "STEP 1 phase 3 trial in adults with overweight or obesity without diabetes."
                ),
                source(
                    .pubmed,
                    title: "Semaglutide and Cardiovascular Outcomes in Obesity without Diabetes",
                    publisher: "PubMed",
                    url: "https://pubmed.ncbi.nlm.nih.gov/37952131/",
                    publishedDate: date("2023-12-14"),
                    notes: "SELECT cardiovascular outcomes trial in adults with overweight or obesity and established cardiovascular disease."
                ),
                source(
                    .dailyMed,
                    title: "Ozempic- semaglutide injection, solution",
                    publisher: "DailyMed",
                    url: "https://dailymed.nlm.nih.gov/dailymed/drugInfo.cfm?setid=adec4fd2-6858-4c99-91d4-531f5f2a2d79",
                    publishedDate: date("2025-10-01"),
                    notes: "Primary labeling source for approved type 2 diabetes indication and safety context."
                ),
            ],
            dosageSources: [
                source(
                    .dailyMed,
                    title: "Wegovy- semaglutide injection, solution",
                    publisher: "DailyMed",
                    url: "https://dailymed.nlm.nih.gov/dailymed/drugInfo.cfm?setid=f5e548d0-cc79-4c34-a3f5-e20a5b8b6564",
                    publishedDate: date("2026-02-10"),
                    notes: "Used for labeled weekly titration and maintenance framing."
                ),
            ],
            safetySources: [
                source(
                    .dailyMed,
                    title: "Wegovy- semaglutide injection, solution",
                    publisher: "DailyMed",
                    url: "https://dailymed.nlm.nih.gov/dailymed/drugInfo.cfm?setid=f5e548d0-cc79-4c34-a3f5-e20a5b8b6564",
                    publishedDate: date("2026-02-10"),
                    notes: "Used for common adverse reactions and labeling warnings."
                ),
            ],
            historySources: [
                source(
                    .dailyMed,
                    title: "Wegovy- semaglutide injection, solution",
                    publisher: "DailyMed",
                    url: "https://dailymed.nlm.nih.gov/dailymed/drugInfo.cfm?setid=f5e548d0-cc79-4c34-a3f5-e20a5b8b6564",
                    publishedDate: date("2026-02-10"),
                    notes: "Used for approved-indication and product-history framing."
                ),
                source(
                    .clinicalTrials,
                    title: "Research Study of How Well Semaglutide Works in People Living With Overweight or Obesity (STEP 1)",
                    publisher: "ClinicalTrials.gov",
                    url: "https://clinicaltrials.gov/study/NCT03548935",
                    publishedDate: date("2018-06-11"),
                    notes: "Used for obesity-program context."
                ),
            ],
            lastVerifiedAt: dateTime("2026-04-21T09:00:00Z"),
            popularitySignal: "Approved status plus sustained obesity-trial visibility keep semaglutide at the center of category attention.",
            createdAt: seededAt,
            updatedAt: seededAt
        ),
    ]

    // MARK: - Premium Profiles

    static let premiumRealProfiles: [Peptide] = [
        premium("TB-500", .recovery, pitch: "Experimental tissue-repair peptide in sports and recovery discussions", evidence: 40, rank: 4, trend: .stable, benefits: ["Tissue-repair discussion", "Injury-recovery watch", "Limited human data"]),
        premium("Epithalon", .longevity, pitch: "Longevity-oriented peptide discussed mainly in early or non-mainstream evidence contexts", evidence: 33, rank: 5, trend: .up, benefits: ["Telomere-aging discussion", "Longevity watch", "Non-mainstream evidence"]),
        premium("CJC-1295", .muscleGrowth, pitch: "Growth-hormone-axis peptide tracked for physique and recovery communities", evidence: 39, rank: 6, trend: .stable, benefits: ["GH-axis signal", "Body-composition discussion", "Route-dependent context"]),
        premium("Ipamorelin", .muscleGrowth, pitch: "Commonly discussed GH secretagogue in physique and recovery circles", evidence: 39, rank: 7, trend: .up, benefits: ["GH-secretagogue signal", "Recovery community watch", "Human-context questions"]),
        premiumBremelanotide(),
        watchlistWolverineStack(),
        premium("Selank", .moodAnxiety, pitch: "Nootropic/anxiolytic peptide with mixed accessibility and evidence questions", evidence: 28, rank: 9, trend: .stable, benefits: ["Anxiety-context watch", "Cognition discussion", "Regional-use data"]),
        premium("Semax", .cognitive, pitch: "Cognitive-focused peptide tracked mostly through non-mainstream experimental literature", evidence: 29, rank: 10, trend: .up, benefits: ["Cognitive-performance watch", "Neuroprotection discussion", "Human-data limits"]),
        premium("DSIP", .sleep, pitch: "Sleep-oriented peptide with longstanding curiosity but limited modern source-backed clarity", evidence: 20, rank: 11, trend: .stable, benefits: ["Sleep-architecture claims", "Older evidence base", "Modern-data gap"]),
        blockedMelanotanII(),
        premium("AOD-9604", .weightLoss, pitch: "Metabolic peptide discussed as a fat-loss candidate with mixed evidence depth", evidence: 31, rank: 13, trend: .stable, benefits: ["Fat-metabolism discussion", "Body-composition watch", "Evidence mixed"]),
        premium("KPV", .immune, pitch: "Anti-inflammatory tripeptide tracked for gut and skin discussions", evidence: 27, rank: 14, trend: .up, benefits: ["Inflammation-pathway watch", "Gut-skin discussion", "Early evidence"]),
        premium("Thymosin Alpha-1", .immune, pitch: "Immune-focused peptide with a more established international evidence history than most of the catalog", evidence: 72, rank: 15, trend: .stable, benefits: ["Immune modulation", "Human-use context", "Research breadth"]),
        premium("MOTS-c", .longevity, pitch: "Mitochondrial peptide drawing continued metabolic and longevity attention", evidence: 35, rank: 16, trend: .up, benefits: ["Mitochondrial signaling", "Metabolic-aging watch", "Translation gap"]),
        premium("Humanin", .longevity, pitch: "Mitochondrial survival peptide tracked for aging and neuroprotection research", evidence: 30, rank: 17, trend: .stable, benefits: ["Cell-stress signaling", "Neuroprotection discussion", "Early-stage evidence"]),
        watchlistElamipretide(),
        premium("Dihexa", .cognitive, pitch: "Highly discussed cognitive peptide with limited trustworthy human data", evidence: 18, rank: 19, trend: .up, benefits: ["Cognition hype", "Sparse human data", "High caution"]),
        premium("PE-22-28", .moodAnxiety, pitch: "Early antidepressant-oriented peptide still best treated as a watch item", evidence: 17, rank: 20, trend: .up, benefits: ["Mood-pathway research", "Preclinical-heavy", "Watchlist only"]),
        premium("Cerebrolysin", .cognitive, pitch: "Neuro-focused peptide mixture with broad discussion and uneven evidence interpretation", evidence: 54, rank: 21, trend: .stable, benefits: ["Neuro-repair research", "Human-use context", "Mechanism complexity"]),
        watchlistKisspeptin(),
        premium("Follistatin", .muscleGrowth, pitch: "Myostatin-pathway peptide that attracts outsized attention relative to accessible evidence", evidence: 26, rank: 23, trend: .up, benefits: ["Myostatin pathway", "Muscle-growth hype", "Evidence caution"]),
        premium("MGF", .muscleGrowth, pitch: "IGF-related growth factor variant tracked in hypertrophy discussions", evidence: 25, rank: 24, trend: .stable, benefits: ["IGF-axis context", "Hypertrophy discussion", "Formulation questions"]),
        premium("GHRP-6", .muscleGrowth, pitch: "Older GH secretagogue still widely discussed in physique circles", evidence: 34, rank: 25, trend: .stable, benefits: ["GH-secretagogue signal", "Appetite-context watch", "Older evidence"]),
        premium("Hexarelin", .muscleGrowth, pitch: "Potent GH secretagogue with niche ongoing interest", evidence: 33, rank: 26, trend: .stable, benefits: ["GH-axis signal", "Cardio-research context", "Niche discussion"]),
        premiumTesamorelin(),
        premium("Thymosin Beta-4 (full)", .recovery, pitch: "Parent molecule to TB-500 with continuing repair and regeneration interest", evidence: 41, rank: 28, trend: .stable, benefits: ["Repair-biology context", "Regeneration research", "TB-500 comparison"]),
        premium("5-Amino-1MQ", .weightLoss, pitch: "Metabolic small-molecule candidate often discussed alongside peptides in body-composition communities", evidence: 19, rank: 29, trend: .up, benefits: ["NNMT-pathway watch", "Body-composition discussion", "Not a peptide"]),
        premium("Sermorelin", .muscleGrowth, pitch: "Growth-hormone-axis peptide with more established clinical history than newer secretagogues", evidence: 58, rank: 30, trend: .stable, benefits: ["GH-axis research", "Human-use context", "Recovery discussions"]),
        premium("Ipamorelin + CJC-1295 Stack", .muscleGrowth, pitch: "Combination stack popular in community discussion but not a verified medical standard", evidence: 24, rank: 31, trend: .up, benefits: ["Combination watch", "Community popularity", "Not a standard"]),
        premiumLiraglutide(),
        premiumTirzepatide(),
        watchlistRetatrutide(),
        watchlistCagriSema(),
        watchlistZenagamtide(),
        watchlistVK2735(),
        watchlistMET097(),
        watchlistMET233Combo(),
        watchlistPetrelintide(),
        watchlistAZD6234(),
        watchlistSurvodutide(),
        watchlistPemvidutide(),
        premiumSetmelanotide(),
        premiumPramlintide(),
        premiumAfamelanotide(),
        watchlistBrenipatide(),
        watchlistEloralintide(),
        watchlistMazdutide(),
        premium("LL-37", .immune, pitch: "Host-defense peptide with broad interest and a still-evolving clinical picture", evidence: 42, rank: 34, trend: .stable, benefits: ["Antimicrobial research", "Wound-healing research", "Early clinical context"]),
    ]

    // Searchable breadth layer. These records are deliberately marked as
    // draft/watchlist entries: no dose, no route, no safety claims, and no
    // evidence score is shown in the UI until a source is reviewed.
    private static let watchlistNames: [String] = [
        "Retatrutide", "Survodutide", "Petrelintide", "Eloralintide", "Cagrilintide",
        "CagriSema", "MariTide", "Pemvidutide", "Mazdutide", "Cotadutide",
        "Danuglipron", "Orforglipron", "VK2735", "Brenipatide", "Pramlintide",
        "Avexitide", "Glepaglutide", "Teduglutide", "Apraglutide", "Dasiglucagon",
        "Glucagon", "Oxyntomodulin", "Exenatide", "Dulaglutide", "Exenatide ER",
        "Insulin lispro", "Insulin aspart", "Insulin glulisine", "Insulin degludec", "Insulin glargine",
        "Insulin detemir", "Pramlintide acetate", "Glucagon-like peptide 1", "GLP-2", "GIP",
        "Amylin", "Leptin", "Metreleptin", "Setmelanotide", "Melanotan I",
        "Afamelanotide", "MT-II",
        "Sermorelin", "CJC-1295 DAC", "CJC-1295 no DAC", "Ipamorelin",
        "GHRP-2", "GHRP-6", "Hexarelin", "Macimorelin", "Gonadorelin",
        "Triptorelin", "Leuprolide", "Goserelin", "Histrelin", "Nafarelin",
        "Buserelin", "Deslorelin", "Degarelix", "Ganirelix", "Cetrorelix",
        "Relugolix", "Elagolix", "Abarelix", "Kisspeptin-10", "Kisspeptin-54",
        "Oxytocin", "Carbetocin", "Vasopressin", "Desmopressin", "Terlipressin",
        "Selepressin", "Lypressin", "Atosiban", "Conivaptan", "Tolvaptan",
        "Somatostatin", "Octreotide", "Lanreotide", "Pasireotide", "Vapreotide",
        "Calcitonin salmon", "Calcitonin human", "Teriparatide", "Abaloparatide", "Parathyroid hormone",
        "Etelcalcetide", "Cinacalcet", "Nesiritide", "Carperitide", "Ularitide",
        "Cenderitide", "Angiotensin II", "Angiotensin 1-7", "Bradykinin", "Icatibant",
        "Ecallantide", "Aprotinin", "Bivalirudin", "Hirudin", "Lepirudin",
        "Desirudin", "Cangrelor", "Eptifibatide", "Tirofiban", "Ziconotide",
        "Leuprorelin", "Enfuvirtide", "T20",
        "Semaglutide Cagri combo", "Albiglutide", "Lixisenatide", "Efpeglenatide",
        "TB-500 fragment", "Thymosin beta-4", "Thymosin alpha-1", "Thymulin",
        "KPV", "LL-37 fragment", "Thymogen", "Tuftsin",
        "NA-Semax", "NA-Selank", "DSIP", "Delta sleep-inducing peptide",
        "Epitalon", "Epithalamin", "MOTS-c", "Humanin", "SHLP2",
        "FOXO4-DRI",
        "Matrixyl", "Palmitoyl pentapeptide-4", "Palmitoyl tripeptide-1", "Palmitoyl tetrapeptide-7",
        "AOD-9604", "Fragment 176-191", "HGH fragment", "Myo-inositol peptide", "Adipotide",
        "Dihexa", "PE-22-28", "Pinealon", "Cerebrolysin", "Noopept",
        "NAP peptide", "Davunetide", "Selank amidate", "Semax amidate", "P21",
        "Dermorphin", "Deltorphin", "Endorphin", "Enkephalin", "Substance P",
        "Neuropeptide Y", "VIP", "PACAP", "CGRP", "Galanin",
        "Follistatin 344", "Follistatin 315", "ACE-031", "Myostatin propeptide", "MGF",
        "IGF-1 LR3", "IGF-1 DES", "Mechano growth factor", "PEG-MGF", "CJC/Ipamorelin stack",
        "LL-37 topical", "Pentosan polysulfate", "Epitalon blend", "Kisspeptin analog", "Amylin analog",
        "Peptide YY", "PYY3-36", "Neuropeptide S", "Urocortin", "Urocortin II",
        "Urocortin III", "Apelin", "Adrenomedullin", "Adrenomedullin 2", "Natriuretic peptide",
        "Atrial natriuretic peptide", "B-type natriuretic peptide", "C-type natriuretic peptide", "Neuromedin U", "Neuromedin S",
        "Orexin A", "Orexin B", "Ghrelin", "Obestatin", "Dermaseptin"
    ]

    private static var watchlistProfiles: [Peptide] {
        var seenSlugs = Set((featuredFree + premiumRealProfiles).map(\.slug))
        return watchlistNames.enumerated().compactMap { index, name in
            let profileSlug = slug(for: name)
            guard !seenSlugs.contains(profileSlug) else { return nil }
            seenSlugs.insert(profileSlug)
            return watchlistProfile(name: name, index: index)
        }
    }

    private static func premiumBremelanotide() -> Peptide {
        let label = source(
            .dailyMed,
            title: "VYLEESI- bremelanotide injection",
            publisher: "DailyMed",
            url: "https://dailymed.nlm.nih.gov/dailymed/getFile.cfm?setid=f1d0c1b5-2f39-4bad-a6a4-0066e3ad5dcf&type=pdf",
            publishedDate: nil,
            notes: "Current U.S. labeling for the approved bremelanotide product."
        )
        let phase3 = source(
            .pubmed,
            title: "Bremelanotide for the Treatment of Hypoactive Sexual Desire Disorder: Two Randomized Phase 3 Trials",
            publisher: "PubMed",
            url: "https://pubmed.ncbi.nlm.nih.gov/31599840/",
            publishedDate: date("2019-10-10"),
            notes: "Phase 3 RECONNECT publication covering efficacy and safety."
        )

        return Peptide(
            id: stableID("pt-141-bremelanotide"),
            name: "PT-141 (Bremelanotide)",
            slug: "pt-141-bremelanotide",
            category: .sexualHealth,
            overview: "Bremelanotide is an approved melanocortin receptor agonist marketed as Vyleesi for acquired, generalized hypoactive sexual desire disorder in premenopausal women. In the app it is framed through the approved product and phase 3 evidence, not as a generic libido protocol.",
            elevatorPitch: "Approved sexual-health peptide with defined as-needed labeling and phase 3 data",
            dosage: DosageInfo(
                typicalDose: "1.75 mg subcutaneously as needed, with no more than one dose in 24 hours and no more than eight doses per month",
                frequency: "As needed",
                cycleLength: "Use is constrained by labeled monthly and daily limits",
                notes: "Educational reference only. This summary follows the approved Vyleesi label rather than community-use protocols."
            ),
            evidenceScore: 84,
            popularityRank: 8,
            trendDirection: .up,
            history: "Bremelanotide reached approval through the Vyleesi program after phase 3 RECONNECT trials in premenopausal women with acquired, generalized HSDD.",
            sideEffects: "Labeling and phase 3 data commonly describe nausea, flushing, injection-site reactions, and headache, with blood-pressure and pigmentation warnings also included in the official safety profile.",
            isSecret: false,
            isFree: false,
            imageURL: nil,
            benefits: ["Approved-brand context", "Phase 3 evidence", "Mechanism comparison"],
            administrationRoutes: [.subcutaneous],
            evidenceBand: .approvedHumanUse,
            developmentStage: .approved,
            verificationStatus: .verified,
            sourcePacket: [label, phase3],
            dosageSources: [label, phase3],
            safetySources: [label, phase3],
            historySources: [label, phase3],
            lastVerifiedAt: seededAt,
            popularitySignal: "Approved status plus a distinct as-needed mechanism keep bremelanotide relevant in sexual-health comparisons.",
            createdAt: seededAt,
            updatedAt: seededAt
        )
    }

    private static func watchlistWolverineStack() -> Peptide {
        let bpcReview = source(
            .pubmed,
            title: "Regeneration or Risk? A Narrative Review of BPC-157 for Musculoskeletal Healing",
            publisher: "PubMed",
            url: "https://pubmed.ncbi.nlm.nih.gov/40789979/",
            publishedDate: date("2025-08-10"),
            notes: "Used to frame BPC-157 as high-attention but still limited in human evidence."
        )
        let tb4Trial = source(
            .clinicalTrials,
            title: "Thymosin Beta 4 in Patients With ST Elevation Myocardial Infarction",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT05984134",
            publishedDate: nil,
            notes: "Used as a parent-molecule research anchor for thymosin beta-4/TB-500 discussion."
        )

        return Peptide(
            id: stableID("wolverine-stack-bpc-157-tb-500"),
            name: "Wolverine Stack (BPC-157 + TB-500)",
            slug: "wolverine-stack-bpc-157-+-tb-500",
            category: .recovery,
            overview: "The Wolverine Stack is the community nickname for pairing BPC-157 with TB-500 in injury-recovery and tissue-repair chatter. Peptide Bible treats it as a high-hype combination idea, not a proven treatment path, because the evidence trail is mostly separate-compound research and community anecdote rather than controlled combination trials.",
            elevatorPitch: "High-hype recovery stack with plausible mechanism logic but no verified combination evidence",
            evidenceScore: 22,
            popularityRank: 9,
            trendDirection: .up,
            history: "BPC-157 and TB-500 are often discussed together in self-experimentation communities because both are associated with repair biology. The app intentionally separates hype from evidence: each compound has its own research trail, but the stack itself remains unverified.",
            isSecret: true,
            isFree: false,
            imageURL: nil,
            benefits: ["Wolverine-stack hype", "Recovery community watch", "Unverified combination"],
            administrationRoutes: [],
            evidenceBand: .preclinical,
            developmentStage: .experimental,
            verificationStatus: .partiallyVerified,
            sourcePacket: [bpcReview, tb4Trial],
            historySources: [bpcReview, tb4Trial],
            lastVerifiedAt: seededAt,
            popularitySignal: "Community attention is high, but Peptide Bible does not show dosing or tracking for this combination until controlled evidence exists.",
            createdAt: seededAt,
            updatedAt: seededAt
        )
    }

    private static func premiumTesamorelin() -> Peptide {
        let label = source(
            .dailyMed,
            title: "EGRIFTA SV- tesamorelin",
            publisher: "DailyMed",
            url: "https://dailymed.nlm.nih.gov/dailymed/getFile.cfm?setid=3d783378-b02d-4f19-99dd-0fc91a042224&type=pdf",
            publishedDate: nil,
            notes: "Current U.S. labeling for tesamorelin injection."
        )
        let trial = source(
            .clinicalTrials,
            title: "Body Composition and Adipose Tissue in HIV",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT03226821",
            publishedDate: date("2017-07-25"),
            notes: "Public trial record reflecting ongoing body-composition work in the labeled disease area."
        )

        return Peptide(
            id: stableID("tesamorelin"),
            name: "Tesamorelin",
            slug: "tesamorelin",
            category: .weightLoss,
            overview: "Tesamorelin is an approved GHRH analog used in the U.S. to reduce excess abdominal fat in adults with HIV and lipodystrophy. The app keeps the entry tightly aligned to that labeled context instead of treating it as a general-purpose fat-loss peptide.",
            elevatorPitch: "Approved GHRH analog with a specific HIV-lipodystrophy indication",
            dosage: DosageInfo(
                typicalDose: "Follow the current Egrifta formulation instructions; labeled tesamorelin is administered subcutaneously once daily",
                frequency: "Daily",
                cycleLength: "Long-term use in the labeled indication",
                notes: "Educational reference only. Egrifta formulations are not interchangeable, so the product label matters."
            ),
            evidenceScore: 81,
            popularityRank: 27,
            trendDirection: .stable,
            history: "Tesamorelin reached approval through the Egrifta program for HIV-associated lipodystrophy and continues to be discussed because it has a clearer human-use trail than most growth-hormone-axis peptides.",
            sideEffects: "Official labeling highlights arthralgia, injection-site reactions, peripheral edema, myalgia, and hyperglycemia-related precautions, along with hypersensitivity and malignancy warnings in appropriate settings.",
            isSecret: false,
            isFree: false,
            imageURL: nil,
            benefits: ["Approved-indication context", "Visceral-fat research", "Human-use evidence"],
            administrationRoutes: [.subcutaneous],
            evidenceBand: .approvedHumanUse,
            developmentStage: .approved,
            verificationStatus: .verified,
            sourcePacket: [label, trial],
            dosageSources: [label],
            safetySources: [label],
            historySources: [label, trial],
            lastVerifiedAt: seededAt,
            popularitySignal: "Tesamorelin stands out because it has a labeled human-use indication in a category dominated by experimental GH-axis compounds.",
            createdAt: seededAt,
            updatedAt: seededAt
        )
    }

    private static func premiumLiraglutide() -> Peptide {
        let label = source(
            .dailyMed,
            title: "SAXENDA- liraglutide injection, solution",
            publisher: "DailyMed",
            url: "https://dailymed.nlm.nih.gov/dailymed/downloadpdffile.cfm?setId=7b11f6ac-4c27-4748-9e65-22d4cf3adfb4",
            publishedDate: nil,
            notes: "Current U.S. labeling for liraglutide 3.0 mg weight-management use."
        )
        let trial = source(
            .pubmed,
            title: "Improvements in health-related quality of life with liraglutide 3.0 mg compared with placebo in weight management",
            publisher: "PubMed",
            url: "https://pubmed.ncbi.nlm.nih.gov/27198973/",
            publishedDate: date("2016-05-17"),
            notes: "PubMed entry tied to the SCALE Obesity and Prediabetes program."
        )

        return Peptide(
            id: stableID("liraglutide"),
            name: "Liraglutide",
            slug: "liraglutide",
            category: .weightLoss,
            overview: "Liraglutide is an earlier GLP-1 receptor agonist with approved human use in weight management and diabetes. In the premium library it acts as a source-backed comparator for the newer incretin class rather than a vague legacy entry.",
            elevatorPitch: "Earlier approved GLP-1 comparator with clear dose-escalation labeling",
            dosage: DosageInfo(
                typicalDose: "Daily escalation from 0.6 mg to a 3 mg maintenance dose for weight-management labeling",
                frequency: "Once daily",
                cycleLength: "Long-term use in approved indications",
                notes: "Educational reference only. Dose escalation follows the product label rather than informal community use."
            ),
            evidenceScore: 89,
            popularityRank: 32,
            trendDirection: .stable,
            history: "Liraglutide became one of the first GLP-1 agents to cross from diabetes use into dedicated obesity treatment programs, including the SCALE studies that shaped weight-management positioning.",
            sideEffects: "Labeling commonly reports nausea, vomiting, diarrhea, constipation, headache, decreased appetite, dyspepsia, fatigue, and injection-site reactions, with warnings around pancreatitis, gallbladder disease, and thyroid C-cell tumor findings in rodents.",
            isSecret: false,
            isFree: false,
            imageURL: nil,
            benefits: ["Approved GLP-1", "Comparator drug", "Human-use evidence"],
            administrationRoutes: [.subcutaneous],
            evidenceBand: .approvedHumanUse,
            developmentStage: .approved,
            verificationStatus: .verified,
            sourcePacket: [label, trial],
            dosageSources: [label],
            safetySources: [label],
            historySources: [label, trial],
            lastVerifiedAt: seededAt,
            popularitySignal: "Liraglutide remains relevant because it is a labeled comparator for newer metabolic agents and still anchors parts of the obesity evidence base.",
            createdAt: seededAt,
            updatedAt: seededAt
        )
    }

    private static func premiumTirzepatide() -> Peptide {
        let label = source(
            .dailyMed,
            title: "ZEPBOUND- tirzepatide injection, solution",
            publisher: "DailyMed",
            url: "https://dailymed.nlm.nih.gov/dailymed/downloadpdffile.cfm?setId=487cd7e7-434c-4925-99fa-aa80b1cc776b",
            publishedDate: nil,
            notes: "Current U.S. labeling for tirzepatide weight-management use."
        )
        let trial = source(
            .clinicalTrials,
            title: "A Study of Tirzepatide (LY3298176) in Participants With Obesity or Overweight",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT04184622",
            publishedDate: date("2019-12-17"),
            notes: "SURMOUNT-1 public trial record."
        )

        return Peptide(
            id: stableID("tirzepatide"),
            name: "Tirzepatide",
            slug: "tirzepatide",
            category: .weightLoss,
            overview: "Tirzepatide is an approved dual GIP/GLP-1 agonist used in major obesity and diabetes programs. It now appears in the premium library as a source-backed approved comparator, with official labeling and the public SURMOUNT-1 record attached.",
            elevatorPitch: "Approved dual incretin agonist with major category momentum and strong public evidence",
            dosage: DosageInfo(
                typicalDose: "Weekly escalation beginning at 2.5 mg, then increasing in 2.5 mg steps to labeled maintenance options",
                frequency: "Once weekly",
                cycleLength: "Long-term use in approved indications",
                notes: "Educational reference only. Maintenance options and escalation timing should be read from the current Zepbound label."
            ),
            evidenceScore: 96,
            popularityRank: 33,
            trendDirection: .up,
            history: "Tirzepatide moved from diabetes development into dedicated obesity trials such as SURMOUNT-1 before reaching approval in branded metabolic products, making it one of the best-documented premium entries.",
            sideEffects: "The official safety profile commonly includes nausea, diarrhea, vomiting, constipation, abdominal pain, dyspepsia, injection-site reactions, and class-style warnings involving pancreatitis, gallbladder disease, severe gastrointestinal events, and thyroid C-cell tumor findings in rodents.",
            isSecret: false,
            isFree: false,
            imageURL: nil,
            benefits: ["Approved human use", "Major obesity category relevance", "Mechanism comparison"],
            administrationRoutes: [.subcutaneous],
            evidenceBand: .approvedHumanUse,
            developmentStage: .approved,
            verificationStatus: .verified,
            sourcePacket: [label, trial],
            dosageSources: [label],
            safetySources: [label],
            historySources: [label, trial],
            lastVerifiedAt: seededAt,
            popularitySignal: "Approval plus sustained SURMOUNT visibility keep tirzepatide near the top of current metabolic research attention.",
            createdAt: seededAt,
            updatedAt: seededAt
        )
    }

    private static func watchlistRetatrutide() -> Peptide {
        let phase3 = source(
            .clinicalTrials,
            title: "A Study of Retatrutide (LY3437943) in Participants Who Have Obesity or Overweight (TRIUMPH-1)",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT05929066",
            publishedDate: nil,
            notes: "Phase 3 obesity trial record for Lilly's triple GIP/GLP-1/glucagon agonist."
        )
        let outcomes = source(
            .clinicalTrials,
            title: "The Effect of Retatrutide Once Weekly on Cardiovascular Outcomes and Kidney Outcomes in Adults Living With Obesity",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT06383390",
            publishedDate: nil,
            notes: "Large phase 3 outcomes-oriented record; investigational, not approved."
        )

        return frontierPipelineProfile(
            idSeed: "retatrutide",
            name: "Retatrutide",
            slug: "retatrutide",
            pitch: "Triple incretin agonist and one of the most watched next-wave obesity programs",
            overview: "Retatrutide is Lilly's investigational GIP/GLP-1/glucagon receptor agonist. It belongs near the top of Secret Lab because it has real phase 3 records and outsized metabolic interest, but it is still pipeline intelligence rather than an approved therapy.",
            benefits: ["Triple agonist", "Phase 3 obesity program", "Frontier metabolic signal"],
            evidence: 82,
            rank: 4,
            sources: [phase3, outcomes]
        )
    }

    private static func watchlistCagriSema() -> Peptide {
        let redefine = source(
            .clinicalTrials,
            title: "A Research Study of How Well CagriSema Helps People With Excess Body Weight Lose Weight (REDEFINE 1)",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT05567796",
            publishedDate: nil,
            notes: "Phase 3 fixed-ratio cagrilintide/semaglutide obesity program."
        )
        let cagrilintide = source(
            .clinicalTrials,
            title: "Research Study Investigating How Well NNC0174-0833 Works in People Suffering From Overweight or Obesity",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT03856047",
            publishedDate: nil,
            notes: "Cagrilintide phase 2 record with public publication links."
        )

        return frontierPipelineProfile(
            idSeed: "cagrisema",
            name: "CagriSema",
            slug: "cagrisema",
            pitch: "Novo Nordisk's cagrilintide plus semaglutide combination for next-gen weight management",
            overview: "CagriSema combines an amylin analog strategy with semaglutide. It is useful for users because it explains why the next wave of metabolic products is not just 'more GLP-1' but multi-pathway appetite and weight biology.",
            benefits: ["Amylin plus GLP-1", "Phase 3 program", "Combination strategy"],
            evidence: 80,
            rank: 5,
            sources: [redefine, cagrilintide]
        )
    }

    private static func watchlistZenagamtide() -> Peptide {
        let phase1 = source(
            .clinicalTrials,
            title: "A Research Study on How NNC0487-0111 Works in People With Overweight or Obesity",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT05369390",
            publishedDate: nil,
            notes: "Amycretin/zenagamtide first-in-human study record with linked Lancet publication."
        )
        let pipeline = source(
            .sponsor,
            title: "Novo Nordisk Q1 2026 investor presentation: zenagamtide pipeline",
            publisher: "Novo Nordisk",
            url: "https://www.novonordisk.com/content/dam/nncorp/global/en/investors/pdfs/financial-results/2026/Q1-2026-investor-presentation.pdf",
            publishedDate: date("2026-05-07"),
            notes: "Sponsor pipeline material listing subcutaneous zenagamtide in phase 3 and oral zenagamtide in phase 2."
        )

        return frontierPipelineProfile(
            idSeed: "zenagamtide-amycretin",
            name: "Zenagamtide (Amycretin)",
            slug: "zenagamtide-amycretin",
            pitch: "GLP-1/amylin co-agonist with injectable and oral pipeline intrigue",
            overview: "Zenagamtide, formerly amycretin, is a Novo Nordisk GLP-1/amylin co-agonist program. It is a strong Secret Lab card because it points to a future where obesity drugs may be more diverse than today's GLP-1-only mental model.",
            benefits: ["GLP-1 plus amylin", "Oral/injectable pipeline", "High frontier signal"],
            evidence: 74,
            rank: 6,
            sources: [phase1, pipeline]
        )
    }

    private static func watchlistVK2735() -> Peptide {
        let phase3 = source(
            .clinicalTrials,
            title: "VK2735 for Weight Management Phase 3",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT07104500",
            publishedDate: nil,
            notes: "Phase 3 weight-management program for a GIP/GLP-1 receptor dual agonist."
        )
        let phase2 = source(
            .clinicalTrials,
            title: "VK2735 for Weight Management Phase 2",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT06068946",
            publishedDate: nil,
            notes: "Earlier weight-management study record linked to public phase 2 material."
        )

        return frontierPipelineProfile(
            idSeed: "vk2735",
            name: "VK2735",
            slug: "vk2735",
            pitch: "GIP/GLP-1 dual agonist with phase 3 visibility outside the Novo/Lilly duopoly",
            overview: "VK2735 matters because it gives the PeptideDex a serious challenger story: a dual incretin program with phase 3 records, strong public attention, and a different sponsor lane than the most familiar metabolic brands.",
            benefits: ["Dual incretin", "Phase 3 weight-management record", "High hype score"],
            evidence: 73,
            rank: 7,
            sources: [phase3, phase2]
        )
    }

    private static func watchlistMET097() -> Peptide {
        let phase3 = source(
            .clinicalTrials,
            title: "Efficacy and Safety of MET097 Once-Weekly in People With Overweight or Obesity",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT07311850",
            publishedDate: nil,
            notes: "Phase 3 VESPER-4 record for a once-weekly GLP-1 receptor agonist."
        )
        let pfizerPhase2 = source(
            .sponsor,
            title: "Pfizer Reports Monthly MET-097i Phase 2b Obesity Data",
            publisher: "Pfizer",
            url: "https://www.pfizer.com/news/press-release/press-release-detail/pfizers-ultra-long-acting-injectable-glp-1-ra-shows-robust",
            publishedDate: nil,
            notes: "Company update describing PF-08653944 / MET-097i as an investigational ultra-long-acting injectable GLP-1 receptor agonist."
        )

        return frontierPipelineProfile(
            idSeed: "met-097",
            name: "MET-097",
            slug: "met-097",
            pitch: "Once-weekly GLP-1 program with phase 3 obesity visibility",
            overview: "MET-097 is a Pfizer/Metsera GLP-1 receptor agonist program now visible in phase 3 obesity records. It matters in Secret Lab because it shows the incretin field widening beyond the most familiar GLP-1 brands, while still remaining investigational.",
            benefits: ["GLP-1 pipeline", "Phase 3 obesity record", "Sponsor-backed trial trail"],
            evidence: 72,
            rank: 35,
            sources: [phase3, pfizerPhase2]
        )
    }

    private static func watchlistMET233Combo() -> Peptide {
        let phase1Combo = source(
            .clinicalTrials,
            title: "A Study of MET233 in Combination With MET097 in Individuals With Obesity or Overweight",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT06924320",
            publishedDate: nil,
            notes: "Phase 1 combination record pairing MET233 with MET097 in obesity and overweight populations."
        )
        let met097Phase3 = source(
            .clinicalTrials,
            title: "Efficacy and Safety of MET097 Once-Weekly in People With Overweight or Obesity",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT07311850",
            publishedDate: nil,
            notes: "Phase 3 anchor record for the companion MET097 program."
        )
        let acquisitionContext = source(
            .sponsor,
            title: "Pfizer to Acquire Metsera and its Next-Generation Obesity Portfolio",
            publisher: "Pfizer",
            url: "https://www.pfizer.com/news/press-release/press-release-detail/pfizer-acquire-metsera-and-its-next-generation-obesity",
            publishedDate: nil,
            notes: "Transaction update describing MET-097i and MET-233i combination milestones in Pfizer's obesity pipeline."
        )

        return frontierPipelineProfile(
            idSeed: "met-233-met-097",
            name: "MET-233 + MET-097",
            slug: "met-233-met-097",
            pitch: "Combination metabolic program pairing amylin-pathway and GLP-1 biology",
            overview: "MET-233 + MET-097 is worth tracking because the public record points to combination obesity research rather than another single-pathway GLP-1 story. The app keeps it as early pipeline context because human outcome evidence is still developing.",
            benefits: ["Combination pipeline", "Amylin plus GLP-1 context", "Early human trial record"],
            evidence: 48,
            rank: 36,
            sources: [phase1Combo, met097Phase3, acquisitionContext]
        )
    }

    private static func watchlistPetrelintide() -> Peptide {
        let phase2 = source(
            .clinicalTrials,
            title: "Once-weekly Petrelintide Versus Placebo for Obesity or Overweight With Co-morbidities",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT06662539",
            publishedDate: nil,
            notes: "Phase 2 dose-finding obesity record for Zealand Pharma's long-acting amylin analog."
        )

        return frontierPipelineProfile(
            idSeed: "petrelintide",
            name: "Petrelintide",
            slug: "petrelintide",
            pitch: "Long-acting amylin analog expanding the frontier beyond GLP-1",
            overview: "Petrelintide is a Zealand Pharma amylin-analog program in obesity. It earns a Secret Lab slot because amylin biology is becoming one of the cleanest ways to explain the next wave of metabolic drug discovery.",
            benefits: ["Amylin analog", "Phase 2 obesity record", "GLP-1 alternative thesis"],
            evidence: 62,
            rank: 8,
            sources: [phase2]
        )
    }

    private static func watchlistAZD6234() -> Peptide {
        let phase1 = source(
            .clinicalTrials,
            title: "A Study to Assess AZD6234 After Repeat Dose Administration in Overweight or Obesity",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT06132841",
            publishedDate: nil,
            notes: "Completed phase 1 repeat-dose record for AstraZeneca's AZD6234 program."
        )
        let comboPhase2 = source(
            .clinicalTrials,
            title: "A Weight Loss Study Evaluating AZD9550 and AZD6234 in Combination",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT06862791",
            publishedDate: nil,
            notes: "Phase 2b ASCEND record testing AZD9550 and AZD6234 together in obesity or overweight with comorbidity."
        )
        let contempo = source(
            .clinicalTrials,
            title: "AZD9550 Monotherapy and Combined With AZD6234 in Obesity and Overweight",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT06151964",
            publishedDate: nil,
            notes: "CONTEMPO record studying AZD9550 alone and with AZD6234 in people with or without type 2 diabetes living with obesity or overweight."
        )

        return frontierPipelineProfile(
            idSeed: "azd6234",
            name: "AZD6234",
            slug: "azd6234",
            pitch: "AstraZeneca amylin-pathway obesity candidate now appearing in combination studies",
            overview: "AZD6234 is a useful new Secret Lab card because it helps explain why amylin-pathway programs are becoming a major second lane in obesity research. Public records show both repeat-dose study context and a combination study with AZD9550.",
            benefits: ["Amylin-pathway watch", "Combination obesity study", "AstraZeneca trial trail"],
            evidence: 56,
            rank: 37,
            sources: [phase1, comboPhase2, contempo]
        )
    }

    private static func watchlistSurvodutide() -> Peptide {
        let phase3 = source(
            .clinicalTrials,
            title: "SYNCHRONIZE-MASLD: Survodutide in Obesity or Overweight With NASH",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT06309992",
            publishedDate: nil,
            notes: "Phase 3 NASH/MASLD and weight-related record."
        )
        let obesity = source(
            .clinicalTrials,
            title: "A Study to Test Whether Different Doses of BI 456906 Help People With Overweight or Obesity to Lose Weight",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT04667377",
            publishedDate: nil,
            notes: "Earlier obesity study record for survodutide/BI 456906."
        )

        return frontierPipelineProfile(
            idSeed: "survodutide",
            name: "Survodutide",
            slug: "survodutide",
            pitch: "GLP-1/glucagon pipeline candidate connecting obesity and fatty-liver disease",
            overview: "Survodutide is useful in the app because it shows how the metabolic frontier is branching into liver disease, not just scale-weight reduction. The current app treats it as investigational phase 3 intelligence.",
            benefits: ["GLP-1/glucagon", "MASH/NASH angle", "Phase 3 visibility"],
            evidence: 70,
            rank: 9,
            sources: [phase3, obesity]
        )
    }

    private static func watchlistPemvidutide() -> Peptide {
        let impact = source(
            .clinicalTrials,
            title: "IMPACT TRIAL: Efficacy and Safety of Pemvidutide in Subjects With Nonalcoholic Steatohepatitis",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT05989711",
            publishedDate: nil,
            notes: "Phase 2 NASH/MASH program record."
        )
        let masld = source(
            .clinicalTrials,
            title: "ALT-801 in Diabetic and Non-Diabetic Overweight and Obese Subjects With NAFLD",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT05006885",
            publishedDate: nil,
            notes: "Earlier metabolic-liver study record for pemvidutide/ALT-801."
        )

        return frontierPipelineProfile(
            idSeed: "pemvidutide",
            name: "Pemvidutide",
            slug: "pemvidutide",
            pitch: "GLP-1/glucagon candidate watched for obesity and MASH/liver-fat research",
            overview: "Pemvidutide belongs in Secret Lab because it ties body-composition hype to a more serious MASH and liver-metabolism development story. It is not approved, so dosing and protocol copy stay hidden.",
            benefits: ["MASH/liver frontier", "GLP-1/glucagon", "Phase 2 evidence trail"],
            evidence: 64,
            rank: 10,
            sources: [impact, masld]
        )
    }

    private static func premiumSetmelanotide() -> Peptide {
        let label = source(
            .dailyMed,
            title: "IMCIVREE- setmelanotide solution",
            publisher: "DailyMed",
            url: "https://dailymed.nlm.nih.gov/dailymed/drugInfo.cfm?setid=70c3ccf7-4df0-4c75-ba07-fede9970c8d9",
            publishedDate: nil,
            notes: "Official U.S. labeling for setmelanotide."
        )

        return approvedReferenceProfile(
            idSeed: "setmelanotide",
            name: "Setmelanotide",
            slug: "setmelanotide",
            category: .weightLoss,
            pitch: "Approved melanocortin-pathway therapy for defined rare genetic obesity settings",
            overview: "Setmelanotide is not a general weight-loss peptide. It is a source-backed reference card because it shows a real approved peptide pathway in rare genetic obesity, which helps users separate approved niche use from broader online claims.",
            dose: "Label-guided once-daily subcutaneous dosing with indication- and age-specific titration",
            frequency: "Once daily",
            notes: "Educational label context only. It should not be generalized to ordinary weight management.",
            evidence: 90,
            rank: 35,
            routes: [.subcutaneous],
            sideEffects: "Official labeling includes injection-site reactions, nausea/vomiting, hyperpigmentation, depression/suicidal ideation warnings, and hypersensitivity context.",
            benefits: ["Approved rare-obesity use", "Melanocortin pathway", "Label-backed context"],
            sources: [label]
        )
    }

    private static func premiumPramlintide() -> Peptide {
        let label = source(
            .dailyMed,
            title: "SYMLINPEN- pramlintide acetate injection",
            publisher: "DailyMed",
            url: "https://dailymed.nlm.nih.gov/dailymed/drugInfo.cfm?setid=4aea30ff-eb0d-45c1-b114-3127966328ff",
            publishedDate: nil,
            notes: "Official labeling for pramlintide acetate injection."
        )

        return approvedReferenceProfile(
            idSeed: "pramlintide",
            name: "Pramlintide",
            slug: "pramlintide",
            category: .weightLoss,
            pitch: "Approved amylin analog that anchors the modern amylin-obesity conversation",
            overview: "Pramlintide is useful because it gives users a real, label-backed amylin reference point before they explore newer amylin frontier cards like cagrilintide, petrelintide, and eloralintide.",
            dose: "Label-guided subcutaneous mealtime dosing in diabetes; not a general obesity protocol",
            frequency: "Before selected major meals per label context",
            notes: "Educational label context only. Dosing is diabetes-label context, not Peptide Bible guidance.",
            evidence: 86,
            rank: 36,
            routes: [.subcutaneous],
            sideEffects: "Official labeling includes nausea and serious hypoglycemia risk when used with insulin, plus patient-specific contraindication and titration details.",
            benefits: ["Approved amylin analog", "Diabetes-label context", "Amylin reference card"],
            sources: [label]
        )
    }

    private static func premiumAfamelanotide() -> Peptide {
        let label = source(
            .dailyMed,
            title: "SCENESSE- afamelanotide implant",
            publisher: "DailyMed",
            url: "https://dailymed.nlm.nih.gov/dailymed/drugInfo.cfm?setid=94f53286-11dd-7fbb-e053-2a95a90a7c48",
            publishedDate: nil,
            notes: "Official U.S. labeling for the afamelanotide implant."
        )

        return approvedReferenceProfile(
            idSeed: "afamelanotide",
            name: "Afamelanotide",
            slug: "afamelanotide",
            category: .skinHair,
            pitch: "Approved melanocortin implant for erythropoietic protoporphyria phototoxicity",
            overview: "Afamelanotide is the serious comparator for melanotan-style hype. It belongs in the source-backed library because it shows the regulated melanocortin pathway without implying unapproved tanning use.",
            dose: "16 mg subcutaneous implant administered by a trained professional per label context",
            frequency: "Every 2 months before expected increased light exposure, per label context",
            notes: "Educational label context only; this is not a tanning protocol.",
            evidence: 88,
            rank: 37,
            routes: [.subcutaneous],
            sideEffects: "Official labeling includes implant-site reactions, nausea, headache, oropharyngeal pain, cough, fatigue, dizziness, and skin hyperpigmentation context.",
            benefits: ["Approved phototoxicity use", "Melanocortin comparator", "Label-backed context"],
            sources: [label]
        )
    }

    private static func frontierPipelineProfile(
        idSeed: String,
        name: String,
        slug: String,
        pitch: String,
        overview: String,
        benefits: [String],
        evidence: Int,
        rank: Int,
        sources: [PeptideSource]
    ) -> Peptide {
        Peptide(
            id: stableID(idSeed),
            name: name,
            slug: slug,
            category: .weightLoss,
            overview: overview,
            elevatorPitch: pitch,
            evidenceScore: evidence,
            popularityRank: rank,
            trendDirection: .up,
            history: "Added from the curated frontier review as a source-backed pipeline card. It should be read as research intelligence, not an approved treatment or user protocol.",
            sideEffects: nil,
            isSecret: true,
            isFree: false,
            imageURL: nil,
            benefits: benefits,
            administrationRoutes: [.subcutaneous],
            evidenceBand: evidence >= 70 ? .lateStageClinical : .midStageClinical,
            developmentStage: evidence >= 70 ? .phase3 : .phase2,
            verificationStatus: .partiallyVerified,
            sourcePacket: sources,
            historySources: sources,
            lastVerifiedAt: seededAt,
            popularitySignal: "Curated Secret Lab pick: high interest, public development trail, still investigational.",
            createdAt: seededAt,
            updatedAt: seededAt
        )
    }

    private static func approvedReferenceProfile(
        idSeed: String,
        name: String,
        slug: String,
        category: PeptideCategory,
        pitch: String,
        overview: String,
        dose: String,
        frequency: String,
        notes: String,
        evidence: Int,
        rank: Int,
        routes: [AdministrationRoute],
        sideEffects: String,
        benefits: [String],
        sources: [PeptideSource]
    ) -> Peptide {
        Peptide(
            id: stableID(idSeed),
            name: name,
            slug: slug,
            category: category,
            overview: overview,
            elevatorPitch: pitch,
            dosage: DosageInfo(
                typicalDose: dose,
                frequency: frequency,
                cycleLength: "See current official label",
                notes: notes
            ),
            evidenceScore: evidence,
            popularityRank: rank,
            trendDirection: .stable,
            history: "Reference card with linked sources added from the curated database pack to anchor nearby hype with official-label context.",
            sideEffects: sideEffects,
            isSecret: false,
            isFree: false,
            imageURL: nil,
            benefits: benefits,
            administrationRoutes: routes,
            evidenceBand: .approvedHumanUse,
            developmentStage: .approved,
            verificationStatus: .verified,
            sourcePacket: sources,
            dosageSources: sources,
            safetySources: sources,
            historySources: sources,
            lastVerifiedAt: seededAt,
            popularitySignal: "Approved/source-backed reference point used to keep the library grounded while users explore frontier cards.",
            createdAt: seededAt,
            updatedAt: seededAt
        )
    }

    private static func blockedMelanotanII() -> Peptide {
        let fda = source(
            .fda,
            title: "Notice of Opportunity for Hearing (NOOH) Manookian, Edward 8/5/16",
            publisher: "FDA",
            url: "https://www.fda.gov/regulatory-information/electronic-reading-room/notice-opportunity-hearing-nooh-manookian-edward-8516",
            publishedDate: date("2016-08-05"),
            notes: "FDA states Melanotan II was marketed as an unapproved new drug in the U.S."
        )

        return Peptide(
            id: stableID("melanotan-ii"),
            name: "Melanotan II",
            slug: "melanotan-ii",
            category: .skinHair,
            overview: "Melanotan II remains in the library only as a regulatory-caution entry. The app does not treat it as a standard premium protocol because FDA enforcement materials describe it as an unapproved new drug that was marketed illegally in the U.S.",
            elevatorPitch: "Blocked caution entry tied to FDA enforcement rather than normal premium guidance",
            evidenceScore: 12,
            popularityRank: 12,
            trendDirection: .stable,
            history: "Melanotan II is often discussed online for pigmentation and libido effects, but the app’s current stance is shaped by FDA enforcement history rather than protocol culture.",
            isSecret: false,
            isFree: false,
            imageURL: nil,
            benefits: ["Regulatory caution", "Enforcement history", "Unsafe to treat as routine guidance"],
            administrationRoutes: [.subcutaneous],
            evidenceBand: .unclear,
            developmentStage: .experimental,
            verificationStatus: .blocked,
            sourcePacket: [fda],
            historySources: [fda],
            lastVerifiedAt: seededAt,
            popularitySignal: "The name still appears in public discussion, but the app flags it through FDA enforcement rather than treating it as a trustworthy clinical trend.",
            createdAt: seededAt,
            updatedAt: seededAt
        )
    }

    private static func watchlistElamipretide() -> Peptide {
        let phase3 = source(
            .clinicalTrials,
            title: "ReNEW:Phase 3 Study of Efficacy, Safety & Pharmacokinetics of Subcutaneous Injections of Elamipretide in Subjects With Dry Age-Related Macular Degeneration (Dry AMD)",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT06373731",
            publishedDate: nil,
            notes: "Current phase 3 program record for elamipretide in dry AMD."
        )
        let trial = source(
            .pubmed,
            title: "Novel Mitochondria-Targeting Peptide in Heart Failure Treatment: A Randomized, Placebo-Controlled Trial of Elamipretide",
            publisher: "PubMed",
            url: "https://pubmed.ncbi.nlm.nih.gov/29217757/",
            publishedDate: nil,
            notes: "Human randomized trial showing the compound has real translational history beyond preclinical hype."
        )

        return Peptide(
            id: stableID("ss-31-elamipretide"),
            name: "SS-31 (Elamipretide)",
            slug: "ss-31-elamipretide",
            category: .longevity,
            overview: "Elamipretide is a mitochondria-targeting peptide with an unusually real clinical-development trail for this corner of the catalog. The app now treats it as a source-backed watchlist program, while avoiding generic dosing or safety summaries because those vary across indications and protocols.",
            elevatorPitch: "Mitochondrial clinical program with real phase progression, kept as a sourced watchlist entry",
            evidenceScore: 68,
            popularityRank: 18,
            trendDirection: .up,
            history: "Elamipretide has been studied across mitochondrial and ophthalmic programs, with randomized human work and a current phase 3 dry-AMD record keeping it relevant as a translational watch item rather than a finished therapy.",
            isSecret: false,
            isFree: false,
            imageURL: nil,
            benefits: ["Clinical-development watch", "Mitochondrial research", "Phase 3 visibility"],
            administrationRoutes: [.subcutaneous],
            evidenceBand: .lateStageClinical,
            developmentStage: .phase3,
            verificationStatus: .partiallyVerified,
            sourcePacket: [phase3, trial],
            historySources: [phase3, trial],
            lastVerifiedAt: seededAt,
            popularitySignal: "Elamipretide keeps showing up because it has active late-stage development and an unusually visible mitochondrial program history.",
            createdAt: seededAt,
            updatedAt: seededAt
        )
    }

    private static func watchlistKisspeptin() -> Peptide {
        let clinicalRecord = source(
            .clinicalTrials,
            title: "Reproductive Hormones During Sustained Administration of Kisspeptin",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT02081924",
            publishedDate: nil,
            notes: "Public human study record showing sustained-administration endocrine research."
        )
        let humanStudy = source(
            .pubmed,
            title: "Intranasal kisspeptin administration rapidly stimulates gonadotropin release in humans",
            publisher: "PubMed",
            url: "https://pubmed.ncbi.nlm.nih.gov/40215751/",
            publishedDate: date("2025-04-23"),
            notes: "Recent human study supporting translational fertility and reproductive-endocrine relevance."
        )

        return Peptide(
            id: stableID("kisspeptin"),
            name: "Kisspeptin",
            slug: "kisspeptin",
            category: .sexualHealth,
            overview: "Kisspeptin is a real translational reproductive-endocrine signal, not just a forum curiosity. The app now keeps it as a partially verified human-study watchlist entry, while withholding generic dosing and safety summaries because administration methods and use cases are still study-specific.",
            elevatorPitch: "Human-study reproductive peptide with real endocrine translation potential",
            evidenceScore: 58,
            popularityRank: 22,
            trendDirection: .up,
            history: "Kisspeptin research moved from endocrine physiology into human interventional studies focused on gonadotropin release, fertility signaling, and reproductive-disorder applications.",
            isSecret: false,
            isFree: false,
            imageURL: nil,
            benefits: ["Fertility research", "Endocrine signaling", "Human study data"],
            administrationRoutes: [.nasal, .intravenous],
            evidenceBand: .earlyStageClinical,
            developmentStage: .phase1,
            verificationStatus: .partiallyVerified,
            sourcePacket: [clinicalRecord, humanStudy],
            historySources: [clinicalRecord, humanStudy],
            lastVerifiedAt: seededAt,
            popularitySignal: "Kisspeptin stays relevant because recent human data keeps reinforcing it as a serious reproductive-endocrine research program.",
            createdAt: seededAt,
            updatedAt: seededAt
        )
    }

    private static func watchlistBrenipatide() -> Peptide {
        let alcoholTrial = source(
            .clinicalTrials,
            title: "A Study of Brenipatide in Participants With Moderate-to-Severe Alcohol Use Disorder (RENEW-ALC-1)",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT07219966",
            publishedDate: nil,
            notes: "Phase 3 alcohol-use-disorder trial record."
        )
        let bipolarTrial = source(
            .clinicalTrials,
            title: "A Study of Brenipatide in Adult Participants With Bipolar Disorder (RENEW-Bipolar-1)",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT07286175",
            publishedDate: nil,
            notes: "Neuroscience-oriented clinical-development signal."
        )
        let lillyPipeline = source(
            .sponsor,
            title: "Lilly Q4 2025 earnings presentation: select Brenipatide trials",
            publisher: "Eli Lilly and Company",
            url: "https://investor.lilly.com/static-files/45a92498-43d0-4e2d-a4e6-a9131841cfd6",
            publishedDate: date("2026-02-05"),
            notes: "Sponsor presentation lists alcohol-use, tobacco-use, bipolar, and asthma trials."
        )

        return Peptide(
            id: stableID("brenipatide"),
            name: "Brenipatide",
            slug: "brenipatide",
            category: .moodAnxiety,
            overview: "Brenipatide is a Lilly dual incretin watchlist program drawing attention because public trial records point beyond weight loss into alcohol-use disorder, smoking relapse prevention, bipolar disorder, and asthma. The app treats it as frontier neuroscience/metabolic intelligence, not an available peptide or user routine.",
            elevatorPitch: "Lilly frontier incretin program being watched for addiction, mood, and metabolic crossover",
            evidenceScore: 61,
            popularityRank: 14,
            trendDirection: .up,
            history: "Brenipatide moved from obscure pipeline chatter into credible Secret Lab territory because multiple public trial records and Lilly materials now anchor the name. It is still investigational and should not be presented as available treatment.",
            isSecret: true,
            isFree: false,
            imageURL: nil,
            benefits: ["Addiction research", "Mood-disorder watch", "Monthly-incretin hype"],
            administrationRoutes: [],
            evidenceBand: .midStageClinical,
            developmentStage: .phase3,
            verificationStatus: .partiallyVerified,
            sourcePacket: [alcoholTrial, bipolarTrial, lillyPipeline],
            historySources: [alcoholTrial, bipolarTrial, lillyPipeline],
            lastVerifiedAt: seededAt,
            popularitySignal: "Rising because GLP/GIP biology is being tested in reward, mood, and respiratory indications rather than only weight loss.",
            createdAt: seededAt,
            updatedAt: seededAt
        )
    }

    private static func watchlistEloralintide() -> Peptide {
        let lillyPipeline = source(
            .sponsor,
            title: "Lilly Q4 2025 earnings presentation: Select Trials - Eloralintide",
            publisher: "Eli Lilly and Company",
            url: "https://investor.lilly.com/static-files/45a92498-43d0-4e2d-a4e6-a9131841cfd6",
            publishedDate: date("2026-02-05"),
            notes: "Sponsor presentation lists phase 3 and phase 2 obesity trial records."
        )
        let phase3 = source(
            .clinicalTrials,
            title: "A Study of Eloralintide in Participants With Obesity or Overweight, and Type 2 Diabetes (ENLIGHTEN-2)",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT07282600",
            publishedDate: nil,
            notes: "Phase 3 obesity/type 2 diabetes trial record named in the Lilly pipeline summary."
        )

        return Peptide(
            id: stableID("eloralintide"),
            name: "Eloralintide",
            slug: "eloralintide",
            category: .weightLoss,
            overview: "Eloralintide is a next-wave amylin-pathway obesity watchlist candidate. It earns a higher Secret Lab credibility score because sponsor materials and public trial identifiers point to phase 3 development, while approval and real-world safety remain unproven.",
            elevatorPitch: "Late-stage amylin-pathway obesity program with credible sponsor-visible momentum",
            evidenceScore: 64,
            popularityRank: 18,
            trendDirection: .up,
            history: "Eloralintide moved into the app’s higher-credibility frontier tier because the public development trail is stronger than community rumor. Peptide Bible still hides dosing because this is investigational trial context, not a user routine.",
            isSecret: true,
            isFree: false,
            imageURL: nil,
            benefits: ["Amylin frontier", "Obesity pipeline", "Phase 3 visibility"],
            administrationRoutes: [],
            evidenceBand: .lateStageClinical,
            developmentStage: .phase3,
            verificationStatus: .partiallyVerified,
            sourcePacket: [lillyPipeline, phase3],
            historySources: [lillyPipeline, phase3],
            lastVerifiedAt: seededAt,
            popularitySignal: "Rising because amylin-based obesity drugs are becoming one of the clearest next-wave metabolic themes.",
            createdAt: seededAt,
            updatedAt: seededAt
        )
    }

    private static func watchlistMazdutide() -> Peptide {
        let alcoholTrial = source(
            .clinicalTrials,
            title: "A Study to Evaluate Mazdutide Compared With Placebo in Participants With Alcohol Use Disorder",
            publisher: "ClinicalTrials.gov",
            url: "https://clinicaltrials.gov/study/NCT06817356",
            publishedDate: nil,
            notes: "Public record showing incretin crossover into alcohol-use-disorder research."
        )
        let lillyPipeline = source(
            .sponsor,
            title: "Lilly Q4 2025 earnings presentation: early phase neuroscience table",
            publisher: "Eli Lilly and Company",
            url: "https://investor.lilly.com/static-files/45a92498-43d0-4e2d-a4e6-a9131841cfd6",
            publishedDate: date("2026-02-05"),
            notes: "Sponsor presentation lists Mazdutide in alcohol-use-disorder development."
        )

        return Peptide(
            id: stableID("mazdutide"),
            name: "Mazdutide",
            slug: "mazdutide",
            category: .weightLoss,
            overview: "Mazdutide is a GLP-1/glucagon-pathway watchlist name that now matters beyond basic weight-loss chatter because public records also connect it to alcohol-use-disorder research. The app keeps it as frontier context rather than an approved peptide profile.",
            elevatorPitch: "Metabolic frontier candidate crossing into addiction-research attention",
            evidenceScore: 52,
            popularityRank: 21,
            trendDirection: .up,
            history: "Mazdutide is tracked as part of the broader incretin expansion story: metabolic mechanisms are increasingly being tested in reward, liver, and addiction-adjacent indications.",
            isSecret: true,
            isFree: false,
            imageURL: nil,
            benefits: ["Metabolic pipeline", "Addiction-research crossover", "Frontier watch"],
            administrationRoutes: [],
            evidenceBand: .midStageClinical,
            developmentStage: .phase2,
            verificationStatus: .partiallyVerified,
            sourcePacket: [alcoholTrial, lillyPipeline],
            historySources: [alcoholTrial, lillyPipeline],
            lastVerifiedAt: seededAt,
            popularitySignal: "Included because incretin drugs are expanding into addiction and reward-circuit research, not just body-weight endpoints.",
            createdAt: seededAt,
            updatedAt: seededAt
        )
    }

    private static func premium(
        _ name: String,
        _ category: PeptideCategory,
        pitch: String,
        evidence: Int,
        rank: Int,
        trend: TrendDirection,
        benefits: [String]
    ) -> Peptide {
        let profileSlug = slug(for: name)
        return Peptide(
            id: stableID(profileSlug),
            name: name,
            slug: profileSlug,
            category: category,
            overview: "\(name) is included in the premium library as a draft research profile. The current shipped build keeps only the high-level overview visible until stronger sources are reviewed and verified.",
            elevatorPitch: pitch,
            evidenceScore: evidence,
            popularityRank: rank,
            trendDirection: trend,
            isSecret: false,
            isFree: false,
            imageURL: nil,
            benefits: benefits,
            administrationRoutes: [],
            evidenceBand: .unclear,
            developmentStage: .unclear,
            verificationStatus: .draft,
            lastVerifiedAt: nil,
            popularitySignal: "Editorial watchlist ranking pending source-backed refresh.",
            createdAt: seededAt,
            updatedAt: seededAt
        )
    }

    private static func watchlistProfile(name: String, index: Int) -> Peptide {
        let rank = featuredFree.count + premiumRealProfiles.count + index + 1
        return Peptide(
            id: watchlistID(index),
            name: name,
            slug: slug(for: name),
            category: watchlistCategory(for: name),
            overview: "\(name) is listed as a discovery watchlist entry. Reviewed sources have not been attached yet, so the app does not show dosing, route, or safety guidance for this record.",
            elevatorPitch: "Watchlist entry pending source verification",
            evidenceScore: 0,
            popularityRank: rank,
            trendDirection: .stable,
            history: nil,
            sideEffects: nil,
            isSecret: true,
            isFree: false,
            imageURL: nil,
            benefits: ["Verification pending"],
            administrationRoutes: [],
            evidenceBand: .unclear,
            developmentStage: .unclear,
            verificationStatus: .draft,
            sourcePacket: [],
            lastVerifiedAt: nil,
            popularitySignal: "Watchlist entry only. Ranking is not a social-trend claim until source and trend ingestion are live.",
            createdAt: seededAt,
            updatedAt: seededAt
        )
    }

    private static func slug(for name: String) -> String {
        name
            .lowercased()
            .replacingOccurrences(of: " + ", with: "-", options: .regularExpression)
            .replacingOccurrences(of: " ", with: "-")
            .replacingOccurrences(of: "/", with: "-")
            .replacingOccurrences(of: "(", with: "")
            .replacingOccurrences(of: ")", with: "")
            .replacingOccurrences(of: ",", with: "")
    }

    private static func watchlistID(_ index: Int) -> UUID {
        UUID(uuidString: String(format: "90000000-0000-0000-0000-%012d", index + 1))!
    }

    private static func watchlistCategory(for name: String) -> PeptideCategory {
        let lower = name.lowercased()
        if lower.contains("glp") || lower.contains("amylin") || lower.contains("glucagon") ||
            lower.contains("insulin") || lower.contains("semaglutide") || lower.contains("tirzepatide") ||
            lower.contains("retatrutide") || lower.contains("cagri") || lower.contains("petrelintide") ||
            lower.contains("mazdutide") || lower.contains("pemvidutide") || lower.contains("survodutide") ||
            lower.contains("vk2735") || lower.contains("liraglutide") {
            return .weightLoss
        }
        if lower.contains("ghrp") || lower.contains("cjc") || lower.contains("ipamorelin") ||
            lower.contains("hexarelin") || lower.contains("igf") || lower.contains("follistatin") ||
            lower.contains("myostatin") || lower.contains("mgf") || lower.contains("tesamorelin") ||
            lower.contains("sermorelin") {
            return .muscleGrowth
        }
        if lower.contains("selank") || lower.contains("semax") || lower.contains("dihexa") ||
            lower.contains("cerebrolysin") || lower.contains("noopept") || lower.contains("davunetide") ||
            lower.contains("nap") || lower.contains("p21") || lower.contains("vip") ||
            lower.contains("pacap") || lower.contains("galanin") {
            return .cognitive
        }
        if lower.contains("dsip") || lower.contains("sleep") {
            return .sleep
        }
        if lower.contains("kisspeptin") || lower.contains("bremelanotide") || lower.contains("pt-141") ||
            lower.contains("gonadorelin") || lower.contains("leup") || lower.contains("triptorelin") ||
            lower.contains("goserelin") || lower.contains("histrelin") {
            return .sexualHealth
        }
        if lower.contains("ghk") || lower.contains("matrixyl") || lower.contains("palmitoyl") ||
            lower.contains("copper") || lower.contains("melanotan") || lower.contains("afamelanotide") {
            return .skinHair
        }
        if lower.contains("thym") || lower.contains("ll-37") || lower.contains("kpv") ||
            lower.contains("tuftsin") || lower.contains("enfuvirtide") {
            return .immune
        }
        if lower.contains("epital") || lower.contains("mots") || lower.contains("humanin") ||
            lower.contains("elamipretide") || lower.contains("ss-31") || lower.contains("foxo") {
            return .longevity
        }
        return .experimental
    }

    private static let seededAt = dateTime("2026-04-21T09:00:00Z")

    private static func source(
        _ type: SourceType,
        title: String,
        publisher: String,
        url: String,
        publishedDate: Date?,
        notes: String?
    ) -> PeptideSource {
        PeptideSource(
            sourceType: type,
            title: title,
            publisher: publisher,
            url: url,
            publishedDate: publishedDate,
            retrievedDate: seededAt,
            notes: notes
        )
    }

    private static func date(_ value: String) -> Date {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .iso8601)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: value)!
    }

    private static func dateTime(_ value: String) -> Date {
        ISO8601DateFormatter().date(from: value)!
    }
}
