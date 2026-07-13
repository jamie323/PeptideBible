import XCTest
@testable import PeptideBible

final class ProductCopyTests: XCTestCase {
    func testLaunchCopyAvoidsMedicalProtocolAndSourcingTripwires() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()

        let auditedFiles = [
            "docs/app-store/submission-kit.md",
            "PeptideBible/Services/NotificationService.swift",
            "PeptideBible/Views/Onboarding/JourneyPreviewView.swift",
            "PeptideBible/Views/Onboarding/DeepDivePreviewView.swift",
            "PeptideBible/Utilities/ProductCopy.swift"
        ]

        let blockedPhrases = [
            "Run protocols like a pro",
            "Time to reorder",
            "track clinician-guided routines",
            "clinician-guided routines",
            "Clinician-guided log",
            "Dose Source Context",
            "Time for your scheduled dose"
        ]

        var findings: [String] = []

        for path in auditedFiles {
            let fileURL = repositoryURL.appendingPathComponent(path)
            let source = try String(contentsOf: fileURL, encoding: .utf8)
            for phrase in blockedPhrases where source.localizedCaseInsensitiveContains(phrase) {
                findings.append("\(path) contains risky phrase: \(phrase)")
            }
        }

        XCTAssertTrue(
            findings.isEmpty,
            "Launch copy should stay educational and avoid protocol, sourcing, and instruction-like wording:\n" + findings.joined(separator: "\n")
        )
    }

    func testOnboardingGoalCatalogMatchesDiscoverOutcomes() {
        XCTAssertEqual(OnboardingGoalCatalog.options.count, 10)
        XCTAssertEqual(
            OnboardingGoalCatalog.options.map(\.name),
            [
                "Anti-Aging",
                "Weight Loss",
                "Muscle Growth",
                "Cognitive",
                "Recovery",
                "Sleep",
                "Skin & Hair",
                "Longevity",
                "Mood",
                "Sexual Health"
            ]
        )
    }

    func testJourneyEmptyStateHasClearPrimaryAction() {
        XCTAssertEqual(JourneyScreenCopy.emptyStateActionTitle, "Start Tracker")
        XCTAssertEqual(JourneyScreenCopy.emptyStateDetail, "Tap below to add your first peptide.")
    }

    func testSupplementTrackerFirstUsePresentationHasOnePrimaryAction() {
        let presentation = SupplementTrackerHomePresentation.make(
            activePlanCount: 0,
            scheduledDoseCount: 0,
            dueTodayCount: 0,
            logCount: 0,
            noteCount: 0
        )

        XCTAssertEqual(presentation.state, .firstUse)
        XCTAssertEqual(presentation.title, "Tracker")
        XCTAssertEqual(presentation.primaryActionTitle, "Create your first plan")
        XCTAssertTrue(presentation.showsFirstUseBenefits)
        XCTAssertFalse(presentation.showsDateNavigator)
        XCTAssertFalse(presentation.showsActivePlans)
        XCTAssertFalse(presentation.showsCalendarPreview)
        XCTAssertFalse(presentation.showsRecentNotes)
    }

    func testSupplementTrackerActivePresentationPrioritizesTodayAndSingleAddPath() {
        let presentation = SupplementTrackerHomePresentation.make(
            activePlanCount: 2,
            scheduledDoseCount: 8,
            dueTodayCount: 1,
            logCount: 4,
            noteCount: 1
        )

        XCTAssertEqual(presentation.state, .activeWithDueDoses)
        XCTAssertEqual(presentation.title, "Today")
        XCTAssertEqual(presentation.primaryActionTitle, "Add plan")
        XCTAssertTrue(presentation.showsTodayDashboard)
        XCTAssertTrue(presentation.showsActivePlans)
        XCTAssertTrue(presentation.showsCalendarPreview)
        XCTAssertTrue(presentation.showsRecentNotes)
        XCTAssertEqual(TrackerAddAction.allCases.map(\.title), ["Create recurring plan", "Log one-off dose", "Add diary note"])
    }

    func testStackEntryCatalogKeepsOnlyThreeFrequencyChoices() {
        XCTAssertEqual(
            StackEntryCatalog.frequencies.map(\.label),
            ["Daily", "Every Other Day", "Weekly"]
        )
        XCTAssertEqual(StackEntryCatalog.routes, ["SC injection", "IM injection", "Oral"])
        XCTAssertEqual(StackEntryCatalog.doseUnits, ["mg", "mcg", "IU"])
    }

    func testStackEntryCatalogPrefillsSourceBackedWeeklyFrequency() {
        XCTAssertEqual(StackEntryCatalog.frequencyKey(for: "Once weekly"), "weekly")
        XCTAssertEqual(StackEntryCatalog.frequencyKey(for: "Weekly escalation"), "weekly")
        XCTAssertEqual(StackEntryCatalog.frequencyKey(for: "Every other day"), "eod")
        XCTAssertEqual(StackEntryCatalog.frequencyKey(for: nil), "daily")
    }

    func testStackEntryCatalogRecoversOldDefaultDailyFromWeeklySourceSchedule() {
        XCTAssertEqual(
            StackEntryCatalog.effectiveFrequency(savedFrequency: "daily", sourceFrequency: "Once weekly"),
            "weekly"
        )
        XCTAssertEqual(
            StackEntryCatalog.effectiveFrequency(savedFrequency: "weekly", sourceFrequency: "Daily"),
            "weekly"
        )
    }

    func testStackEntryCatalogPrefillsSourceBackedDoseUnit() {
        XCTAssertEqual(StackEntryCatalog.doseUnitKey(for: "1200 mcg"), "mcg")
        XCTAssertEqual(StackEntryCatalog.doseUnitKey(for: "2.5 mg source amount"), "mg")
        XCTAssertEqual(StackEntryCatalog.doseUnitKey(for: nil), "mg")
    }

    func testStackDoseInputFormatsAmountWithSelectedUnit() {
        let input = StackDoseInput(amount: "2.5", unit: "mg")

        XCTAssertEqual(input.formattedDose, "2.5 mg")
    }

    func testJourneyAmountDisplayAddsFallbackUnitForLegacyBareAmounts() {
        let display = JourneyAmountDisplay.make(amount: "1200", fallbackUnit: "mcg")

        XCTAssertEqual(display.amount, "1200")
        XCTAssertEqual(display.unit, "mcg")
        XCTAssertEqual(display.formatted, "1200 mcg")
    }

    func testJourneyAmountDisplayDoesNotDuplicateExistingUnit() {
        let display = JourneyAmountDisplay.make(amount: "2.5 mg", fallbackUnit: "mcg")

        XCTAssertEqual(display.amount, "2.5")
        XCTAssertEqual(display.unit, "mg")
        XCTAssertEqual(display.formatted, "2.5 mg")
    }

    func testJourneyAmountDisplayUsesExplicitSavedUnitForRecentLogs() {
        let display = JourneyAmountDisplay.make(amount: "1200", fallbackUnit: "mcg")

        XCTAssertEqual(display.formatted, "1200 mcg")
    }

    func testJourneyWeeklyLabelIsUnmistakable() {
        let summary = JourneyScheduleSummary(frequency: "Once weekly")

        XCTAssertEqual(summary.streakLabel, "Weekly streak")
        XCTAssertEqual(summary.streakUnit, "wk")
    }

    func testDraftHeroEvidenceStatStaysShortEnoughForGoldCards() {
        let draft = PeptideCatalog.build().first { $0.verificationStatus == .draft }!

        XCTAssertEqual(PeptideHeroCardCopy.evidenceStat(for: draft), "Review")
        XCTAssertLessThanOrEqual(PeptideHeroCardCopy.evidenceStat(for: draft).count, 8)
    }

    func testHeroBenefitLabelsDoNotEndWithDanglingConjunctions() {
        XCTAssertEqual(PeptideHeroCardCopy.compactBenefitLabel("Fibrosis and inflammation studies"), "Fibrosis/inflammation")
        XCTAssertFalse(PeptideHeroCardCopy.compactBenefitLabel("Fibrosis and inflammation studies").hasSuffix(" and"))
    }

    func testHeroSummaryTagsUseControlledReadableVocabulary() throws {
        let catalog = PeptideCatalog.build()
        let vk2735 = try XCTUnwrap(catalog.first { $0.slug == "vk2735" })
        let melanotan = try XCTUnwrap(catalog.first { $0.slug == "melanotan-ii" })

        XCTAssertEqual(
            PeptideHeroCardCopy.summaryTags(for: vk2735),
            ["Weight Loss", "Phase 3 Trial", "Human Data"]
        )
        XCTAssertEqual(
            PeptideHeroCardCopy.summaryTags(for: melanotan),
            ["Skin & Hair", "Regulatory Warning", "Needs Review"]
        )
    }

    func testHeroSummaryTagsDoNotLeakRawOrHalfFinishedBenefitText() {
        let disallowedFragments = [
            "Unsafe to",
            "Class compare",
            "Research breadth",
            "Enforcement history",
            "Dual incretin"
        ]

        for peptide in PeptideCatalog.build() {
            let tags = PeptideHeroCardCopy.summaryTags(for: peptide)
            XCTAssertLessThanOrEqual(tags.count, 3)
            for tag in tags {
                XCTAssertLessThanOrEqual(tag.split(separator: " ").count, 3)
                for fragment in disallowedFragments {
                    XCTAssertFalse(tag.localizedCaseInsensitiveContains(fragment), "\(peptide.name) leaked confusing tag \(tag)")
                }
            }
        }
    }

    func testRoundTwoTypographyHelpersUseUIKitDynamicTypeScaling() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let source = try String(
            contentsOf: repositoryURL.appendingPathComponent("PeptideBible/Theme/Typography.swift"),
            encoding: .utf8
        )

        XCTAssertTrue(source.contains("import UIKit"), "PBType should use UIFontMetrics-backed scaling.")
        XCTAssertTrue(source.contains("UIFontMetrics(forTextStyle:"), "PBType.sans/mono should scale custom point sizes through UIKit Dynamic Type.")
        XCTAssertTrue(source.contains("private static func uiWeight("), "Font.Weight should be mapped to UIFont.Weight.")
        XCTAssertTrue(source.contains("private static func uiTextStyle("), "SwiftUI text styles should be mapped to UIFont.TextStyle.")
        XCTAssertTrue(source.contains("return Font(scaled)"), "Scaled UIFonts should be bridged back to SwiftUI Font.")
        XCTAssertTrue(source.contains(".monospacedDigit()"), "Mono helpers should keep tabular numerics.")
        XCTAssertFalse(source.contains(".system(size: size, weight: weight, design: .rounded)"), "Rounded sans helper should not bypass Dynamic Type scaling.")
        XCTAssertFalse(source.contains(".system(textStyle, design: .rounded)"), "Rounded sans helper should not collapse every inline size to body.")
        XCTAssertFalse(source.contains(".system(textStyle, design: .monospaced)"), "Mono helper should not collapse every inline size to caption.")
    }

    func testRoundTwoCopyCleanupRemovesRetiredRadarAndInterestLabels() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()

        let auditedFiles = [
            "PeptideBible/Views/Onboarding/SecretLabTeaser.swift",
            "PeptideBible/Views/SecretLab/SecretLabView.swift",
            "PeptideBible/Views/SecretLab/LabBriefDetailView.swift",
            "PeptideBible/Services/PeptideCatalog.swift"
        ]
        let blockedFragments = [
            "Choose your radar feed.",
            "?? \"Radar\"",
            "Unlock full radar",
            "Neurology interest",
            "GH-axis interest",
            "High frontier interest",
            "Human study interest"
        ]

        var findings: [String] = []
        for path in auditedFiles {
            let source = try String(contentsOf: repositoryURL.appendingPathComponent(path), encoding: .utf8)
            for fragment in blockedFragments where source.contains(fragment) {
                findings.append("\(path) still contains \(fragment)")
            }
        }

        XCTAssertTrue(findings.isEmpty, findings.joined(separator: "\n"))
    }

    func testRoundTwoDeadViewHelpersArePruned() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let auditedFiles = [
            "PeptideBible/Views/Subscription/PaywallView.swift",
            "PeptideBible/Views/Encyclopedia/PeptideListView.swift",
            "PeptideBible/Utilities/ProductCopy.swift"
        ]
        let blockedSymbols = [
            "freeIncludesStrip",
            "unlockStrip",
            "testimonial",
            "biblePassCard",
            "proofTile",
            "freeBadge",
            "HomeScreenCopy"
        ]

        var findings: [String] = []
        for path in auditedFiles {
            let source = try String(contentsOf: repositoryURL.appendingPathComponent(path), encoding: .utf8)
            for symbol in blockedSymbols where source.contains(symbol) {
                findings.append("\(path) still contains dead symbol \(symbol)")
            }
        }

        XCTAssertTrue(findings.isEmpty, findings.joined(separator: "\n"))
    }

    func testRoundTwoDiscoveryVocabularyUsesHypeAndSources() {
        XCTAssertEqual(PeptideSortMode.mostDiscussed.label, "Hype")
        XCTAssertEqual(PeptideEvidenceFacet.sourceBacked.label, "Sources linked")

        let peptide = PeptideCatalog.featuredFree.first { $0.slug == "semaglutide" }!
        let summary = PeptideSafetyUsageSummary.make(for: peptide)
        XCTAssertEqual(summary.doseStatus, "Sources linked")
    }

    func testCopyRedundancyFlagsRepeatedDetailBullets() {
        XCTAssertTrue(
            CopyRedundancy.isNearDuplicate(
                "Lowers appetite signals through GLP-1 receptor activity.",
                of: "reduces appetite, slows stomach emptying, and supports blood-sugar control through GLP-1 receptor activity."
            )
        )

        XCTAssertFalse(
            CopyRedundancy.isNearDuplicate(
                "Has source-linked safety notes and route context.",
                of: "reduces appetite, slows stomach emptying, and supports blood-sugar control through GLP-1 receptor activity."
            )
        )
    }

    func testStackDoseInputRejectsUnsafeOrUnclearAmounts() {
        XCTAssertNil(StackDoseInput(amount: "", unit: "mg").validationError)
        XCTAssertEqual(StackDoseInput(amount: "abc", unit: "mg").validationError, "Enter a number.")
        XCTAssertEqual(StackDoseInput(amount: "-1", unit: "mg").validationError, "Amount must be above zero.")
        XCTAssertEqual(StackDoseInput(amount: "100000", unit: "mg").validationError, "Amount looks unusually high. Check the unit.")
    }

    func testRouteDisplayNamesStayShortButReadable() {
        XCTAssertEqual(AdministrationRoute.subcutaneous.displayName, "SC injection")
        XCTAssertEqual(AdministrationRoute.intramuscular.displayName, "IM injection")
        XCTAssertEqual(AdministrationRoute.intravenous.displayName, "IV")
        XCTAssertEqual(RouteDisplayName.make("SubQ"), "SC injection")
        XCTAssertEqual(RouteDisplayName.make("Subcutaneous"), "SC injection")
        XCTAssertEqual(RouteDisplayName.make("IM"), "IM injection")
        XCTAssertEqual(RouteDisplayName.make("IV"), "IV")
    }

    func testPeptideDexAllDefaultsToBestOverallNotHypeOnly() {
        let peptides = PeptideCatalog.build()
        let allResults = PeptideDiscoveryEngine.apply(
            peptides: peptides,
            sortMode: PeptideDexMode.all.sortMode,
            dexMode: .all
        )
        let hypeResults = PeptideDiscoveryEngine.apply(
            peptides: peptides,
            sortMode: .mostDiscussed,
            dexMode: .popular
        )

        XCTAssertEqual(PeptideDexMode.all.sortMode, .bestOverall)
        XCTAssertEqual(PeptideListViewModel().sortMode, .bestOverall)
        XCTAssertEqual(allResults.first?.slug, "semaglutide")
        XCTAssertEqual(hypeResults.first?.slug, "bpc-157")
        XCTAssertTrue(PeptideSortMode.allCases.contains(.alphabetical))
    }

    func testBestRankingSeparatesHypeFromOverallRank() throws {
        let peptides = PeptideCatalog.build()
        let bpc = try XCTUnwrap(peptides.first { $0.slug == "bpc-157" })
        let semaglutide = try XCTUnwrap(peptides.first { $0.slug == "semaglutide" })

        let bpcBest = PeptideRankingEngine.bestRanking(for: bpc, catalog: peptides)
        let semaglutideBest = PeptideRankingEngine.bestRanking(for: semaglutide, catalog: peptides)
        let bpcRanks = Dictionary(uniqueKeysWithValues: PeptideRankingEngine.metricRanks(for: bpc, catalog: peptides).map { ($0.metric, $0.rank) })

        XCTAssertEqual(bpcBest.metric, .hype)
        XCTAssertEqual(bpcBest.rank, 1)
        XCTAssertGreaterThan(bpcRanks[.overall] ?? 0, 1)
        XCTAssertEqual(semaglutideBest.metric, .overall)
        XCTAssertEqual(semaglutideBest.rank, 1)
    }

    func testRankingExplanationIncludesMethodologyAndResearchDate() throws {
        let peptide = try XCTUnwrap(PeptideCatalog.build().first { $0.slug == "bpc-157" })
        let explanation = PeptideRankingEngine.explanation(for: peptide)

        XCTAssertTrue(explanation.contains("Best Ranking shows the strongest category"))
        XCTAssertTrue(explanation.contains("Hype rank #1"))
        XCTAssertTrue(explanation.contains(PeptideRankingEngine.researchedAt))
        XCTAssertTrue(explanation.contains("not Overall #1") || explanation.contains("not a claim"))
    }

    func testReviewedTopThirtyHypeRanksAreUnique() {
        let reviewed = PeptideCatalog.build()
            .filter { PeptideRankingEngine.reviewedTopThirtyHypeSlugs.contains($0.slug) }
            .map { PeptideRankingEngine.hypeRank(for: $0) }

        XCTAssertEqual(Set(reviewed).count, reviewed.count)
        XCTAssertEqual(reviewed.min(), 1)
        XCTAssertEqual(reviewed.max(), 30)
    }

    func testEvidenceBandLabelsExplainClinicalStage() {
        XCTAssertEqual(EvidenceBand.lateStageClinical.compactLabel, "Late-stage")
        XCTAssertEqual(EvidenceBand.lateStageClinical.quickReadLabel, "Late-stage clinical")
        XCTAssertEqual(EvidenceBand.midStageClinical.quickReadLabel, "Mid-stage clinical")
        XCTAssertEqual(EvidenceBand.preclinical.quickReadLabel, "Preclinical")
    }

    func testRarityBadgesUseReadableLabels() {
        XCTAssertEqual(PBRarity.common.shortLabel, "Research")
        XCTAssertEqual(PBRarity.uncommon.shortLabel, "B-Tier")
        XCTAssertEqual(PBRarity.legendary.shortLabel, "S-Tier")
        XCTAssertEqual(PBRarity.caution.shortLabel, "Caution")
    }

    func testSecretLabFeaturedCardHasSharperExplorationCTA() {
        XCTAssertEqual(SecretLabScreenCopy.featuredCTA, "Open Lab")
    }

    func testMainTabsUseShortLabelsForReadability() {
        XCTAssertEqual(AppTab.allCases.map(\.title), ["Dex", "Learn", "Lab", "Tracker"])
        XCTAssertEqual(AppTab.peptideDex.title, "Dex")
        XCTAssertEqual(AppTab.learn.title, "Learn")
        XCTAssertEqual(AppTab.secretLab.title, "Lab")
        XCTAssertEqual(AppTab.stack.title, "Tracker")
        XCTAssertEqual(AppTab.home.title, "Dex")
        XCTAssertEqual(AppTab.journey.title, "Tracker")
    }

    func testStackMembershipDetectsExistingPeptide() {
        XCTAssertTrue(
            StackMembership.isAlreadyTracking(
                peptideID: "semaglutide",
                activePeptideIDs: ["bpc-157", "semaglutide"]
            )
        )
        XCTAssertFalse(
            StackMembership.isAlreadyTracking(
                peptideID: "semaglutide",
                activePeptideIDs: ["bpc-157"]
            )
        )
    }

    func testSafetyUsageSummaryUsesSourceBackedSemaglutideContext() {
        let peptide = PeptideCatalog.featuredFree.first { $0.slug == "semaglutide" }!
        let summary = PeptideSafetyUsageSummary.make(for: peptide)

        XCTAssertEqual(summary.purpose, "Weight Loss approved-use reference")
        XCTAssertEqual(summary.route, "SC injection")
        XCTAssertEqual(summary.doseStatus, "Sources linked")
        XCTAssertEqual(summary.frequency, "Once weekly")
        XCTAssertEqual(summary.safetyStatus, "Labeling and major trials commonly report gastrointestinal adverse reactions such as nausea, vomiting, diarrhea, abdominal pain, and constipation, especially during dose escalation.")
        XCTAssertEqual(summary.avoidNote, "Review safety warnings")
    }

    func testUseCaseDoesNotMistakeBenefitBadgesForPurpose() {
        let peptide = PeptideCatalog.premiumRealProfiles.first { $0.slug == "liraglutide" }!

        XCTAssertEqual(peptide.useCaseLine, "reduces appetite, slows stomach emptying, and supports blood-sugar control through GLP-1 receptor activity.")
        XCTAssertFalse(peptide.useCaseLine.contains("Approved GLP-1"))
    }

    func testSafetyUsageSummaryKeepsDraftEntriesClearlyNonActionable() {
        let peptide = PeptideCatalog.premiumRealProfiles.first { $0.verificationStatus == .draft }!
        let summary = PeptideSafetyUsageSummary.make(for: peptide)

        XCTAssertFalse(summary.hasActionableSourceContext)
        XCTAssertEqual(summary.route, "Hidden until sourced")
        XCTAssertEqual(summary.doseStatus, "No approved human dosing")
        XCTAssertEqual(summary.frequency, "Not established")
        XCTAssertEqual(summary.safetyStatus, "Verify sources first")
        XCTAssertEqual(summary.avoidNote, "Do not use as a protocol")
    }

    func testSafetyUsageSummaryFlagsBlockedEntries() {
        let peptide = PeptideCatalog.premiumRealProfiles.first { $0.verificationStatus == .blocked }!
        let summary = PeptideSafetyUsageSummary.make(for: peptide)

        XCTAssertEqual(summary.safetyStatus, "Regulatory caution")
        XCTAssertEqual(summary.avoidNote, "Avoid outside regulated care")
    }
}
