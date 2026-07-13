import SwiftData
import XCTest
@testable import PeptideBible

final class JourneyStoreTests: XCTestCase {
    func testTrackerOtherTypeLabelAvoidsCustomSourceConfusion() {
        XCTAssertEqual(TrackableItemType.other.label, "Other item")
    }

    func testSupplementPlanDexPickerOptionsAreAlphabetized() {
        let options = SupplementPlanPickerOptions.dexPeptides(from: PeptideCatalog.build())
        let names = options.map(\.name)
        let sortedNames = names.sorted {
            $0.localizedStandardCompare($1) == .orderedAscending
        }

        XCTAssertFalse(options.isEmpty)
        XCTAssertEqual(names, sortedNames)
        XCTAssertTrue(names.contains("Semaglutide"))
    }

    func testDailySupplementPlanForEightWeeksCreatesFiftySixPlannedEntries() throws {
        let start = makeDate(year: 2026, month: 6, day: 1, hour: 8, minute: 0)
        let plan = DosePlan(
            itemName: "Creatine",
            itemTypeRaw: TrackableItemType.supplement.rawValue,
            doseAmount: "5",
            doseUnit: "g",
            scheduleTypeRaw: DoseScheduleType.daily.rawValue,
            startDate: start,
            durationWeeks: 8,
            reminderHour: 8,
            reminderMinute: 0
        )

        let entries = SupplementScheduleGenerator.entries(for: plan, calendar: fixedCalendar)

        XCTAssertEqual(entries.count, 56)
        XCTAssertTrue(entries.allSatisfy { fixedCalendar.component(.hour, from: $0.scheduledAt) == 8 })
        XCTAssertEqual(entries.first?.itemName, "Creatine")
        XCTAssertEqual(entries.first?.status, .planned)
    }

    func testEveryThreeDaysForEightWeeksCreatesCorrectDates() throws {
        let start = makeDate(year: 2026, month: 6, day: 1, hour: 9, minute: 30)
        let plan = DosePlan(
            itemName: "Testosterone",
            itemTypeRaw: TrackableItemType.trtHormone.rawValue,
            doseAmount: "0.3",
            doseUnit: "ml",
            scheduleTypeRaw: DoseScheduleType.everyNDays.rawValue,
            intervalDays: 3,
            startDate: start,
            durationWeeks: 8,
            reminderHour: 9,
            reminderMinute: 30
        )

        let entries = SupplementScheduleGenerator.entries(for: plan, calendar: fixedCalendar)

        XCTAssertEqual(entries.count, 19)
        XCTAssertEqual(entries.map { fixedCalendar.dateComponents([.day], from: start, to: $0.scheduledAt).day ?? -1 }.prefix(5), [0, 3, 6, 9, 12])
        XCTAssertTrue(entries.allSatisfy { fixedCalendar.component(.minute, from: $0.scheduledAt) == 30 })
    }

    func testWeeklyPlanForEightWeeksCreatesEightEntries() throws {
        let start = makeDate(year: 2026, month: 6, day: 1, hour: 10, minute: 0)
        let plan = DosePlan(
            itemName: "Vitamin D",
            itemTypeRaw: TrackableItemType.supplement.rawValue,
            doseAmount: "1",
            doseUnit: "capsule",
            scheduleTypeRaw: DoseScheduleType.weekly.rawValue,
            selectedWeekdays: [2],
            startDate: start,
            durationWeeks: 8,
            reminderHour: 10,
            reminderMinute: 0
        )

        let entries = SupplementScheduleGenerator.entries(for: plan, calendar: fixedCalendar)

        XCTAssertEqual(entries.count, 8)
        XCTAssertTrue(entries.allSatisfy { fixedCalendar.component(.weekday, from: $0.scheduledAt) == 2 })
    }

    func testMonthlyPlanForSixMonthsCreatesSixEntries() throws {
        let start = makeDate(year: 2026, month: 6, day: 5, hour: 7, minute: 15)
        let plan = DosePlan(
            itemName: "Medication",
            itemTypeRaw: TrackableItemType.medication.rawValue,
            doseAmount: "1",
            doseUnit: "tablet",
            scheduleTypeRaw: DoseScheduleType.monthly.rawValue,
            startDate: start,
            occurrenceLimit: 6,
            reminderHour: 7,
            reminderMinute: 15
        )

        let entries = SupplementScheduleGenerator.entries(for: plan, calendar: fixedCalendar)

        XCTAssertEqual(entries.count, 6)
        XCTAssertEqual(entries.map { fixedCalendar.component(.day, from: $0.scheduledAt) }, [5, 5, 5, 5, 5, 5])
    }

    func testMonthlyPlanForSixMonthDurationCreatesSixFirstOfMonthEntries() throws {
        let start = makeDate(year: 2026, month: 6, day: 1, hour: 11, minute: 0)
        let plan = DosePlan(
            itemName: "NAD+",
            itemTypeRaw: TrackableItemType.supplement.rawValue,
            doseAmount: "100",
            doseUnit: "mg",
            scheduleTypeRaw: DoseScheduleType.monthly.rawValue,
            startDate: start,
            durationMonths: 6,
            reminderHour: 11,
            reminderMinute: 0
        )

        let entries = SupplementScheduleGenerator.entries(for: plan, calendar: fixedCalendar)

        XCTAssertEqual(entries.count, 6)
        XCTAssertEqual(entries.map { fixedCalendar.component(.month, from: $0.scheduledAt) }, [6, 7, 8, 9, 10, 11])
        XCTAssertTrue(entries.allSatisfy { fixedCalendar.component(.day, from: $0.scheduledAt) == 1 })
    }

    func testOpenEndedDailyPlanUsesRollingNinetyDayWindow() throws {
        let start = makeDate(year: 2026, month: 6, day: 1, hour: 22, minute: 30)
        let plan = DosePlan(
            itemName: "Magnesium glycinate",
            itemTypeRaw: TrackableItemType.supplement.rawValue,
            doseAmount: "2",
            doseUnit: "capsules",
            scheduleTypeRaw: DoseScheduleType.daily.rawValue,
            startDate: start,
            reminderHour: 22,
            reminderMinute: 30
        )

        let entries = SupplementScheduleGenerator.entries(for: plan, calendar: fixedCalendar)

        XCTAssertEqual(entries.count, 90)
        XCTAssertEqual(entries.first?.scheduledAt, start)
        XCTAssertEqual(entries.last?.scheduledAt, fixedCalendar.date(byAdding: .day, value: 89, to: start))
    }

    func testEveryOtherDayThirtyDayMedicinePlanCreatesFifteenEntries() throws {
        let start = makeDate(year: 2026, month: 6, day: 1, hour: 8, minute: 0)
        let plan = DosePlan(
            itemName: "Custom medicine",
            itemTypeRaw: TrackableItemType.medication.rawValue,
            doseAmount: "1",
            doseUnit: "tablet",
            scheduleTypeRaw: DoseScheduleType.everyNDays.rawValue,
            intervalDays: 2,
            startDate: start,
            endDate: fixedCalendar.date(byAdding: .day, value: 29, to: start),
            reminderHour: 8,
            reminderMinute: 0
        )

        let entries = SupplementScheduleGenerator.entries(for: plan, calendar: fixedCalendar)

        XCTAssertEqual(entries.count, 15)
        XCTAssertEqual(entries.map { fixedCalendar.dateComponents([.day], from: start, to: $0.scheduledAt).day ?? -1 }.prefix(4), [0, 2, 4, 6])
    }

    func testGenericOneOffMedicationLogDoesNotCreatePlanOrScheduledEntries() throws {
        let context = try makeModelContext()
        let at = makeDate(year: 2026, month: 6, day: 1, hour: 14, minute: 0)

        JourneyStore.recordDose(
            peptideID: "one-off-ibuprofen",
            peptideName: "Ibuprofen",
            dose: "200 mg",
            route: "Oral",
            site: nil,
            notes: "Mild headache, improved after 1 hour.",
            at: at,
            calendar: fixedCalendar,
            modelContext: context
        )

        let logs = try context.fetch(FetchDescriptor<DoseLog>())
        let plans = try context.fetch(FetchDescriptor<DosePlan>())
        let entries = try context.fetch(FetchDescriptor<ScheduledDoseEntry>())
        XCTAssertEqual(logs.count, 1)
        XCTAssertEqual(logs[0].peptideName, "Ibuprofen")
        XCTAssertEqual(logs[0].route, "Oral")
        XCTAssertEqual(plans.count, 0)
        XCTAssertEqual(entries.count, 0)
    }

    func testTenQaTrackerScenariosCreateExpectedSchedules() throws {
        let start = makeDate(year: 2026, month: 6, day: 1, hour: 9, minute: 0)
        let cases: [(name: String, plan: DosePlan, expectedCount: Int, weekdays: Set<Int>?)] = [
            (
                "weekly TRT",
                DosePlan(itemName: "Testosterone cypionate", itemTypeRaw: TrackableItemType.trtHormone.rawValue, doseAmount: "100", doseUnit: "mg", scheduleTypeRaw: DoseScheduleType.weekly.rawValue, selectedWeekdays: [2], startDate: start, durationWeeks: 8, reminderHour: 9, reminderMinute: 0, notificationEnabled: true),
                8,
                [2]
            ),
            (
                "twice-weekly tirzepatide",
                DosePlan(itemName: "Tirzepatide", itemTypeRaw: TrackableItemType.medication.rawValue, doseAmount: "5", doseUnit: "mg", scheduleTypeRaw: DoseScheduleType.weekly.rawValue, selectedWeekdays: [2, 5], startDate: makeDate(year: 2026, month: 6, day: 1, hour: 8, minute: 0), durationWeeks: 12, reminderHour: 8, reminderMinute: 0, notificationEnabled: true),
                24,
                [2, 5]
            ),
            (
                "daily creatine",
                DosePlan(itemName: "Creatine monohydrate", itemTypeRaw: TrackableItemType.supplement.rawValue, doseAmount: "5", doseUnit: "g", scheduleTypeRaw: DoseScheduleType.daily.rawValue, startDate: makeDate(year: 2026, month: 6, day: 1, hour: 7, minute: 30), durationWeeks: 8, reminderHour: 7, reminderMinute: 30, notificationEnabled: true),
                56,
                nil
            ),
            (
                "every 3 days BPC-157",
                DosePlan(itemName: "BPC-157", itemTypeRaw: TrackableItemType.peptide.rawValue, doseAmount: "250", doseUnit: "mcg", scheduleTypeRaw: DoseScheduleType.everyNDays.rawValue, intervalDays: 3, startDate: makeDate(year: 2026, month: 6, day: 1, hour: 21, minute: 0), durationWeeks: 6, reminderHour: 21, reminderMinute: 0, notificationEnabled: true),
                14,
                nil
            ),
            (
                "weekly vitamin D",
                DosePlan(itemName: "Vitamin D3", itemTypeRaw: TrackableItemType.supplement.rawValue, doseAmount: "1", doseUnit: "capsule", scheduleTypeRaw: DoseScheduleType.weekly.rawValue, selectedWeekdays: [1], startDate: start, durationWeeks: 12, reminderHour: 10, reminderMinute: 0, notificationEnabled: true),
                12,
                [1]
            ),
            (
                "open-ended magnesium",
                DosePlan(itemName: "Magnesium glycinate", itemTypeRaw: TrackableItemType.supplement.rawValue, doseAmount: "2", doseUnit: "capsules", scheduleTypeRaw: DoseScheduleType.daily.rawValue, startDate: makeDate(year: 2026, month: 6, day: 1, hour: 22, minute: 30), reminderHour: 22, reminderMinute: 30, notificationEnabled: true),
                90,
                nil
            ),
            (
                "custom weekday TB-500",
                DosePlan(itemName: "TB-500", itemTypeRaw: TrackableItemType.peptide.rawValue, doseAmount: "2", doseUnit: "mg", scheduleTypeRaw: DoseScheduleType.weekly.rawValue, selectedWeekdays: [3, 6], startDate: start, durationWeeks: 4, reminderHour: 18, reminderMinute: 0, notificationEnabled: true),
                8,
                [3, 6]
            ),
            (
                "monthly NAD+",
                DosePlan(itemName: "NAD+", itemTypeRaw: TrackableItemType.supplement.rawValue, doseAmount: "100", doseUnit: "mg", scheduleTypeRaw: DoseScheduleType.monthly.rawValue, startDate: makeDate(year: 2026, month: 6, day: 1, hour: 11, minute: 0), durationMonths: 6, reminderHour: 11, reminderMinute: 0, notificationEnabled: true),
                6,
                nil
            ),
            (
                "every other day custom medicine",
                DosePlan(itemName: "Custom medicine", itemTypeRaw: TrackableItemType.medication.rawValue, doseAmount: "1", doseUnit: "tablet", scheduleTypeRaw: DoseScheduleType.everyNDays.rawValue, intervalDays: 2, startDate: makeDate(year: 2026, month: 6, day: 1, hour: 8, minute: 0), endDate: fixedCalendar.date(byAdding: .day, value: 29, to: makeDate(year: 2026, month: 6, day: 1, hour: 8, minute: 0)), reminderHour: 8, reminderMinute: 0, notificationEnabled: true),
                15,
                nil
            )
        ]

        for scenario in cases {
            let entries = SupplementScheduleGenerator.entries(for: scenario.plan, calendar: fixedCalendar)
            XCTAssertEqual(entries.count, scenario.expectedCount, scenario.name)
            XCTAssertTrue(entries.allSatisfy { $0.notificationID?.contains(scenario.plan.planID) == true }, scenario.name)
            if let weekdays = scenario.weekdays {
                XCTAssertEqual(Set(entries.map { fixedCalendar.component(.weekday, from: $0.scheduledAt) }), weekdays, scenario.name)
            }
        }
    }

    func testSavingSamePlanTwiceDoesNotDuplicateGeneratedEntries() throws {
        let context = try makeModelContext()
        let start = makeDate(year: 2026, month: 6, day: 1, hour: 8, minute: 0)
        let plan = DosePlan(
            itemName: "Magnesium",
            itemTypeRaw: TrackableItemType.supplement.rawValue,
            doseAmount: "2",
            doseUnit: "capsules",
            scheduleTypeRaw: DoseScheduleType.daily.rawValue,
            startDate: start,
            durationWeeks: 1,
            reminderHour: 8,
            reminderMinute: 0
        )
        context.insert(plan)
        try context.save()

        JourneyStore.regenerateScheduledEntries(for: plan, calendar: fixedCalendar, modelContext: context)
        JourneyStore.regenerateScheduledEntries(for: plan, calendar: fixedCalendar, modelContext: context)

        let entries = try context.fetch(FetchDescriptor<ScheduledDoseEntry>())
        XCTAssertEqual(entries.count, 7)
        XCTAssertEqual(Set(entries.map(\.entryID)).count, 7)
    }

    func testPausedPlanDoesNotAllowScheduledDoseActions() throws {
        let context = try makeModelContext()
        let start = makeDate(year: 2026, month: 6, day: 1, hour: 8, minute: 0)
        let plan = DosePlan(
            itemName: "Semaglutide",
            itemTypeRaw: TrackableItemType.medication.rawValue,
            doseAmount: "3",
            doseUnit: "mg",
            scheduleTypeRaw: DoseScheduleType.weekly.rawValue,
            selectedWeekdays: [2],
            startDate: start,
            durationWeeks: 1,
            reminderHour: 8,
            reminderMinute: 0,
            statusRaw: DosePlanStatus.paused.rawValue
        )
        context.insert(plan)
        let entry = ScheduledDoseEntry(
            entryID: ScheduledDoseEntry.stableID(planID: plan.planID, scheduledAt: start),
            planID: plan.planID,
            itemName: plan.itemName,
            itemTypeRaw: plan.itemTypeRaw,
            scheduledAt: start,
            doseAmount: plan.doseAmount,
            doseUnit: plan.doseUnit,
            route: plan.route
        )
        context.insert(entry)
        try context.save()

        JourneyStore.completeScheduledEntry(entry, modelContext: context)
        XCTAssertEqual(entry.status, .planned)
        XCTAssertNil(entry.completedAt)

        JourneyStore.skipScheduledEntry(entry, modelContext: context)
        XCTAssertEqual(entry.status, .planned)
        XCTAssertNil(entry.completedAt)
    }

    func testPausedPlanBlocksActionsUntilResumed() throws {
        let context = try makeModelContext()
        let start = makeDate(year: 2026, month: 6, day: 1, hour: 8, minute: 0)
        let plan = DosePlan(
            itemName: "Testosterone cypionate",
            itemTypeRaw: TrackableItemType.trtHormone.rawValue,
            doseAmount: "100",
            doseUnit: "mg",
            route: "IM injection",
            injectionSite: "Right deltoid",
            scheduleTypeRaw: DoseScheduleType.weekly.rawValue,
            selectedWeekdays: [2],
            startDate: start,
            durationWeeks: 1,
            reminderHour: 8,
            reminderMinute: 0,
            statusRaw: DosePlanStatus.paused.rawValue
        )
        context.insert(plan)
        JourneyStore.regenerateScheduledEntries(for: plan, calendar: fixedCalendar, modelContext: context)

        let entry = try XCTUnwrap(context.fetch(FetchDescriptor<ScheduledDoseEntry>()).first)
        JourneyStore.completeScheduledEntry(entry, completedAt: start, calendar: fixedCalendar, modelContext: context)
        XCTAssertEqual(entry.status, .planned)

        JourneyStore.resumePlan(plan, modelContext: context)
        JourneyStore.completeScheduledEntry(entry, completedAt: start, calendar: fixedCalendar, modelContext: context)
        XCTAssertEqual(entry.status, .completed)
        XCTAssertNotNil(entry.completedAt)
    }

    func testFutureScheduledDoseCannotBeCompletedOrSkippedEarly() throws {
        let context = try makeModelContext()
        let today = makeDate(year: 2026, month: 6, day: 1, hour: 8, minute: 0)
        let tomorrow = makeDate(year: 2026, month: 6, day: 2, hour: 8, minute: 0)
        let plan = DosePlan(
            itemName: "Tirzepatide",
            itemTypeRaw: TrackableItemType.medication.rawValue,
            doseAmount: "5",
            doseUnit: "mg",
            route: "SC injection",
            scheduleTypeRaw: DoseScheduleType.daily.rawValue,
            startDate: tomorrow,
            durationWeeks: 1,
            reminderHour: 8,
            reminderMinute: 0
        )
        context.insert(plan)
        let entry = ScheduledDoseEntry(
            entryID: ScheduledDoseEntry.stableID(planID: plan.planID, scheduledAt: tomorrow),
            planID: plan.planID,
            itemName: plan.itemName,
            itemTypeRaw: plan.itemTypeRaw,
            scheduledAt: tomorrow,
            doseAmount: plan.doseAmount,
            doseUnit: plan.doseUnit,
            route: plan.route
        )
        context.insert(entry)
        try context.save()

        JourneyStore.completeScheduledEntry(entry, completedAt: today, calendar: fixedCalendar, modelContext: context)
        XCTAssertEqual(entry.status, .planned)
        XCTAssertNil(entry.completedAt)

        JourneyStore.skipScheduledEntry(entry, skippedAt: today, calendar: fixedCalendar, modelContext: context)
        XCTAssertEqual(entry.status, .planned)
        XCTAssertNil(entry.completedAt)
    }

    func testCompletingScheduledDoseCreatesMatchingDoseDiaryLog() throws {
        let context = try makeModelContext()
        let dueAt = makeDate(year: 2026, month: 6, day: 1, hour: 9, minute: 0)
        let plan = DosePlan(
            itemID: "bpc-157",
            itemName: "BPC-157",
            itemTypeRaw: TrackableItemType.peptide.rawValue,
            doseAmount: "250",
            doseUnit: "mcg",
            route: "SC injection",
            injectionSite: "Left abdomen",
            scheduleTypeRaw: DoseScheduleType.daily.rawValue,
            startDate: dueAt,
            durationWeeks: 1,
            reminderHour: 9,
            reminderMinute: 0
        )
        context.insert(plan)
        let entries = JourneyStore.regenerateScheduledEntries(for: plan, calendar: fixedCalendar, modelContext: context)
        let entry = try XCTUnwrap(entries.first)

        JourneyStore.completeScheduledEntry(entry, note: "Felt fine", completedAt: dueAt, calendar: fixedCalendar, modelContext: context)

        let logs = try context.fetch(FetchDescriptor<DoseLog>())
        XCTAssertEqual(logs.count, 1)
        XCTAssertEqual(logs[0].peptideID, "bpc-157")
        XCTAssertEqual(logs[0].peptideName, "BPC-157")
        XCTAssertEqual(logs[0].doseAmount, "250 mcg")
        XCTAssertEqual(logs[0].route, "SC injection")
        XCTAssertEqual(logs[0].injectionSite, "Left abdomen")
        XCTAssertEqual(logs[0].notes, "Felt fine")
        XCTAssertTrue(logs[0].wasTaken)
        XCTAssertFalse(logs[0].wasSkipped)
    }

    func testSkippingScheduledDoseCreatesSkippedDoseDiaryLog() throws {
        let context = try makeModelContext()
        let dueAt = makeDate(year: 2026, month: 6, day: 1, hour: 8, minute: 0)
        let plan = DosePlan(
            itemID: "vitamin-d3",
            itemName: "Vitamin D3",
            itemTypeRaw: TrackableItemType.supplement.rawValue,
            doseAmount: "1",
            doseUnit: "capsule",
            route: "Oral",
            scheduleTypeRaw: DoseScheduleType.daily.rawValue,
            startDate: dueAt,
            durationWeeks: 1,
            reminderHour: 8,
            reminderMinute: 0
        )
        context.insert(plan)
        let entries = JourneyStore.regenerateScheduledEntries(for: plan, calendar: fixedCalendar, modelContext: context)
        let entry = try XCTUnwrap(entries.first)

        JourneyStore.skipScheduledEntry(entry, note: "Travelling", skippedAt: dueAt, calendar: fixedCalendar, modelContext: context)

        let logs = try context.fetch(FetchDescriptor<DoseLog>())
        XCTAssertEqual(logs.count, 1)
        XCTAssertEqual(logs[0].peptideName, "Vitamin D3")
        XCTAssertEqual(logs[0].doseAmount, "1 capsule")
        XCTAssertEqual(logs[0].route, "Oral")
        XCTAssertEqual(logs[0].notes, "Travelling")
        XCTAssertFalse(logs[0].wasTaken)
        XCTAssertTrue(logs[0].wasSkipped)
    }

    func testRecurringPlanCarriesDefaultInjectionSiteIntoScheduledEntries() throws {
        let start = makeDate(year: 2026, month: 6, day: 1, hour: 21, minute: 0)
        let plan = DosePlan(
            itemName: "BPC-157",
            itemTypeRaw: TrackableItemType.peptide.rawValue,
            doseAmount: "250",
            doseUnit: "mcg",
            route: "SC injection",
            injectionSite: "Left abdomen",
            scheduleTypeRaw: DoseScheduleType.everyNDays.rawValue,
            intervalDays: 3,
            startDate: start,
            durationWeeks: 1,
            reminderHour: 21,
            reminderMinute: 0
        )

        let entries = SupplementScheduleGenerator.entries(for: plan, calendar: fixedCalendar)

        XCTAssertFalse(entries.isEmpty)
        XCTAssertTrue(entries.allSatisfy { $0.route == "SC injection" })
        XCTAssertTrue(entries.allSatisfy { $0.injectionSite == "Left abdomen" })
        XCTAssertTrue(plan.plainEnglishSummary(calendar: fixedCalendar).contains("Left abdomen"))
    }

    func testRegeneratingPlanUpdatesExistingEntryRouteAndInjectionSite() throws {
        let context = try makeModelContext()
        let start = makeDate(year: 2026, month: 6, day: 1, hour: 21, minute: 0)
        let plan = DosePlan(
            itemName: "BPC-157",
            itemTypeRaw: TrackableItemType.peptide.rawValue,
            doseAmount: "250",
            doseUnit: "mcg",
            route: "SC injection",
            injectionSite: "Left abdomen",
            scheduleTypeRaw: DoseScheduleType.everyNDays.rawValue,
            intervalDays: 3,
            startDate: start,
            durationWeeks: 1,
            reminderHour: 21,
            reminderMinute: 0
        )
        context.insert(plan)
        JourneyStore.regenerateScheduledEntries(for: plan, calendar: fixedCalendar, modelContext: context)
        let originalEntries = try context.fetch(FetchDescriptor<ScheduledDoseEntry>())

        plan.route = "IM injection"
        plan.injectionSite = "Right deltoid"
        JourneyStore.regenerateScheduledEntries(for: plan, calendar: fixedCalendar, modelContext: context)
        let updatedEntries = try context.fetch(FetchDescriptor<ScheduledDoseEntry>())

        XCTAssertEqual(updatedEntries.count, originalEntries.count)
        XCTAssertEqual(Set(updatedEntries.map(\.entryID)), Set(originalEntries.map(\.entryID)))
        XCTAssertTrue(updatedEntries.allSatisfy { $0.route == "IM injection" })
        XCTAssertTrue(updatedEntries.allSatisfy { $0.injectionSite == "Right deltoid" })
    }

    func testWeeklyFrequencyUsesWeeklyStreakUnit() {
        let summary = JourneyScheduleSummary(frequency: "weekly")

        XCTAssertEqual(summary.streakLabel, "Weekly streak")
        XCTAssertEqual(summary.streakUnit, "wk")
    }

    func testRecordDoseAllowsMultipleSamePeptideEntriesOnSameDay() throws {
        let context = try makeModelContext()
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let morning = makeDate(year: 2026, month: 4, day: 19, hour: 9, minute: 0)
        let evening = makeDate(year: 2026, month: 4, day: 19, hour: 18, minute: 0)

        JourneyStore.recordDose(
            peptideID: "semaglutide",
            peptideName: "Semaglutide",
            dose: "0.5 mg",
            route: "SubQ",
            site: nil,
            notes: nil,
            at: morning,
            calendar: calendar,
            modelContext: context
        )

        JourneyStore.recordDose(
            peptideID: "semaglutide",
            peptideName: "Semaglutide",
            dose: "1.0 mg",
            route: "SubQ",
            site: "Abdomen",
            notes: "Updated",
            at: evening,
            calendar: calendar,
            modelContext: context
        )

        let logs = try context.fetch(FetchDescriptor<DoseLog>(sortBy: [SortDescriptor(\.timestamp)]))
        XCTAssertEqual(logs.count, 2)
        XCTAssertEqual(logs.map(\.doseAmount), ["0.5 mg", "1.0 mg"])
        XCTAssertEqual(logs[1].injectionSite, "Abdomen")
        XCTAssertEqual(logs[1].notes, "Updated")
        XCTAssertEqual(logs[1].timestamp, evening)
    }

    func testRecordDiaryNoteCreatesStandaloneCheckInWithoutDose() throws {
        let context = try makeModelContext()
        let date = makeDate(year: 2026, month: 4, day: 19, hour: 21, minute: 0)

        JourneyStore.recordDiaryNote(
            at: date,
            note: "Weight 184 lb, mild nausea, appetite lower, workout felt good.",
            weight: 184,
            weightUnit: DiaryWeightUnit.lb.rawValue,
            mood: 4,
            energy: 3,
            sleepQuality: 4,
            sideEffects: "Mild nausea",
            workout: "Upper body",
            modelContext: context
        )

        let notes = try context.fetch(FetchDescriptor<DiaryNote>())
        XCTAssertEqual(notes.count, 1)
        XCTAssertEqual(notes[0].note, "Weight 184 lb, mild nausea, appetite lower, workout felt good.")
        XCTAssertEqual(notes[0].weight, 184)
        XCTAssertEqual(notes[0].weightUnitRaw, DiaryWeightUnit.lb.rawValue)
        XCTAssertEqual(notes[0].formattedWeight, "Weight 184 lb")
        XCTAssertEqual(notes[0].sideEffects, "Mild nausea")
        XCTAssertEqual(notes[0].workout, "Upper body")
        XCTAssertEqual(notes[0].timestamp, date)
    }

    func testUpdateDiaryNoteEditsExactEntry() throws {
        let context = try makeModelContext()
        let originalDate = makeDate(year: 2026, month: 4, day: 19, hour: 21, minute: 0)
        let correctedDate = makeDate(year: 2026, month: 4, day: 20, hour: 8, minute: 45)
        let note = DiaryNote(
            timestamp: originalDate,
            note: "Original note",
            weight: 184,
            weightUnitRaw: DiaryWeightUnit.lb.rawValue,
            mood: 3,
            energy: 2,
            sleepQuality: 4,
            sideEffects: "Nausea",
            workout: "Upper",
            goalProgress: "Started",
            appetite: "Low"
        )
        context.insert(note)
        try context.save()

        JourneyStore.updateDiaryNote(
            note,
            at: correctedDate,
            note: "Corrected note",
            weight: 182.5,
            weightUnit: DiaryWeightUnit.kg.rawValue,
            mood: 4,
            energy: 5,
            sleepQuality: 3,
            sideEffects: "None",
            workout: "Rest day",
            goalProgress: "On track",
            appetite: "Normal",
            modelContext: context
        )

        let notes = try context.fetch(FetchDescriptor<DiaryNote>())
        XCTAssertEqual(notes.count, 1)
        XCTAssertEqual(notes[0].note, "Corrected note")
        XCTAssertEqual(notes[0].weight, 182.5)
        XCTAssertEqual(notes[0].weightUnitRaw, DiaryWeightUnit.kg.rawValue)
        XCTAssertEqual(notes[0].formattedWeight, "Weight 182.5 kg")
        XCTAssertEqual(notes[0].mood, 4)
        XCTAssertEqual(notes[0].energy, 5)
        XCTAssertEqual(notes[0].sleepQuality, 3)
        XCTAssertEqual(notes[0].sideEffects, "None")
        XCTAssertEqual(notes[0].workout, "Rest day")
        XCTAssertEqual(notes[0].goalProgress, "On track")
        XCTAssertEqual(notes[0].appetite, "Normal")
        XCTAssertEqual(notes[0].timestamp, correctedDate)
    }

    func testDeleteDiaryNoteRemovesOnlySelectedEntry() throws {
        let context = try makeModelContext()
        let target = DiaryNote(
            timestamp: makeDate(year: 2026, month: 4, day: 19, hour: 21, minute: 0),
            note: "Remove me"
        )
        let keeper = DiaryNote(
            timestamp: makeDate(year: 2026, month: 4, day: 20, hour: 21, minute: 0),
            note: "Keep me"
        )
        context.insert(target)
        context.insert(keeper)
        try context.save()

        JourneyStore.deleteDiaryNote(target, modelContext: context)

        let notes = try context.fetch(FetchDescriptor<DiaryNote>())
        XCTAssertEqual(notes.count, 1)
        XCTAssertEqual(notes[0].note, "Keep me")
    }

    func testUpdateDoseLogEditsExactEntryIncludingDatePeptideAmountRouteSiteAndNotes() throws {
        let context = try makeModelContext()
        let originalDate = makeDate(year: 2026, month: 4, day: 19, hour: 9, minute: 0)
        let correctedDate = makeDate(year: 2026, month: 4, day: 20, hour: 8, minute: 15)
        let log = DoseLog(
            peptideID: "tirzepatide",
            peptideName: "Tirzepatide",
            timestamp: originalDate,
            doseAmount: "2.5 mg",
            route: "SC injection",
            injectionSite: "Abdomen",
            notes: "Original",
            wasTaken: true
        )
        context.insert(log)
        try context.save()

        JourneyStore.updateDoseLog(
            log,
            peptideID: "afamelanotide",
            peptideName: "Afamelanotide",
            dose: "16 mg",
            route: "SC injection",
            site: "Right thigh",
            notes: "Corrected entry",
            at: correctedDate,
            modelContext: context
        )

        let logs = try context.fetch(FetchDescriptor<DoseLog>())
        XCTAssertEqual(logs.count, 1)
        XCTAssertEqual(logs[0].peptideID, "afamelanotide")
        XCTAssertEqual(logs[0].peptideName, "Afamelanotide")
        XCTAssertEqual(logs[0].doseAmount, "16 mg")
        XCTAssertEqual(logs[0].route, "SC injection")
        XCTAssertEqual(logs[0].injectionSite, "Right thigh")
        XCTAssertEqual(logs[0].notes, "Corrected entry")
        XCTAssertEqual(logs[0].timestamp, correctedDate)
        XCTAssertTrue(logs[0].wasTaken)
        XCTAssertFalse(logs[0].wasSkipped)
    }

    func testDeleteDoseLogRemovesOnlySelectedEntry() throws {
        let context = try makeModelContext()
        let target = DoseLog(
            peptideID: "tirzepatide",
            peptideName: "Tirzepatide",
            timestamp: makeDate(year: 2026, month: 4, day: 19, hour: 9, minute: 0),
            doseAmount: "2.5 mg",
            route: "SC injection",
            wasTaken: true
        )
        let other = DoseLog(
            peptideID: "bpc-157",
            peptideName: "BPC-157",
            timestamp: makeDate(year: 2026, month: 4, day: 19, hour: 10, minute: 0),
            doseAmount: "250 mcg",
            route: "SC injection",
            wasTaken: true
        )
        context.insert(target)
        context.insert(other)
        try context.save()

        JourneyStore.deleteDoseLog(target, modelContext: context)

        let logs = try context.fetch(FetchDescriptor<DoseLog>(sortBy: [SortDescriptor(\.timestamp)]))
        XCTAssertEqual(logs.count, 1)
        XCTAssertEqual(logs[0].peptideID, "bpc-157")
    }

    func testLogFiltersKeepSelectedPeptideHistorySeparate() {
        let tirzepatide = DoseLog(
            peptideID: "tirzepatide",
            peptideName: "Tirzepatide",
            timestamp: makeDate(year: 2026, month: 4, day: 19, hour: 9, minute: 0),
            doseAmount: "2.5 mg",
            route: "SubQ",
            wasTaken: true
        )
        let bpc = DoseLog(
            peptideID: "bpc-157",
            peptideName: "BPC-157",
            timestamp: makeDate(year: 2026, month: 4, day: 19, hour: 10, minute: 0),
            doseAmount: "250 mcg",
            route: "SubQ",
            wasTaken: true
        )

        let filtered = JourneyLogFilters.logs(for: "tirzepatide", in: [tirzepatide, bpc])

        XCTAssertEqual(filtered.map(\.peptideName), ["Tirzepatide"])
    }

    func testJourneyViewModelLogsDoseOnSelectedPastDate() throws {
        let context = try makeModelContext()
        let viewModel = JourneyViewModel()
        let pastDate = makeDate(year: 2026, month: 4, day: 17, hour: 8, minute: 30)

        viewModel.logDose(
            peptideID: "semaglutide",
            peptideName: "Semaglutide",
            dose: "0.5 mg",
            route: "SubQ",
            site: "Abdomen",
            notes: "Backfilled",
            at: pastDate,
            modelContext: context
        )

        let logs = try context.fetch(FetchDescriptor<DoseLog>())
        XCTAssertEqual(logs.count, 1)
        XCTAssertEqual(logs[0].timestamp, pastDate)
        XCTAssertEqual(logs[0].notes, "Backfilled")
    }

    func testUpsertMetricUpdatesExistingSameDayMetric() throws {
        let context = try makeModelContext()
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let morning = makeDate(year: 2026, month: 4, day: 19, hour: 8, minute: 0)
        let evening = makeDate(year: 2026, month: 4, day: 19, hour: 21, minute: 30)

        JourneyStore.upsertMetric(
            date: morning,
            energy: 2,
            mood: 3,
            recovery: 4,
            sleepQuality: 2,
            skin: 1,
            calendar: calendar,
            modelContext: context
        )

        JourneyStore.upsertMetric(
            date: evening,
            energy: 5,
            mood: 4,
            recovery: 3,
            sleepQuality: 5,
            skin: 4,
            calendar: calendar,
            modelContext: context
        )

        let metrics = try context.fetch(FetchDescriptor<HealthMetric>(sortBy: [SortDescriptor(\.date)]))
        XCTAssertEqual(metrics.count, 1)
        XCTAssertEqual(metrics[0].energy, 5)
        XCTAssertEqual(metrics[0].mood, 4)
        XCTAssertEqual(metrics[0].recovery, 3)
        XCTAssertEqual(metrics[0].sleepQuality, 5)
        XCTAssertEqual(metrics[0].skin, 4)
        XCTAssertEqual(metrics[0].date, evening)
    }

    private func makeModelContext() throws -> ModelContext {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(
            for: DoseLog.self,
            DiaryNote.self,
            ActivePeptide.self,
            TrackableItem.self,
            DosePlan.self,
            ScheduledDoseEntry.self,
            HealthMetric.self,
            UserProfile.self,
            configurations: configuration
        )
        return ModelContext(container)
    }

    private var fixedCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    private func makeDate(year: Int, month: Int, day: Int, hour: Int, minute: Int) -> Date {
        let calendar = Calendar(identifier: .gregorian)
        let components = DateComponents(
            calendar: calendar,
            timeZone: TimeZone(secondsFromGMT: 0),
            year: year,
            month: month,
            day: day,
            hour: hour,
            minute: minute
        )
        return calendar.date(from: components)!
    }
}
