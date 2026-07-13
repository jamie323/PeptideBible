import XCTest
@testable import PeptideBible

final class PeptideCatalogTests: XCTestCase {
    func testShippedCatalogContainsCuratedProfilesAndSafeWatchlistEntries() {
        let peptides = PeptideCatalog.build()

        XCTAssertEqual(peptides.count, PeptideCatalog.shippedCount)
        XCTAssertGreaterThanOrEqual(peptides.count, 200)
        XCTAssertGreaterThanOrEqual(PeptideCatalog.sourceBackedProfileCount, 20)
        XCTAssertLessThan(PeptideCatalog.sourceBackedProfileCount, PeptideCatalog.shippedCount)
        XCTAssertFalse(peptides.contains(where: { $0.benefits == ["Premium content"] }))
    }

    func testDraftWatchlistEntriesDoNotExposeMedicalFields() {
        let draftEntries = PeptideCatalog.build().filter { $0.verificationStatus == .draft }

        XCTAssertGreaterThanOrEqual(draftEntries.count, 150)
        XCTAssertTrue(draftEntries.allSatisfy { $0.dosage == nil })
        XCTAssertTrue(draftEntries.allSatisfy { $0.sideEffects == nil })
        XCTAssertTrue(draftEntries.allSatisfy { $0.administrationRoutes.isEmpty })
        XCTAssertTrue(draftEntries.allSatisfy { $0.sourcePacket.isEmpty })
    }

    func testEveryPeptideCarriesVerificationMetadata() {
        let peptides = PeptideCatalog.build()

        XCTAssertFalse(peptides.isEmpty)
        XCTAssertTrue(peptides.allSatisfy { !$0.sourcePacket.isEmpty || $0.verificationStatus == .draft })
        XCTAssertTrue(peptides.allSatisfy { $0.lastVerifiedAt != nil || $0.verificationStatus == .draft })
    }

    func testOnlySourceBackedPeptidesExposeDosageAndSafety() {
        let peptides = PeptideCatalog.build()

        XCTAssertTrue(
            peptides.allSatisfy { peptide in
                peptide.hasSourceBackedDosage || peptide.dosage == nil
            }
        )
        XCTAssertTrue(
            peptides.allSatisfy { peptide in
                peptide.hasSourceBackedSafety || peptide.sideEffects == nil
            }
        )
    }

    func testSelectedPremiumProfilesNowHaveVerifiedSourcePackets() {
        let peptides = PeptideCatalog.premiumRealProfiles
        let promotedNames = [
            "PT-141 (Bremelanotide)",
            "Tesamorelin",
            "Liraglutide",
            "Tirzepatide",
        ]

        let promoted = peptides.filter { promotedNames.contains($0.name) }

        XCTAssertEqual(promoted.count, promotedNames.count)
        XCTAssertTrue(promoted.allSatisfy { $0.verificationStatus == .verified })
        XCTAssertTrue(promoted.allSatisfy { $0.hasSourceBackedDosage })
        XCTAssertTrue(promoted.allSatisfy { $0.hasSourceBackedSafety })
    }

    func testSemaglutideHeroSourceCountMatchesSourceBackedClaim() throws {
        let semaglutide = try XCTUnwrap(PeptideCatalog.build().first { $0.slug == "semaglutide" })

        XCTAssertGreaterThanOrEqual(semaglutide.displaySourceCount, 5)
        XCTAssertTrue(semaglutide.overview.localizedCaseInsensitiveContains("source-backed"))
    }

    func testSemaglutideSourcesUseCurrentDailyMedWegovyPage() throws {
        let semaglutide = try XCTUnwrap(PeptideCatalog.build().first { $0.slug == "semaglutide" })
        let urls = semaglutide.displaySources.map(\.url)

        XCTAssertTrue(urls.contains("https://dailymed.nlm.nih.gov/dailymed/drugInfo.cfm?setid=f5e548d0-cc79-4c34-a3f5-e20a5b8b6564"))
        XCTAssertFalse(urls.contains { url in
            url.contains("17306d4f-9d4a-4b54-9ec8-bf46c11cbb6f") || url.contains("getFile.cfm?setid=")
        })
    }

    func testDisplaySourceURLsAreValidAndAvoidKnownBrokenPatterns() {
        let sourceURLs = PeptideCatalog.build().flatMap { peptide in
            peptide.displaySources.map { (peptide.name, $0.url) }
        }

        let malformed = sourceURLs.filter { _, url in
            guard let components = URLComponents(string: url) else { return true }
            return components.scheme?.hasPrefix("http") != true || components.host?.isEmpty != false
        }
        XCTAssertTrue(
            malformed.isEmpty,
            "Display sources should be valid web URLs:\n" + malformed.map { "\($0.0): \($0.1)" }.joined(separator: "\n")
        )

        let knownBroken = sourceURLs.filter { _, url in
            let lowered = url.lowercased()
            return lowered.contains("17306d4f-9d4a-4b54-9ec8-bf46c11cbb6f")
                || lowered.contains("setid not found")
                || lowered.contains("setid=not")
        }
        XCTAssertTrue(
            knownBroken.isEmpty,
            "Display sources should not ship known broken DailyMed/setid patterns:\n" + knownBroken.map { "\($0.0): \($0.1)" }.joined(separator: "\n")
        )
    }

    func testWatchlistProfilesCanBePartiallyVerifiedWithoutSurfacingDosage() {
        let peptides = PeptideCatalog.premiumRealProfiles
        let watchlistNames = [
            "Kisspeptin",
            "SS-31 (Elamipretide)",
            "Wolverine Stack (BPC-157 + TB-500)",
            "Brenipatide",
            "Eloralintide",
            "Mazdutide",
        ]

        let watchlist = peptides.filter { watchlistNames.contains($0.name) }

        XCTAssertEqual(watchlist.count, watchlistNames.count)
        XCTAssertTrue(watchlist.allSatisfy { $0.verificationStatus == .partiallyVerified })
        XCTAssertTrue(watchlist.allSatisfy { !$0.sourcePacket.isEmpty })
        XCTAssertTrue(watchlist.allSatisfy { !$0.hasSourceBackedDosage })
        XCTAssertTrue(watchlist.allSatisfy { !$0.hasSourceBackedSafety })
    }

    func testRegulatoryCautionEntryCanBeExplicitlyBlocked() {
        let peptide = PeptideCatalog.premiumRealProfiles.first { $0.name == "Melanotan II" }

        XCTAssertNotNil(peptide)
        XCTAssertEqual(peptide?.verificationStatus, .blocked)
        XCTAssertFalse(peptide?.sourcePacket.isEmpty ?? true)
        XCTAssertNil(peptide?.dosage)
        XCTAssertNil(peptide?.sideEffects)
    }

    func testPeptideDexNumbersAreUniqueAcrossShippedCatalog() {
        let peptides = PeptideCatalog.build()
        let numbersBySlug = Dictionary(grouping: peptides, by: { $0.dexNumber })
        let duplicates = numbersBySlug
            .filter { $0.value.count > 1 }
            .map { number, peptides in "#\(number): " + peptides.map(\.slug).joined(separator: ", ") }

        XCTAssertTrue(duplicates.isEmpty, "PeptideDex numbers must be unique:\n\(duplicates.joined(separator: "\n"))")
        let missing = peptides.map(\.slug).filter { PeptideDexNumber.numbersBySlug[$0] == nil }
        XCTAssertTrue(missing.isEmpty, "Missing PeptideDex numbers for: \(missing.joined(separator: ", "))")
    }

    func testCanonicalAliasesDoNotShipAsDuplicateDraftCards() {
        let slugs = Set(PeptideCatalog.build().map(\.slug))
        let duplicateAliasSlugs = [
            "bremelanotide",
            "pt-141",
            "ss-31",
            "elamipretide",
            "ghk",
            "copper-peptide",
            "semaglutide-oral",
            "bpc-157-acetate"
        ]

        XCTAssertTrue(duplicateAliasSlugs.allSatisfy { !slugs.contains($0) })
    }

    func testAliasSearchRanksCanonicalProfilesFirst() {
        let peptides = PeptideCatalog.build()

        XCTAssertEqual(PeptideDiscoveryEngine.apply(peptides: peptides, searchText: "PT-141").first?.slug, "pt-141-bremelanotide")
        XCTAssertEqual(PeptideDiscoveryEngine.apply(peptides: peptides, searchText: "SS-31").first?.slug, "ss-31-elamipretide")
        XCTAssertEqual(PeptideDiscoveryEngine.apply(peptides: peptides, searchText: "GHK").first?.slug, "ghk-cu")
        XCTAssertEqual(PeptideDiscoveryEngine.apply(peptides: peptides, searchText: "Semaglutide oral").first?.slug, "semaglutide")
    }

    func testStarterDeckOnlyContainsSafeFreeSourceBackedCards() {
        let recommendations = PersonalizedRecommendationEngine.starterDeck(
            goals: ["Weight Loss"],
            currentPeptides: [],
            interestedInSecret: true
        )

        XCTAssertFalse(recommendations.isEmpty)
        XCTAssertTrue(recommendations.allSatisfy { $0.peptide.isFree })
        XCTAssertTrue(recommendations.allSatisfy { $0.peptide.verificationStatus != .draft && $0.peptide.verificationStatus != .blocked })
        XCTAssertTrue(recommendations.allSatisfy { !$0.peptide.sourcePacket.isEmpty })
    }

    func testFrontierWatchlistIsNotTrackableAsPersonalLog() {
        let peptides = PeptideCatalog.premiumRealProfiles
        let frontierNames = [
            "Wolverine Stack (BPC-157 + TB-500)",
            "Brenipatide",
            "Eloralintide",
            "Mazdutide",
            "SS-31 (Elamipretide)",
            "Kisspeptin",
        ]

        let frontier = peptides.filter { frontierNames.contains($0.name) }

        XCTAssertEqual(frontier.count, frontierNames.count)
        XCTAssertTrue(frontier.allSatisfy { !$0.isTrackableInPersonalLog })
    }

    func testEmergingSearchFindsFrontierNamesAndStacks() {
        let peptides = PeptideCatalog.build()

        XCTAssertEqual(PeptideDiscoveryEngine.apply(peptides: peptides, searchText: "wolverine").first?.slug, "wolverine-stack-bpc-157-+-tb-500")
        XCTAssertEqual(PeptideDiscoveryEngine.apply(peptides: peptides, searchText: "addiction brenipatide").first?.slug, "brenipatide")
        XCTAssertEqual(PeptideDiscoveryEngine.apply(peptides: peptides, searchText: "amylin obesity").first?.slug, "eloralintide")
    }

    func testLabHighestEvidenceOnlyUsesSourceBackedProfiles() {
        let ranked = SecretLabRanking.highestEvidenceCandidates(from: PeptideCatalog.build())

        XCTAssertFalse(ranked.isEmpty)
        XCTAssertTrue(ranked.allSatisfy { !$0.sourcePacket.isEmpty })
        XCTAssertFalse(ranked.contains { $0.name == "Thymosin Alpha-1" && $0.sourcePacket.isEmpty })
    }

    func testDraftUseCaseExplainsPotentialUseBeforeVerificationState() {
        let peptide = PeptideCatalog.build().first { $0.name == "TB-500" }

        XCTAssertNotNil(peptide)
        XCTAssertFalse(peptide?.useCaseLine.localizedCaseInsensitiveContains("verification still pending") ?? true)
        XCTAssertFalse(peptide?.useCaseLine.localizedCaseInsensitiveContains("discussed for:") ?? true)
        XCTAssertFalse(peptide?.useCaseLine.localizedCaseInsensitiveContains("used for:") ?? true)
        XCTAssertTrue(peptide?.useCaseLine.localizedCaseInsensitiveContains("recovery") ?? false)
    }

    func testSourcesAreDedupedByURLForDisplay() {
        let peptide = PeptideCatalog.build().first { $0.name == "BPC-157" }

        XCTAssertNotNil(peptide)
        XCTAssertEqual((peptide?.sourcePacket.count ?? 0) + (peptide?.historySources.count ?? 0), 3)
        XCTAssertEqual(peptide?.displaySources.count, 2)
    }

    func testRetatrutideExplainsBodyEffectsNotJustCategory() {
        let peptide = PeptideCatalog.build().first { $0.name == "Retatrutide" }

        XCTAssertNotNil(peptide)
        XCTAssertTrue(peptide?.bodyEffectBullets.contains { $0.localizedCaseInsensitiveContains("appetite") } ?? false)
        XCTAssertTrue(peptide?.bodyEffectBullets.contains { $0.localizedCaseInsensitiveContains("stomach") } ?? false)
        XCTAssertTrue(peptide?.bodyEffectBullets.contains { $0.localizedCaseInsensitiveContains("blood sugar") || $0.localizedCaseInsensitiveContains("metabolism") } ?? false)
    }

    func testGoalReportEnginePrioritizesEvidenceForBeginnerWeightLossProfile() {
        let profile = GoalReportInput(
            goals: ["Weight Loss"],
            experience: .beginner,
            evidencePreference: .approvedOrHuman,
            routeComfort: .any,
            riskComfort: .low,
            timeline: .twelveWeeks,
            currentPeptides: [],
            avoidedEffects: ["nausea"],
            doctorInvolvement: .researching
        )

        let report = GoalReportEngine.generate(input: profile, catalog: PeptideCatalog.build())

        XCTAssertFalse(report.primaryMatches.isEmpty)
        XCTAssertTrue(report.primaryMatches.prefix(3).allSatisfy { $0.peptide.verificationStatus != .draft })
        XCTAssertTrue(report.primaryMatches.first?.peptide.category == .weightLoss)
        XCTAssertTrue(report.sections.map(\.title).contains("What to track"))
        XCTAssertTrue(report.sections.map(\.title).contains("Timeline"))
        XCTAssertFalse(report.sections.map(\.title).contains("Safety frame"))
        XCTAssertEqual(report.sections.last?.title, "Medical note")
    }

    func testGoalReportEngineSeparatesFrontierMatchesForPremiumReport() {
        let profile = GoalReportInput(
            goals: ["Weight Loss"],
            experience: .advanced,
            evidencePreference: .frontierAllowed,
            routeComfort: .any,
            riskComfort: .high,
            timeline: .longTerm,
            currentPeptides: [],
            avoidedEffects: [],
            doctorInvolvement: .clinicianSupervised
        )

        let report = GoalReportEngine.generate(input: profile, catalog: PeptideCatalog.build())

        XCTAssertFalse(report.frontierMatches.isEmpty)
        XCTAssertTrue(report.frontierMatches.allSatisfy { $0.peptide.isSecret || $0.peptide.category == .experimental || $0.peptide.developmentStage != .approved })
        XCTAssertTrue(report.frontierMatches.first?.reason.localizedCaseInsensitiveContains("frontier") ?? false)
    }

    func testPeptideDexSortModesIncludeAlphabeticalAndBestOverall() {
        let peptides = PeptideCatalog.build()

        let alphabetical = PeptideSortMode.alphabetical.sort(peptides)
        XCTAssertEqual(alphabetical.map(\.name), alphabetical.map(\.name).sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending })

        let best = PeptideSortMode.bestOverall.sort(peptides)
        XCTAssertFalse(best.isEmpty)
        XCTAssertNotEqual(best.first?.verificationStatus, .blocked)
        XCTAssertTrue(PeptideSortMode.allCases.contains(.bestOverall))
        XCTAssertTrue(PeptideSortMode.allCases.contains(.alphabetical))
    }

    func testRankingNavigationRequestMapsHypeToPopularDexSort() {
        let request = DexNavigationRequest.ranking(.hype)

        XCTAssertEqual(request.mode, .popular)
        XCTAssertEqual(request.sortMode, .mostDiscussed)
        XCTAssertEqual(request.displayLabel, "Hype")
    }

    func testRankingNavigationRequestMapsWeightLossToGoalFilteredDex() {
        let request = DexNavigationRequest.weightLossRank()

        XCTAssertEqual(request.mode, .goals)
        XCTAssertEqual(request.selectedGoal, "Weight Loss")
        XCTAssertEqual(request.category, .weightLoss)
        XCTAssertEqual(request.sortMode, .bestOverall)
    }

    func testDexShortcutUsesSingleActiveFilterState() {
        let viewModel = PeptideListViewModel()

        XCTAssertFalse(viewModel.hasActiveLibraryState)
        XCTAssertTrue(viewModel.shouldShowRankingShortcuts)

        viewModel.applyNavigationRequest(.weightLossRank())

        XCTAssertEqual(viewModel.selectedGoal, "Weight Loss")
        XCTAssertEqual(viewModel.activeFilterChips, ["Weight Loss", "Sort: Best for Goal"])
        XCTAssertTrue(viewModel.hasActiveLibraryState)
        XCTAssertFalse(viewModel.shouldShowRankingShortcuts)

        viewModel.clearLibraryState()

        XCTAssertFalse(viewModel.hasActiveLibraryState)
        XCTAssertEqual(viewModel.activeFilterChips, [])
        XCTAssertTrue(viewModel.shouldShowRankingShortcuts)
    }

    func testClearingDexFiltersUpdatesStateWithoutSynchronousRecompute() {
        let viewModel = PeptideListViewModel()
        viewModel.peptides = PeptideCatalog.build()

        viewModel.applyNavigationRequest(.weightLossRank())
        _ = viewModel.filteredPeptides
        let computationsBeforeClear = viewModel.filterComputationCount

        viewModel.clearLibraryState()
        XCTAssertFalse(viewModel.hasActiveLibraryState)
        XCTAssertEqual(
            viewModel.filterComputationCount,
            computationsBeforeClear,
            "Clear should update visible filter state immediately instead of doing extra filter work during the button tap."
        )

        _ = viewModel.filteredPeptides

        XCTAssertEqual(
            viewModel.filterComputationCount,
            computationsBeforeClear + 1,
            "The default library result should only be recomputed when the list asks for it after the clear state is visible."
        )
    }

    func testSelectingGoalUsesAllMappedCategoriesInsteadOfFirstCategoryOnly() {
        let viewModel = PeptideListViewModel()
        viewModel.peptides = PeptideCatalog.build()

        viewModel.selectGoal("Recovery")

        XCTAssertEqual(viewModel.selectedGoal, "Recovery")
        XCTAssertNil(viewModel.selectedCategory)
        XCTAssertTrue(viewModel.filteredPeptides.contains { $0.category == .recovery })
        XCTAssertTrue(viewModel.filteredPeptides.contains { $0.category == .immune || $0.category == .muscleGrowth })
    }

    func testDexSortSheetSelectionUsesSameActiveFilterState() {
        let viewModel = PeptideListViewModel()

        viewModel.selectSortMode(.mostDiscussed)

        XCTAssertEqual(viewModel.selectedMode, .popular)
        XCTAssertEqual(viewModel.sortMode, .mostDiscussed)
        XCTAssertEqual(viewModel.activeFilterChips, ["Sort: Hype"])
    }

    func testSecretLabDisplayRanksMatchGlobalPeptideCardRanks() throws {
        let catalog = PeptideCatalog.build()
        let rows = SecretLabRanking.rankedRows(
            from: SecretLabRanking.labCandidates(from: catalog),
            filter: .frontierScore
        )

        for slug in ["retatrutide", "cagrisema", "epithalon"] {
            let row = try XCTUnwrap(rows.first { $0.peptide.slug == slug })
            let cardFrontierRank = try XCTUnwrap(
                PeptideRankingEngine.metricRanks(for: row.peptide, catalog: catalog)
                    .first { $0.metric == .frontier }?.rank
            )
            XCTAssertEqual(row.rank, cardFrontierRank, "\(row.peptide.name) should show the same Frontier rank in Lab lists and opened peptide cards.")
        }
    }

    func testSecretLabVisibleRankRowsAreUniqueAndOrdered() {
        let catalog = PeptideCatalog.build()

        for sort in SecretLabSort.allCases {
            let rows = Array(SecretLabRanking.rankedRows(
                from: SecretLabRanking.labCandidates(from: catalog),
                filter: sort,
                catalog: catalog
            ).prefix(12))
            let ids = rows.map(\.id)
            let ranks = rows.map(\.rank)

            XCTAssertEqual(Set(ids).count, ids.count, "\(sort) should not show duplicate peptide rows.")
            XCTAssertEqual(ranks, ranks.sorted(), "\(sort) should display rank rows in ascending order.")
        }
    }
}
