import Foundation

enum ArticleCatalog {
    static func build() -> [Article] {
        let frontierDisclaimer = "Frontier Lab is educational only. Credibility and hype scores are editorial summaries, not medical advice or proof of efficacy."

        return [
            Article(
                id: UUID(uuidString: "a5c57f9d-cb96-4f43-bb08-f4abce100001")!,
                peptideID: UUID(uuidString: "33333333-3333-3333-3333-333333333333"),
                title: "Semaglutide remains the approved benchmark in the library",
                body: "Semaglutide stays at the center of the metabolic category because it combines approved human use with large obesity-program evidence. In the app, it now serves as the reference point for newer incretin programs rather than as a hype-driven trend card.",
                sourceURL: "https://clinicaltrials.gov/study/NCT03548935",
                publishedAt: ISO8601DateFormatter().date(from: "2026-04-18T09:00:00Z")!,
                category: .research
            ),
            Article(
                id: UUID(uuidString: "a5c57f9d-cb96-4f43-bb08-f4abce100002")!,
                peptideID: nil,
                title: "Retatrutide watch: late-stage obesity program stays one of the biggest pipeline stories",
                body: "Retatrutide remains a premium watchlist item because Eli Lilly's late-stage obesity work keeps it highly visible in the incretin pipeline. The Secret Lab framing now points readers to the actual trial record instead of implying insider-only information.",
                sourceURL: "https://clinicaltrials.gov/study/NCT07232719",
                publishedAt: ISO8601DateFormatter().date(from: "2026-04-17T11:30:00Z")!,
                category: .secretLab,
                frontierTier: .verifiedFrontier,
                truthSignal: .partiallyVerified,
                credibilityScore: 92,
                hypeScore: 95,
                disclaimer: frontierDisclaimer
            ),
            Article(
                id: UUID(uuidString: "a5c57f9d-cb96-4f43-bb08-f4abce100003")!,
                peptideID: nil,
                title: "Survodutide stays on the watchlist as a differentiated obesity contender",
                body: "Survodutide belongs on the watchlist because it remains in active obesity development with a visible public trial record. The value here is not a secret protocol but a clearer understanding of why the program keeps drawing attention.",
                sourceURL: "https://clinicaltrials.gov/study/NCT06066515",
                publishedAt: ISO8601DateFormatter().date(from: "2026-04-16T08:15:00Z")!,
                category: .secretLab,
                frontierTier: .speculativeFrontier,
                truthSignal: .partiallyVerified,
                credibilityScore: 79,
                hypeScore: 84,
                disclaimer: frontierDisclaimer
            ),
            Article(
                id: UUID(uuidString: "a5c57f9d-cb96-4f43-bb08-f4abce100004")!,
                peptideID: nil,
                title: "VK2735 is no longer just an early curiosity",
                body: "VK2735 remains notable because the program has moved into a visible phase 3 weight-management record. That makes it a better Secret Lab candidate than generic 'next big thing' copy because the supporting public evidence is concrete.",
                sourceURL: "https://clinicaltrials.gov/study/NCT07104500",
                publishedAt: ISO8601DateFormatter().date(from: "2026-04-14T14:45:00Z")!,
                category: .secretLab,
                frontierTier: .speculativeFrontier,
                truthSignal: .partiallyVerified,
                credibilityScore: 81,
                hypeScore: 88,
                disclaimer: frontierDisclaimer
            ),
            Article(
                id: UUID(uuidString: "a5c57f9d-cb96-4f43-bb08-f4abce100005")!,
                peptideID: nil,
                title: "Petrelintide earns a watchlist slot through active phase 2 obesity work",
                body: "Petrelintide is worth following because there is an active dose-finding obesity record in public view. The app now treats that as the threshold for Secret Lab inclusion: observable progress, dated sources, and clear stage labeling.",
                sourceURL: "https://clinicaltrials.gov/study/NCT06662539",
                publishedAt: ISO8601DateFormatter().date(from: "2026-04-12T07:30:00Z")!,
                category: .secretLab,
                frontierTier: .speculativeFrontier,
                truthSignal: .partiallyVerified,
                credibilityScore: 74,
                hypeScore: 80,
                disclaimer: frontierDisclaimer
            ),
            Article(
                id: UUID(uuidString: "a5c57f9d-cb96-4f43-bb08-f4abce100006")!,
                peptideID: nil,
                title: "Pemvidutide remains a credible metabolic watch item",
                body: "Pemvidutide stays in the watchlist because public obesity-focused study records exist and the program continues to matter as a differentiated metabolic candidate. The point is to track observable development, not to overstate certainty.",
                sourceURL: "https://clinicaltrials.gov/study/NCT04561245",
                publishedAt: ISO8601DateFormatter().date(from: "2026-04-10T07:30:00Z")!,
                category: .secretLab,
                frontierTier: .speculativeFrontier,
                truthSignal: .weakEvidence,
                credibilityScore: 66,
                hypeScore: 77,
                disclaimer: frontierDisclaimer
            ),
            Article(
                id: UUID(uuidString: "a5c57f9d-cb96-4f43-bb08-f4abce100007")!,
                peptideID: nil,
                title: "Eloralintide is becoming one of Lilly's more credible next-wave obesity bets",
                body: "Eloralintide belongs in Verified Frontier rather than rumor-land because Lilly materials and public study records now anchor the amylin program. It is still investigational, so the app treats it as pipeline intelligence rather than an approved therapy.",
                sourceURL: "https://lilly.gcs-web.com/node/53246/pdf",
                publishedAt: ISO8601DateFormatter().date(from: "2026-04-09T10:00:00Z")!,
                category: .secretLab,
                frontierTier: .verifiedFrontier,
                truthSignal: .partiallyVerified,
                credibilityScore: 83,
                hypeScore: 86,
                disclaimer: frontierDisclaimer
            ),
            Article(
                id: UUID(uuidString: "a5c57f9d-cb96-4f43-bb08-f4abce100008")!,
                peptideID: nil,
                title: "Brenipatide graduates from rumor to credible Secret Lab watch",
                body: "Brenipatide is now anchored by public trial records and Lilly pipeline material across alcohol-use disorder, tobacco relapse prevention, bipolar disorder, and asthma. That makes it one of the more interesting metabolic-neuroscience crossover names, but it remains investigational and not a user protocol.",
                sourceURL: "https://clinicaltrials.gov/study/NCT07219966",
                publishedAt: ISO8601DateFormatter().date(from: "2026-04-08T09:00:00Z")!,
                category: .secretLab,
                frontierTier: .verifiedFrontier,
                truthSignal: .partiallyVerified,
                credibilityScore: 78,
                hypeScore: 93,
                disclaimer: frontierDisclaimer
            ),
            Article(
                id: UUID(uuidString: "a5c57f9d-cb96-4f43-bb08-f4abce100009")!,
                peptideID: nil,
                title: "Wolverine Stack enters Secret Lab with a hard evidence warning",
                body: "The BPC-157 + TB-500 pairing is one of the loudest recovery-stack ideas online. Peptide Bible includes it because users are actively searching for it, but the combination itself is not validated in controlled human trials; the app shows separate source anchors and blocks tracking for that combination.",
                sourceURL: "https://pubmed.ncbi.nlm.nih.gov/40789979/",
                publishedAt: ISO8601DateFormatter().date(from: "2026-04-07T09:00:00Z")!,
                category: .secretLab,
                frontierTier: .mythical,
                truthSignal: .weakEvidence,
                credibilityScore: 28,
                hypeScore: 97,
                disclaimer: frontierDisclaimer
            ),
            Article(
                id: UUID(uuidString: "a5c57f9d-cb96-4f43-bb08-f4abce100010")!,
                peptideID: nil,
                title: "Muscle plus brain-power stacks stay in the hype vault",
                body: "Follistatin, Dihexa, P21, IGF-1 variants, and mitochondrial peptides are exactly the sort of names users expect in a frontier app. The app keeps them searchable, but labels them as watchlist or draft until sources separate real development from forum mythology.",
                sourceURL: nil,
                publishedAt: ISO8601DateFormatter().date(from: "2026-04-06T09:00:00Z")!,
                category: .secretLab,
                frontierTier: .mythical,
                truthSignal: .unconfirmed,
                credibilityScore: 12,
                hypeScore: 89,
                disclaimer: frontierDisclaimer
            ),
        ]
    }
}
