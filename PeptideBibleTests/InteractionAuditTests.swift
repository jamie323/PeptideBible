import XCTest
@testable import PeptideBible

final class InteractionAuditTests: XCTestCase {
    func testMainTabsStayFocusedOnFourPrimaryAreas() {
        XCTAssertEqual(AppTab.allCases.map(\.title), ["Dex", "Learn", "Lab", "Tracker"])
        XCTAssertEqual(AppTab.allCases.map(\.icon), ["square.grid.2x2.fill", "book.closed.fill", "flask.fill", "heart.text.clipboard.fill"])
    }

    func testViewsDoNotShipPlaceholderButtonActions() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let viewsURL = repositoryURL.appendingPathComponent("PeptideBible/Views")

        let swiftFiles = try XCTUnwrap(
            FileManager.default.enumerator(at: viewsURL, includingPropertiesForKeys: nil)?
                .compactMap { $0 as? URL }
                .filter { $0.pathExtension == "swift" }
        )

        let patterns: [(label: String, regex: NSRegularExpression)] = try [
            ("empty Button action", #"Button\s*\{\s*\}"#),
            ("empty titled Button action", #"Button\((?![^)]*"Cancel")[^)]*\)\s*\{\s*\}"#),
            ("TODO Button action", #"Button\s*\{\s*/\*\s*TODO"#),
            ("TODO inline Button action", #"Button\s*\{[^\n}]*TODO"#),
            ("empty tap gesture", #"\.onTapGesture\s*\{\s*\}"#)
        ].map { label, pattern in
            (label, try NSRegularExpression(pattern: pattern))
        }

        var findings: [String] = []

        for fileURL in swiftFiles {
            let source = try String(contentsOf: fileURL, encoding: .utf8)
            let range = NSRange(source.startIndex..<source.endIndex, in: source)

            for pattern in patterns {
                let matches = pattern.regex.matches(in: source, range: range)
                for match in matches {
                    guard let sourceRange = Range(match.range, in: source) else { continue }
                    let line = source[..<sourceRange.lowerBound].filter { $0 == "\n" }.count + 1
                    let relativePath = fileURL.path.replacingOccurrences(of: repositoryURL.path + "/", with: "")
                    findings.append("\(relativePath):\(line) contains \(pattern.label)")
                }
            }
        }

        XCTAssertTrue(
            findings.isEmpty,
            "Placeholder controls should be wired or removed before TestFlight:\n" + findings.joined(separator: "\n")
        )
    }

    func testPeptideDetailDoesNotHardCapImportantLongCopy() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let detailURL = repositoryURL.appendingPathComponent("PeptideBible/Views/Encyclopedia/PeptideDetailView.swift")
        let source = try String(contentsOf: detailURL, encoding: .utf8)

        XCTAssertFalse(source.contains(".lineLimit(4)"), "Peptide detail should not cut overview/tagline copy at four lines.")
        XCTAssertFalse(source.contains(".lineLimit(5)"), "Peptide detail should not cut safety/background copy at five lines.")
    }

    func testTopPeptideDetailDossierKeepsDepthWithoutDuplicateDoseSafetySections() throws {
        let peptide = try XCTUnwrap(PeptideCatalog.build().first { $0.slug == "semaglutide" })
        let dossier = PeptideDossier.make(for: peptide)
        let titles = dossier.sections.map(\.title)

        XCTAssertGreaterThanOrEqual(dossier.sections.map(\.body).joined(separator: " ").count, 900)
        XCTAssertTrue(dossier.sections.contains { $0.title == "Evidence Quality" })
        XCTAssertTrue(dossier.sections.contains { $0.title == "What To Track" })
        XCTAssertTrue(dossier.sections.contains { $0.body.localizedCaseInsensitiveContains("source") })
        XCTAssertTrue(dossier.summary.localizedCaseInsensitiveContains("weight loss"))
        XCTAssertFalse(dossier.summary.localizedCaseInsensitiveContains("weightloss"))
        XCTAssertTrue(titles.contains("Dose & Safety"))
        XCTAssertFalse(titles.contains("Published Dose Context"))
        XCTAssertFalse(titles.contains("Dose Context"))
        XCTAssertFalse(titles.contains("Route / Form"))
        XCTAssertFalse(titles.contains("Safety Notes"))
    }

    func testDexFilterControlsAvoidDelayedMainQueueHops() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let listURL = repositoryURL.appendingPathComponent("PeptideBible/Views/Encyclopedia/PeptideListView.swift")
        let source = try String(contentsOf: listURL, encoding: .utf8)

        XCTAssertFalse(source.contains("DispatchQueue.main.asyncAfter"), "Dex filter Done/Clear should not wait on delayed main-queue hops.")
        XCTAssertFalse(source.contains("DispatchQueue.main.async {"), "Dex filter Clear should update synchronously with animations disabled.")
    }

    func testDexResultsUseLazyRenderingForFilterClears() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let listURL = repositoryURL.appendingPathComponent("PeptideBible/Views/Encyclopedia/PeptideListView.swift")
        let source = try String(contentsOf: listURL, encoding: .utf8)

        XCTAssertTrue(
            source.contains("LazyVStack(spacing: 0)"),
            "Dex results should lazy-render so clearing filters back to the full library does not rebuild every row during the tap."
        )
    }

    func testSlideUpResearchAndMembershipFlowsUseFullScreenPresentation() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let detailURL = repositoryURL.appendingPathComponent("PeptideBible/Views/Encyclopedia/PeptideDetailView.swift")
        let labURL = repositoryURL.appendingPathComponent("PeptideBible/Views/SecretLab/SecretLabView.swift")
        let detailSource = try String(contentsOf: detailURL, encoding: .utf8)
        let labSource = try String(contentsOf: labURL, encoding: .utf8)

        XCTAssertTrue(detailSource.contains(".fullScreenCover(isPresented: $showFullBrief)"), "Detailed Brief should fully cover the previous screen.")
        XCTAssertTrue(detailSource.contains(".fullScreenCover(isPresented: $showBibliography)"), "Sources should fully cover the previous screen.")
        XCTAssertTrue(detailSource.contains(".fullScreenCover(isPresented: $showPaywall)"), "Membership opened from peptide detail should fully cover the previous screen.")
        XCTAssertTrue(labSource.contains(".fullScreenCover(isPresented: $showPaywall)"), "Secret Lab membership should fully cover the previous screen.")
    }

    func testTrackerRegressionSurfacesPremiumPlanAndDoseContext() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let journeyURL = repositoryURL.appendingPathComponent("PeptideBible/Views/Journey/JourneyHomeView.swift")
        let source = try String(contentsOf: journeyURL, encoding: .utf8)

        XCTAssertTrue(source.contains("Tracker logs are premium"), "Free users should see an explicit premium state for tracker logs instead of an empty tracker.")
        XCTAssertTrue(source.contains("Unlock Peptide Pass"), "The premium log state should offer a clear upgrade path.")
        XCTAssertTrue(source.contains("missingPlanMessage = \"No saved plan is connected"), "Open Plan should show a clear fallback when an entry is not connected to a plan.")
        XCTAssertTrue(source.contains("Text(entry.itemName)"), "Scheduled dose rows should show the tracked item name.")
        XCTAssertTrue(source.contains("Text(log.peptideName.isEmpty ? \"Entry\" : log.peptideName)"), "Manual log rows should show the selected peptide/item name when one was saved.")
        XCTAssertTrue(source.contains("Text(\"Paused\")"), "Paused planned doses should show a visible paused state.")
        XCTAssertFalse(
            source.contains("DispatchQueue.main.async {\n            showPlanWizard = true"),
            "Opening the plan wizard should not be queued onto a later main-loop tick."
        )
    }

    func testPlanWizardDexPickerOnlyAppearsForPeptideItems() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let journeyURL = repositoryURL.appendingPathComponent("PeptideBible/Views/Journey/JourneyHomeView.swift")
        let source = try String(contentsOf: journeyURL, encoding: .utf8)

        XCTAssertTrue(source.contains("if itemType == .peptide"), "The Dex peptide picker should be gated behind the peptide item type.")
        XCTAssertTrue(source.contains("Picker(\"Peptide source\""), "Peptide plans should still allow Dex/manual source selection.")
        XCTAssertTrue(source.contains("Picker(\"Choose peptide\""), "Peptide plans should still expose the alphabetized Dex picker.")
        let itemTypeChangeRange = try XCTUnwrap(source.range(of: ".onChange(of: itemType)"))
        let itemTypeChangeBlock = String(source[itemTypeChangeRange.lowerBound...].prefix(240))
        XCTAssertTrue(itemTypeChangeBlock.contains("if newType != .peptide"), "Switching away from peptide should collapse the Dex-specific picker state.")
        XCTAssertTrue(itemTypeChangeBlock.contains("itemSource = .manual"), "Switching away from peptide should reset the Dex-specific source state.")
    }

    func testInjectionSiteInstructionRemainsCentered() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let injectionURL = repositoryURL.appendingPathComponent("PeptideBible/Views/Journey/InjectionSiteMapView.swift")
        let source = try String(contentsOf: injectionURL, encoding: .utf8)
        let instructionRange = try XCTUnwrap(source.range(of: "Tap a shaded zone to review placement and recent usage"))
        let instructionBlock = String(source[instructionRange.lowerBound...].prefix(500))

        XCTAssertTrue(instructionBlock.contains(".multilineTextAlignment(.center)"))
        XCTAssertTrue(instructionBlock.contains(".frame(maxWidth: .infinity, alignment: .center)"))
    }

    func testForegroundTrackerNotificationsArePresented() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let notificationURL = repositoryURL.appendingPathComponent("PeptideBible/Services/NotificationService.swift")
        let source = try String(contentsOf: notificationURL, encoding: .utf8)

        XCTAssertTrue(source.contains("UNUserNotificationCenterDelegate"))
        XCTAssertTrue(source.contains("willPresent notification"))
        XCTAssertTrue(source.contains(".banner"))
        XCTAssertTrue(source.contains(".sound"))
    }

    func testTrackerNotificationsCarryLockScreenVisibilityMetadata() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let notificationURL = repositoryURL.appendingPathComponent("PeptideBible/Services/NotificationService.swift")
        let source = try String(contentsOf: notificationURL, encoding: .utf8)
        let reminderRange = try XCTUnwrap(source.range(of: "func scheduleScheduledDoseNotification"))
        let reminderBlock = String(source[reminderRange.lowerBound...].prefix(2_400))

        XCTAssertTrue(source.contains("options.insert(.timeSensitive)"), "Tracker reminders should request time-sensitive authorization where supported.")
        XCTAssertTrue(reminderBlock.contains("content.interruptionLevel = .timeSensitive"), "Due reminders should be configured as time-sensitive to survive Focus and Lock Screen settings where the user allows it.")
        XCTAssertTrue(reminderBlock.contains("content.relevanceScore = 1.0"))
        XCTAssertTrue(reminderBlock.contains("content.summaryArgument"), "Notification Center grouped reminders need a readable summary argument.")
        XCTAssertTrue(reminderBlock.contains("content.subtitle"), "Lock Screen reminders should show item context even before expanding the notification.")
        XCTAssertTrue(reminderBlock.contains("content.badge"), "Due reminders should visibly mark that an intake is waiting.")
    }

    func testLearnDexNavigationUsesReusableTrigger() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let peptideURL = repositoryURL.appendingPathComponent("PeptideBible/Models/Peptide.swift")
        let contentURL = repositoryURL.appendingPathComponent("PeptideBible/App/ContentView.swift")
        let listURL = repositoryURL.appendingPathComponent("PeptideBible/Views/Encyclopedia/PeptideListView.swift")
        let peptideSource = try String(contentsOf: peptideURL, encoding: .utf8)
        let contentSource = try String(contentsOf: contentURL, encoding: .utf8)
        let listSource = try String(contentsOf: listURL, encoding: .utf8)

        XCTAssertTrue(peptideSource.contains("var navigationTick"))
        XCTAssertTrue(peptideSource.contains("navigationTick = UUID()"))
        XCTAssertTrue(contentSource.contains(".onChange(of: dexNavigation.navigationTick)"))
        XCTAssertTrue(listSource.contains(".onChange(of: dexNavigation.navigationTick)"))
    }

    func testTrackerControlsUseAccessibleHitAreasAndLabels() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let journeyURL = repositoryURL.appendingPathComponent("PeptideBible/Views/Journey/JourneyHomeView.swift")
        let source = try String(contentsOf: journeyURL, encoding: .utf8)

        XCTAssertTrue(source.contains(".accessibilityLabel(\"Previous day\")"))
        XCTAssertTrue(source.contains(".accessibilityLabel(\"Next day\")"))
        XCTAssertTrue(source.contains("Plan actions for \\(plan.itemName)"))
        XCTAssertTrue(source.contains("Scheduled dose actions for \\(entry.itemName)"))
        XCTAssertTrue(source.contains("Open paused plan actions for \\(entry.itemName)"))
        XCTAssertTrue(source.contains("minWidth: 44, minHeight: 44"), "Compact tracker controls need 44pt touch targets.")
    }

    func testTrackerQuickToolCardsResistLargeTypeWrapping() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let journeyURL = repositoryURL.appendingPathComponent("PeptideBible/Views/Journey/JourneyHomeView.swift")
        let source = try String(contentsOf: journeyURL, encoding: .utf8)
        let stripRange = try XCTUnwrap(source.range(of: "private var trackerToolStrip"))
        let stripBlock = String(source[stripRange.lowerBound...].prefix(900))
        let cardRange = try XCTUnwrap(source.range(of: "private func quickToolCard"))
        let cardEnd = try XCTUnwrap(source[cardRange.lowerBound...].range(of: "private var recurringPlanPrompt"))
        let cardBlock = String(source[cardRange.lowerBound..<cardEnd.lowerBound])

        XCTAssertTrue(stripBlock.contains("HStack(spacing:"), "Tracker quick tools should remain one compact row instead of becoming oversized cards.")
        XCTAssertFalse(stripBlock.contains("LazyVGrid(columns: [GridItem(.adaptive(minimum: 104)"), "The tracker shortcut row should not use adaptive columns that squeeze labels into broken words.")
        XCTAssertTrue(cardBlock.contains("HStack(spacing:"), "Tracker quick tools should use icon + short label pills so labels do not split into one-character columns.")
        XCTAssertTrue(cardBlock.contains(".lineLimit(1)"))
        XCTAssertTrue(cardBlock.contains(".minimumScaleFactor("), "Tracker quick tool labels need a scale fallback for larger Dynamic Type.")
        XCTAssertTrue(cardBlock.contains(".dynamicTypeSize(...DynamicTypeSize.large)"), "Tiny dashboard controls should cap their own Dynamic Type growth so Diary/Sites/Metrics stay readable.")
        XCTAssertFalse(cardBlock.contains("Text(subtitle)"), "Secondary subtitles caused Calendar/Rotation/Trends to wrap into broken words on small screens.")
    }

    func testPlanWizardSavesSynchronouslyAndDefaultsRemindersOn() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let journeyURL = repositoryURL.appendingPathComponent("PeptideBible/Views/Journey/JourneyHomeView.swift")
        let source = try String(contentsOf: journeyURL, encoding: .utf8)
        let sheetRange = try XCTUnwrap(source.range(of: ".sheet(isPresented: $showPlanWizard"))
        let sheetBlock = String(source[sheetRange.lowerBound...].prefix(1_000))
        let wizardRange = try XCTUnwrap(source.range(of: "private struct SupplementPlanWizardView"))
        let wizardBlock = String(source[wizardRange.lowerBound...].prefix(9_500))

        XCTAssertTrue(source.contains("private func persistTrackerPlan(item: TrackableItem, plan: DosePlan)"), "Plan creation should have one synchronous persistence path.")
        XCTAssertTrue(sheetBlock.contains("persistTrackerPlan(item: item, plan: plan)"), "Creating a plan should insert and generate entries before the sheet disappears.")
        XCTAssertFalse(sheetBlock.contains("requestPermission"), "Plan creation should not wait on an async permission request before saving/generating the plan.")
        XCTAssertTrue(wizardBlock.contains("@State private var notificationsEnabled = true"), "New tracker plans should default reminders on.")
        XCTAssertTrue(wizardBlock.contains("Default injection site"), "Recurring SC/IM plans should expose injection-site selection clearly.")
        XCTAssertTrue(source.contains("if !dexOptions.contains(where: { $0.slug == selectedDexSlug }), let first = dexOptions.first"), "The wizard should not overwrite a template peptide with the first Dex option on appear.")
    }

    func testTrackerDashboardRowsHaveDensityGuardsForLargeFonts() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let journeyURL = repositoryURL.appendingPathComponent("PeptideBible/Views/Journey/JourneyHomeView.swift")
        let source = try String(contentsOf: journeyURL, encoding: .utf8)
        let summaryRange = try XCTUnwrap(source.range(of: "private var todaySummaryCard"))
        let summaryBlock = String(source[summaryRange.lowerBound...].prefix(4_800))
        let planRange = try XCTUnwrap(source.range(of: "private func planCard"))
        let planBlock = String(source[planRange.lowerBound...].prefix(3_900))
        let scheduledRange = try XCTUnwrap(source.range(of: "private func scheduledDoseRow"))
        let scheduledBlock = String(source[scheduledRange.lowerBound...].prefix(4_200))

        XCTAssertTrue(summaryBlock.contains(".dynamicTypeSize(...DynamicTypeSize.accessibility2)"), "Today card should keep larger text readable without blowing up the dashboard.")
        XCTAssertTrue(summaryBlock.contains(".minimumScaleFactor(0.74)"), "The Today status headline needs a fallback for long item names.")
        XCTAssertTrue(planBlock.contains(".lineLimit(2)"), "Plan details should wrap to two lines instead of compressing into unreadable text.")
        XCTAssertTrue(planBlock.contains(".dynamicTypeSize(...DynamicTypeSize.accessibility2)"), "Active plan rows need a local Dynamic Type guard.")
        XCTAssertTrue(scheduledBlock.contains(".lineLimit(2)"), "Scheduled dose details should wrap when dose, route, and injection site are long.")
        XCTAssertTrue(scheduledBlock.contains(".minimumScaleFactor(0.8)"), "Scheduled dose rows need a scale fallback for compact tracker cards.")
    }

    func testInjectionSiteRotationListMatchesVisibleBodySide() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let injectionURL = repositoryURL.appendingPathComponent("PeptideBible/Views/Journey/InjectionSiteMapView.swift")
        let source = try String(contentsOf: injectionURL, encoding: .utf8)
        let rotationRange = try XCTUnwrap(source.range(of: "private var rotationList"))
        let rotationBlock = String(source[rotationRange.lowerBound...].prefix(1_900))

        XCTAssertTrue(rotationBlock.contains("InjectionSite.sites(for: view)"), "Front view should not list back/glute sites, and back view should not list front sites.")
        XCTAssertTrue(source.contains(".onChange(of: view)"), "Switching front/back should clear a selected site that belongs to the previous side.")
        XCTAssertTrue(source.contains("var bodyView: InjectionSiteMapView.BodyView"))
    }

    func testDoseSafetyCardUsesOneCanonicalTileSet() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let detailURL = repositoryURL.appendingPathComponent("PeptideBible/Views/Encyclopedia/PeptideDetailView.swift")
        let source = try String(contentsOf: detailURL, encoding: .utf8)
        let actionableRange = try XCTUnwrap(source.range(of: "private var safetyUsageSnapshotCard"))
        let actionableBlock = String(source[actionableRange.lowerBound...].prefix(1_700))
        let limitedRange = try XCTUnwrap(source.range(of: "private var sourceLimitedSafetyCard"))
        let limitedBlock = String(source[limitedRange.lowerBound...].prefix(2_200))

        for label in ["Source amount", "Schedule", "Cycle guide", "Route / form", "Side effects", "Warnings"] {
            XCTAssertTrue(actionableBlock.contains(label), "Actionable Dose & Safety card should include \(label).")
            XCTAssertTrue(limitedBlock.contains(label), "Source-limited Dose & Safety card should still show the same \(label) slot.")
        }
        XCTAssertFalse(actionableBlock.contains("if let cycle"), "Cycle guide should have a fallback instead of disappearing on some peptide cards.")
    }

    func testBuild89DoseSafetySubheadersUseOneSharedFontToken() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let detailURL = repositoryURL.appendingPathComponent("PeptideBible/Views/Encyclopedia/PeptideDetailView.swift")
        let source = try String(contentsOf: detailURL, encoding: .utf8)
        let snapshotRange = try XCTUnwrap(source.range(of: "private func snapshotTile"))
        let snapshotBlock = String(source[snapshotRange.lowerBound...].prefix(1_700))

        XCTAssertTrue(source.contains("private var doseSafetySubheaderFont"), "Dose & Safety tiles should use one shared subheader font token.")
        XCTAssertTrue(snapshotBlock.contains(".font(doseSafetySubheaderFont)"), "Every Dose & Safety tile, including Side Effects, should render with the same subheader style.")
        XCTAssertTrue(snapshotBlock.contains(".lineLimit(1)"), "Dose & Safety tile labels should stay compact and use one consistent subheader line.")
        XCTAssertFalse(snapshotBlock.contains("title == \"Side effects\""), "Side Effects should not have a special font branch.")
    }

    func testBuild89PrimaryPageHeadersAreReadableButStillProtectedFromOrphans() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let listURL = repositoryURL.appendingPathComponent("PeptideBible/Views/Encyclopedia/PeptideListView.swift")
        let contentURL = repositoryURL.appendingPathComponent("PeptideBible/App/ContentView.swift")
        let listSource = try String(contentsOf: listURL, encoding: .utf8)
        let contentSource = try String(contentsOf: contentURL, encoding: .utf8)

        XCTAssertTrue(listSource.contains("PBType.sans(27, weight: .heavy, relativeTo: .title2)"), "Dex header should be a bit larger than the over-corrected V89 size.")
        XCTAssertTrue(contentSource.contains("PBType.sans(26, weight: .heavy, relativeTo: .title2)"), "Learn header should be a bit larger than the over-corrected V89 size.")
        XCTAssertTrue(listSource.contains(".minimumScaleFactor(0.72)"))
        XCTAssertTrue(contentSource.contains(".minimumScaleFactor(0.72)"))
        XCTAssertTrue(listSource.contains(".allowsTightening(true)"))
        XCTAssertTrue(contentSource.contains(".allowsTightening(true)"))
    }

    func testDexClearControlHasVisibleTouchablePill() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let listURL = repositoryURL.appendingPathComponent("PeptideBible/Views/Encyclopedia/PeptideListView.swift")
        let source = try String(contentsOf: listURL, encoding: .utf8)
        let activeRange = try XCTUnwrap(source.range(of: "private var activeStateRow"))
        let activeBlock = String(source[activeRange.lowerBound...].prefix(2_000))

        XCTAssertTrue(activeBlock.contains("xmark.circle.fill"))
        XCTAssertTrue(activeBlock.contains(".frame(width: 76, height: 38)"), "Clear needs a real visible hit target, not tiny text tucked into the top edge.")
        XCTAssertTrue(activeBlock.contains(".layoutPriority(1)"), "Clear should keep its own layout space beside active filter chips.")
        XCTAssertTrue(activeBlock.contains("accessibilityLabel(\"Clear filters\")"))
        XCTAssertTrue(source.contains("214"), "The list spacer should account for the taller large-type sticky header.")
    }

    func testBuild74TextCapsPreventOversizedDexAndLearnLabels() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let appURL = repositoryURL.appendingPathComponent("PeptideBible")
        let contentSource = try String(contentsOf: appURL.appendingPathComponent("App/ContentView.swift"), encoding: .utf8)
        let listSource = try String(contentsOf: appURL.appendingPathComponent("Views/Encyclopedia/PeptideListView.swift"), encoding: .utf8)
        let detailSource = try String(contentsOf: appURL.appendingPathComponent("Views/Encyclopedia/PeptideDetailView.swift"), encoding: .utf8)
        let paywallSource = try String(contentsOf: appURL.appendingPathComponent("Views/Subscription/PaywallView.swift"), encoding: .utf8)

        XCTAssertTrue(contentSource.contains("LearnView { request in"))
        XCTAssertTrue(contentSource.contains("selectedTab = .peptideDex"), "Learn-to-Dex routing should explicitly switch tabs after setting the matching request.")
        XCTAssertTrue(contentSource.contains("onOpenDex(dexRequest)"))
        XCTAssertTrue(contentSource.contains(".dynamicTypeSize(...DynamicTypeSize.large)"), "Learn should cap display text before tabs collapse under larger accessibility settings.")

        XCTAssertTrue(listSource.contains("PBType.sans(21, weight: .heavy"), "Dex peptide names should be compact enough to avoid cut-off rows.")
        XCTAssertFalse(listSource.contains("PBType.sans(24, weight: .heavy))\n                            .tracking(-0.35)"))
        XCTAssertTrue(listSource.contains("Text(\"Explore rankings\")"), "Explore rankings needs a readable section header, not a tiny micro label.")
        XCTAssertTrue(listSource.contains(".dynamicTypeSize(...DynamicTypeSize.xLarge)"))

        XCTAssertTrue(detailSource.contains("PBType.sans(28, weight: .heavy"), "Detail hero names should stay compact enough to avoid large-type header clipping.")
        XCTAssertTrue(detailSource.contains("\"Verify first\""), "Verification status should avoid awkward hyphenation in narrow aside labels.")
        XCTAssertTrue(detailSource.contains(".dynamicTypeSize(...DynamicTypeSize.xLarge)"))

        XCTAssertTrue(paywallSource.contains("PBType.sans(21, weight: .heavy"), "Secret Lab hero-card line should not be a 26pt orphan-prone heading.")
        XCTAssertFalse(paywallSource.contains("See frontier signals before they trend.\")\n                            .font(PBType.sans(26"))
        XCTAssertTrue(paywallSource.contains(".dynamicTypeSize(...DynamicTypeSize.xLarge)"))
    }

    func testCodexTaskPolishChecklistIsComplete() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let appURL = repositoryURL.appendingPathComponent("PeptideBible")
        let swiftFiles = try XCTUnwrap(
            FileManager.default.enumerator(at: appURL, includingPropertiesForKeys: nil)?
                .compactMap { $0 as? URL }
                .filter { $0.pathExtension == "swift" }
        )
        let allSource = try swiftFiles
            .map { try String(contentsOf: $0, encoding: .utf8) }
            .joined(separator: "\n")

        let blockedFragments = [
            "PBColors",
            "PBFont",
            "ADD TO PERSONAL LOG",
            "Personal log prompts.",
            "Create plans from Stack",
            "Use Stack for site rotation",
            "Added to your stack",
            "Talked about"
        ]
        let findings = blockedFragments.filter { allSource.contains($0) }
        XCTAssertTrue(findings.isEmpty, "Retired copy and legacy token names should be fully removed: \(findings)")

        let journeyURL = appURL.appendingPathComponent("Views/Journey/JourneyHomeView.swift")
        let journeySource = try String(contentsOf: journeyURL, encoding: .utf8)
        let rawCornerRadius = try NSRegularExpression(pattern: #"cornerRadius:\s*(12|14|16|18|22|28)\b"#)
        XCTAssertEqual(
            rawCornerRadius.numberOfMatches(in: journeySource, range: NSRange(journeySource.startIndex..<journeySource.endIndex, in: journeySource)),
            0,
            "JourneyHomeView should use PB.Radius tokens for common launch radii."
        )
        XCTAssertGreaterThanOrEqual(
            journeySource.components(separatedBy: "minWidth: 44, minHeight: 44").count - 1,
            6,
            "Compact Journey controls should expose 44pt hit areas."
        )

        let typographyURL = appURL.appendingPathComponent("Theme/Typography.swift")
        let typographySource = try String(contentsOf: typographyURL, encoding: .utf8)
        XCTAssertGreaterThanOrEqual(
            allSource.components(separatedBy: "pbMonoDynamicType()").count - 1,
            8,
            "Mono eyebrow and micro labels should apply the Dynamic Type cap beyond the shared components."
        )
        XCTAssertTrue(typographySource.contains("UIFontMetrics(forTextStyle:"))

        let accessibilityTargets = [
            "App/ContentView.swift",
            "Views/Encyclopedia/PeptideListView.swift",
            "Views/SecretLab/SecretLabView.swift",
            "Views/Onboarding/GetStartedView.swift",
            "Views/Settings/SettingsView.swift"
        ]
        for relativePath in accessibilityTargets {
            let source = try String(contentsOf: appURL.appendingPathComponent(relativePath), encoding: .utf8)
            XCTAssertTrue(source.contains(".accessibilityLabel("), "\(relativePath) should include explicit accessibility labels for key controls.")
        }
    }

    func testNotificationSchedulingRequestsPermissionBeforeCreatingDoseReminders() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let notificationURL = repositoryURL.appendingPathComponent("PeptideBible/Services/NotificationService.swift")
        let source = try String(contentsOf: notificationURL, encoding: .utf8)
        let scheduleRange = try XCTUnwrap(source.range(of: "func scheduleNotifications(for plan: DosePlan"))
        let scheduleBlock = String(source[scheduleRange.lowerBound...].prefix(1_800))

        XCTAssertTrue(scheduleBlock.contains("getNotificationSettings"))
        XCTAssertTrue(scheduleBlock.contains("requestAuthorization"))
        XCTAssertTrue(scheduleBlock.contains(".notDetermined"))
        XCTAssertTrue(scheduleBlock.contains(".authorized"))
    }

    func testTrackerNotificationsUsePreciseTriggersAndMetadata() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let notificationURL = repositoryURL.appendingPathComponent("PeptideBible/Services/NotificationService.swift")
        let source = try String(contentsOf: notificationURL, encoding: .utf8)
        let reminderRange = try XCTUnwrap(source.range(of: "func scheduleScheduledDoseNotification"))
        let reminderBlock = String(source[reminderRange.lowerBound...].prefix(1_800))

        XCTAssertTrue(reminderBlock.contains("content.userInfo"), "Scheduled tracker reminders should carry plan and entry metadata for reliable debugging/navigation.")
        XCTAssertTrue(source.contains("UNTimeIntervalNotificationTrigger(timeInterval:"), "Near-term reminders should not fall into the past by matching only hour/minute calendar components.")
        XCTAssertTrue(source.contains(".year, .month, .day, .hour, .minute, .second"), "Calendar reminders should preserve the exact selected time.")
        XCTAssertTrue(source.contains("pendingTrackerNotificationCount(planID:"), "Tests and QA should be able to inspect pending tracker reminder requests.")
    }

    func testBuild76TrackerNotificationsUsePersistentActionableCategories() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let notificationURL = repositoryURL.appendingPathComponent("PeptideBible/Services/NotificationService.swift")
        let source = try String(contentsOf: notificationURL, encoding: .utf8)

        XCTAssertTrue(source.contains("identifier: TrackerNotificationID.takenAction"), "Due-dose reminders should expose a Taken action.")
        XCTAssertTrue(source.contains("identifier: TrackerNotificationID.skippedAction"), "Due-dose reminders should expose a Skip action.")
        XCTAssertTrue(source.contains("setNotificationCategories"), "Tracker reminder actions must be registered with iOS.")
        XCTAssertTrue(source.contains("content.threadIdentifier"), "Tracker reminders should be grouped so they remain understandable in Notification Center.")
        XCTAssertTrue(source.contains("content.targetContentIdentifier"), "Tracker reminders should carry an entry target for reliable notification routing.")
    }

    func testBuild76DexAndDetailTextAvoidLargeTypeTruncation() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let listURL = repositoryURL.appendingPathComponent("PeptideBible/Views/Encyclopedia/PeptideListView.swift")
        let rowURL = repositoryURL.appendingPathComponent("PeptideBible/Views/Encyclopedia/PeptideRowView.swift")
        let detailURL = repositoryURL.appendingPathComponent("PeptideBible/Views/Encyclopedia/PeptideDetailView.swift")
        let listSource = try String(contentsOf: listURL, encoding: .utf8)
        let rowSource = try String(contentsOf: rowURL, encoding: .utf8)
        let detailSource = try String(contentsOf: detailURL, encoding: .utf8)

        XCTAssertTrue(listSource.contains("Text(\"Find any peptide \")"), "Dex hero should use one wrapping headline so the final word cannot become a stranded standalone line.")
        XCTAssertTrue(listSource.contains("Text(\"fast.\")"))
        XCTAssertTrue(listSource.contains(".minimumScaleFactor(0.74)"), "Dex hero should scale down under larger accessibility text instead of clipping or orphaning words.")
        XCTAssertTrue(listSource.contains(".frame(maxWidth: .infinity, alignment: .leading)"), "Dex hero should get the full content width instead of sharing a cramped row with action buttons.")
        XCTAssertTrue(listSource.contains(".lineLimit(3)"), "Dex result names should have room for long peptide names.")
        XCTAssertTrue(rowSource.contains(".lineLimit(2)"), "Legacy peptide rows should not force long names into a single truncated line.")
        XCTAssertTrue(detailSource.contains(".lineLimit(2)") && detailSource.contains(".fixedSize(horizontal: false, vertical: true)"), "Detail stat/chip copy should be allowed to wrap vertically instead of truncating.")
    }

    func testBuild79SecretLabTabsAvoidAnimatedFullListRefreshLag() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let labURL = repositoryURL.appendingPathComponent("PeptideBible/Views/SecretLab/SecretLabView.swift")
        let source = try String(contentsOf: labURL, encoding: .utf8)

        XCTAssertTrue(source.contains("withTransaction(transaction)"), "Lab filter taps should update state without implicit animation jank.")
        XCTAssertTrue(source.contains("filter != item"), "Tapping the already selected Lab tab should be a no-op.")
        XCTAssertTrue(source.contains("catalog: catalog"), "Lab ranking rows should reuse the cached catalog instead of rebuilding the peptide database on every tab tap.")
        XCTAssertTrue(source.contains("private let peptidesByFilter"), "Lab tab result sets should be cached at view initialization instead of sorted during each tap redraw.")
        XCTAssertTrue(source.contains("private let rankedRowsByFilter"), "Lab ranked rows should be precomputed so Hype/Frontier/A-Z taps only switch visible data.")
        XCTAssertTrue(source.contains("signalList(title: filter.title, rows: currentRows)"), "The Lab body should render cached rows instead of ranking inside body.")
        XCTAssertFalse(source.contains("SecretLabRanking.rankedRows(from: filteredPeptides"), "Lab tab taps should not synchronously rank filtered peptides from body.")
    }

    func testBuild76DetailScrollAvoidsPerFrameTitleStateUpdates() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let detailURL = repositoryURL.appendingPathComponent("PeptideBible/Views/Encyclopedia/PeptideDetailView.swift")
        let source = try String(contentsOf: detailURL, encoding: .utf8)

        XCTAssertFalse(source.contains("@State private var scrollY"), "Peptide detail should not mutate scroll offset state on every scroll frame.")
        XCTAssertTrue(source.contains("guard shouldShowTitle != titleVisible else { return }"), "Sticky title visibility should update only when it crosses the threshold.")
    }

    func testBuild76LearnTabsUseStableEqualColumns() throws {
        let repositoryURL = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let contentURL = repositoryURL.appendingPathComponent("PeptideBible/App/ContentView.swift")
        let source = try String(contentsOf: contentURL, encoding: .utf8)

        XCTAssertTrue(source.contains("topicGridColumns"), "Learn tabs should use a named equal-column grid rather than ad hoc columns.")
        XCTAssertTrue(source.contains("GridItem(.flexible(minimum: 118)"), "Learn tabs should keep two stable columns on narrow devices.")
        XCTAssertTrue(source.contains(".frame(maxWidth: .infinity, minHeight: 44, maxHeight: 48, alignment: .center)"))
        XCTAssertTrue(source.contains(".dynamicTypeSize(...DynamicTypeSize.large)"))
    }
}
