import Foundation

// MARK: - Peptide Catalog
// Bundled seed dataset for the encyclopedia. Only source-backed fields should ship as visible content.

enum PeptideCatalog {
    static var shippedCount: Int { build().count }

    static func build() -> [Peptide] {
        featuredFree + premiumRealProfiles + watchlistProfiles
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
            benefits: ["Experimental tissue repair interest", "Gastrointestinal healing research", "High public curiosity"],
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
            benefits: ["Dermatology interest", "Wound-healing research", "Fibrosis and inflammation studies"],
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
            administrationRoutes: [],
            evidenceBand: .approvedHumanUse,
            developmentStage: .approved,
            verificationStatus: .verified,
            sourcePacket: [
                source(
                    .dailyMed,
                    title: "Wegovy- semaglutide injection, solution",
                    publisher: "DailyMed",
                    url: "https://dailymed.nlm.nih.gov/dailymed/getFile.cfm?setid=17306d4f-9d4a-4b54-9ec8-bf46c11cbb6f&type=pdf",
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
            ],
            dosageSources: [
                source(
                    .dailyMed,
                    title: "Wegovy- semaglutide injection, solution",
                    publisher: "DailyMed",
                    url: "https://dailymed.nlm.nih.gov/dailymed/getFile.cfm?setid=17306d4f-9d4a-4b54-9ec8-bf46c11cbb6f&type=pdf",
                    publishedDate: date("2026-02-10"),
                    notes: "Used for labeled weekly titration and maintenance framing."
                ),
            ],
            safetySources: [
                source(
                    .dailyMed,
                    title: "Wegovy- semaglutide injection, solution",
                    publisher: "DailyMed",
                    url: "https://dailymed.nlm.nih.gov/dailymed/getFile.cfm?setid=17306d4f-9d4a-4b54-9ec8-bf46c11cbb6f&type=pdf",
                    publishedDate: date("2026-02-10"),
                    notes: "Used for common adverse reactions and labeling warnings."
                ),
            ],
            historySources: [
                source(
                    .dailyMed,
                    title: "Wegovy- semaglutide injection, solution",
                    publisher: "DailyMed",
                    url: "https://dailymed.nlm.nih.gov/dailymed/getFile.cfm?setid=17306d4f-9d4a-4b54-9ec8-bf46c11cbb6f&type=pdf",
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
        premium("TB-500", .recovery, pitch: "Experimental tissue-repair peptide in sports and recovery discussions", evidence: 40, rank: 4, trend: .stable, benefits: ["Repair interest", "Recovery discussions", "Experimental use"]),
        premium("Epithalon", .longevity, pitch: "Longevity-oriented peptide discussed mainly in early or non-mainstream evidence contexts", evidence: 33, rank: 5, trend: .up, benefits: ["Longevity interest", "Aging discussions", "Experimental use"]),
        premium("CJC-1295", .muscleGrowth, pitch: "Growth-hormone-axis peptide tracked for physique and recovery communities", evidence: 39, rank: 6, trend: .stable, benefits: ["GH-axis interest", "Body composition", "Experimental use"]),
        premium("Ipamorelin", .muscleGrowth, pitch: "Commonly discussed GH secretagogue in physique and recovery circles", evidence: 39, rank: 7, trend: .up, benefits: ["GH-axis interest", "Body composition", "Experimental use"]),
        premiumBremelanotide(),
        premium("Selank", .moodAnxiety, pitch: "Nootropic/anxiolytic peptide with mixed accessibility and evidence questions", evidence: 28, rank: 9, trend: .stable, benefits: ["Calm-focus interest", "Nootropic interest", "Experimental use"]),
        premium("Semax", .cognitive, pitch: "Cognitive-focused peptide tracked mostly through non-mainstream experimental literature", evidence: 29, rank: 10, trend: .up, benefits: ["Cognitive interest", "Neuroprotection discussions", "Experimental use"]),
        premium("DSIP", .sleep, pitch: "Sleep-oriented peptide with longstanding curiosity but limited modern source-backed clarity", evidence: 20, rank: 11, trend: .stable, benefits: ["Sleep interest", "Historical curiosity", "Experimental use"]),
        blockedMelanotanII(),
        premium("AOD-9604", .weightLoss, pitch: "Metabolic peptide discussed as a fat-loss candidate with mixed evidence depth", evidence: 31, rank: 13, trend: .stable, benefits: ["Metabolic interest", "Fat-loss discussion", "Experimental use"]),
        premium("KPV", .immune, pitch: "Anti-inflammatory tripeptide tracked for gut and skin discussions", evidence: 27, rank: 14, trend: .up, benefits: ["Anti-inflammatory interest", "Gut research", "Experimental use"]),
        premium("Thymosin Alpha-1", .immune, pitch: "Immune-focused peptide with a more established international evidence history than most of the catalog", evidence: 72, rank: 15, trend: .stable, benefits: ["Immune modulation", "Human-use context", "Research breadth"]),
        premium("MOTS-c", .longevity, pitch: "Mitochondrial peptide drawing continued metabolic and longevity attention", evidence: 35, rank: 16, trend: .up, benefits: ["Metabolic interest", "Longevity interest", "Experimental use"]),
        premium("Humanin", .longevity, pitch: "Mitochondrial survival peptide tracked for aging and neuroprotection research", evidence: 30, rank: 17, trend: .stable, benefits: ["Longevity interest", "Neuroprotection research", "Experimental use"]),
        watchlistElamipretide(),
        premium("Dihexa", .cognitive, pitch: "Highly discussed cognitive peptide with limited trustworthy human data", evidence: 18, rank: 19, trend: .up, benefits: ["Cognitive curiosity", "High hype", "Experimental use"]),
        premium("PE-22-28", .moodAnxiety, pitch: "Early antidepressant-oriented peptide still best treated as a watch item", evidence: 17, rank: 20, trend: .up, benefits: ["Mood research", "Early-stage interest", "Experimental use"]),
        premium("Cerebrolysin", .cognitive, pitch: "Neuro-focused peptide mixture with broad discussion and uneven evidence interpretation", evidence: 54, rank: 21, trend: .stable, benefits: ["Neurology interest", "Human-use context", "Mechanism complexity"]),
        watchlistKisspeptin(),
        premium("Follistatin", .muscleGrowth, pitch: "Myostatin-pathway peptide that attracts outsized attention relative to accessible evidence", evidence: 26, rank: 23, trend: .up, benefits: ["Myostatin interest", "Muscle-growth hype", "Experimental use"]),
        premium("MGF", .muscleGrowth, pitch: "IGF-related growth factor variant tracked in hypertrophy discussions", evidence: 25, rank: 24, trend: .stable, benefits: ["Muscle-growth interest", "Recovery research", "Experimental use"]),
        premium("GHRP-6", .muscleGrowth, pitch: "Older GH secretagogue still widely discussed in physique circles", evidence: 34, rank: 25, trend: .stable, benefits: ["GH-axis interest", "Physique community use", "Experimental use"]),
        premium("Hexarelin", .muscleGrowth, pitch: "Potent GH secretagogue with niche ongoing interest", evidence: 33, rank: 26, trend: .stable, benefits: ["GH-axis interest", "Experimental use", "Cardio-research interest"]),
        premiumTesamorelin(),
        premium("Thymosin Beta-4 (full)", .recovery, pitch: "Parent molecule to TB-500 with continuing repair and regeneration interest", evidence: 41, rank: 28, trend: .stable, benefits: ["Repair interest", "Regeneration research", "Experimental use"]),
        premium("5-Amino-1MQ", .weightLoss, pitch: "Metabolic small-molecule candidate often discussed alongside peptides in body-composition communities", evidence: 19, rank: 29, trend: .up, benefits: ["Metabolic interest", "Body composition", "Experimental use"]),
        premium("Sermorelin", .muscleGrowth, pitch: "Growth-hormone-axis peptide with more established clinical history than newer secretagogues", evidence: 58, rank: 30, trend: .stable, benefits: ["GH-axis interest", "Human-use context", "Recovery discussions"]),
        premium("Ipamorelin + CJC-1295 Stack", .muscleGrowth, pitch: "Combination stack popular in community protocol discussions but not a verified medical standard", evidence: 24, rank: 31, trend: .up, benefits: ["Combination interest", "Community protocol watch", "Experimental use"]),
        premiumLiraglutide(),
        premiumTirzepatide(),
        premium("LL-37", .immune, pitch: "Host-defense peptide with broad interest and a still-evolving clinical picture", evidence: 42, rank: 34, trend: .stable, benefits: ["Antimicrobial interest", "Wound-healing research", "Experimental use"]),
    ]

    // Searchable breadth layer. These records are deliberately marked as
    // draft/watchlist entries: no dose, no route, no safety claims, and no
    // evidence score is shown in the UI until a source packet is reviewed.
    private static let watchlistNames: [String] = [
        "Retatrutide", "Survodutide", "Petrelintide", "Eloralintide", "Cagrilintide",
        "CagriSema", "MariTide", "Pemvidutide", "Mazdutide", "Cotadutide",
        "Danuglipron", "Orforglipron", "VK2735", "Brenipatide", "Pramlintide",
        "Avexitide", "Glepaglutide", "Teduglutide", "Apraglutide", "Dasiglucagon",
        "Glucagon", "Oxyntomodulin", "Exenatide", "Dulaglutide", "Exenatide ER",
        "Insulin lispro", "Insulin aspart", "Insulin glulisine", "Insulin degludec", "Insulin glargine",
        "Insulin detemir", "Pramlintide acetate", "Glucagon-like peptide 1", "GLP-2", "GIP",
        "Amylin", "Leptin", "Metreleptin", "Setmelanotide", "Melanotan I",
        "Afamelanotide", "Melanotan II", "Bremelanotide", "PT-141", "MT-II",
        "Tesamorelin", "Sermorelin", "CJC-1295 DAC", "CJC-1295 no DAC", "Ipamorelin",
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
        "Leuprorelin", "Enfuvirtide", "T20", "Liraglutide", "Tirzepatide",
        "Semaglutide oral", "Semaglutide Cagri combo", "Albiglutide", "Lixisenatide", "Efpeglenatide",
        "BPC-157 acetate", "TB-500 fragment", "Thymosin beta-4", "Thymosin alpha-1", "Thymulin",
        "KPV", "LL-37 fragment", "Thymogen", "Tuftsin", "Selank",
        "Semax", "NA-Semax", "NA-Selank", "DSIP", "Delta sleep-inducing peptide",
        "Epitalon", "Epithalamin", "MOTS-c", "Humanin", "SHLP2",
        "SS-31", "Elamipretide", "FOXO4-DRI", "GHK", "GHK-Cu",
        "Matrixyl", "Palmitoyl pentapeptide-4", "Palmitoyl tripeptide-1", "Palmitoyl tetrapeptide-7", "Copper peptide",
        "AOD-9604", "Fragment 176-191", "HGH fragment", "Myo-inositol peptide", "Adipotide",
        "Dihexa", "PE-22-28", "Pinealon", "Cerebrolysin", "Noopept",
        "NAP peptide", "Davunetide", "Selank amidate", "Semax amidate", "P21",
        "Dermorphin", "Deltorphin", "Endorphin", "Enkephalin", "Substance P",
        "Neuropeptide Y", "VIP", "PACAP", "CGRP", "Galanin",
        "Follistatin 344", "Follistatin 315", "ACE-031", "Myostatin propeptide", "MGF",
        "IGF-1 LR3", "IGF-1 DES", "Mechano growth factor", "PEG-MGF", "CJC/Ipamorelin stack",
        "LL-37 topical", "Pentosan polysulfate", "Epitalon blend", "Kisspeptin analog", "Amylin analog"
    ]

    private static var watchlistProfiles: [Peptide] {
        let existingSlugs = Set((featuredFree + premiumRealProfiles).map(\.slug))
        return watchlistNames.enumerated().compactMap { index, name in
            guard !existingSlugs.contains(slug(for: name)) else { return nil }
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
            id: UUID(),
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
            administrationRoutes: [],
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
            id: UUID(),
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
            id: UUID(),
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
            id: UUID(),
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
            id: UUID(),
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
            id: UUID(),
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
            id: UUID(),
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
            benefits: ["Fertility research", "Endocrine signaling", "Human study interest"],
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

    private static func premium(
        _ name: String,
        _ category: PeptideCategory,
        pitch: String,
        evidence: Int,
        rank: Int,
        trend: TrendDirection,
        benefits: [String]
    ) -> Peptide {
        Peptide(
            id: UUID(),
            name: name,
            slug: name
                .lowercased()
                .replacingOccurrences(of: " + ", with: "-", options: .regularExpression)
                .replacingOccurrences(of: " ", with: "-")
                .replacingOccurrences(of: "(", with: "")
                .replacingOccurrences(of: ")", with: "")
                .replacingOccurrences(of: ",", with: ""),
            category: category,
            overview: "\(name) is included in the premium library as a draft research profile. The current shipped build keeps only the high-level overview visible until a full source packet is reviewed and verified.",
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
            overview: "\(name) is listed as a discovery watchlist entry. A reviewed source packet has not been attached yet, so the app does not show dosing, route, or safety guidance for this record.",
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
