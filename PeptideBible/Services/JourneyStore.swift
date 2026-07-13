import Foundation
import SwiftData

enum JourneyStore {
    @discardableResult
    private static func save(_ modelContext: ModelContext, context: String) -> Bool {
        do {
            try modelContext.save()
            return true
        } catch {
            assertionFailure("\(context) failed: \(error)")
            print("\(context) failed: \(error)")
            return false
        }
    }

    @discardableResult
    static func regenerateScheduledEntries(
        for plan: DosePlan,
        calendar: Calendar = .current,
        modelContext: ModelContext
    ) -> [ScheduledDoseEntry] {
        let generated = SupplementScheduleGenerator.entries(for: plan, calendar: calendar)
        let existing = entries(for: plan.planID, modelContext: modelContext)
        let existingByID = Dictionary(uniqueKeysWithValues: existing.map { ($0.entryID, $0) })
        let generatedIDs = Set(generated.map(\.entryID))

        for entry in existing where !generatedIDs.contains(entry.entryID) && entry.status == .planned {
            NotificationService.shared.cancelScheduledDoseNotification(for: entry)
            modelContext.delete(entry)
        }

        for generatedEntry in generated {
            if let existingEntry = existingByID[generatedEntry.entryID] {
                existingEntry.itemID = plan.itemID
                existingEntry.itemName = plan.itemName
                existingEntry.itemTypeRaw = plan.itemTypeRaw
                existingEntry.scheduledAt = generatedEntry.scheduledAt
                existingEntry.doseAmount = plan.doseAmount
                existingEntry.doseUnit = plan.doseUnit
                existingEntry.route = plan.route
                existingEntry.injectionSite = plan.injectionSite
                if existingEntry.notificationID == nil {
                    existingEntry.notificationID = "scheduled-dose-\(existingEntry.entryID)"
                }
            } else {
                modelContext.insert(generatedEntry)
            }
        }

        plan.updatedAt = .now
        save(modelContext, context: "Regenerating scheduled tracker entries")

        let refreshed = entries(for: plan.planID, modelContext: modelContext)
        if plan.notificationEnabled && plan.status == .active {
            NotificationService.shared.rescheduleNotifications(for: plan, entries: refreshed)
        } else {
            NotificationService.shared.cancelScheduledDoseNotifications(for: plan.planID)
        }
        return refreshed
    }

    static func entries(for planID: String, modelContext: ModelContext) -> [ScheduledDoseEntry] {
        let descriptor = FetchDescriptor<ScheduledDoseEntry>(
            predicate: #Predicate { $0.planID == planID },
            sortBy: [SortDescriptor(\.scheduledAt)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    static func scheduledEntries(
        on date: Date,
        calendar: Calendar = .current,
        modelContext: ModelContext
    ) -> [ScheduledDoseEntry] {
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) ?? startOfDay
        let descriptor = FetchDescriptor<ScheduledDoseEntry>(
            predicate: #Predicate {
                $0.scheduledAt >= startOfDay &&
                $0.scheduledAt < endOfDay
            },
            sortBy: [SortDescriptor(\.scheduledAt)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    static func completeScheduledEntry(
        _ entry: ScheduledDoseEntry,
        note: String? = nil,
        completedAt: Date = .now,
        calendar: Calendar = .current,
        modelContext: ModelContext
    ) {
        guard canActOnScheduledEntry(entry, on: completedAt, calendar: calendar, modelContext: modelContext) else { return }
        entry.status = .completed
        entry.completedAt = completedAt
        if let note { entry.userNote = note }
        NotificationService.shared.cancelScheduledDoseNotification(for: entry)
        upsertDoseLog(
            for: entry,
            status: .completed,
            note: note ?? entry.userNote,
            at: completedAt,
            modelContext: modelContext
        )
        save(modelContext, context: "Completing scheduled tracker entry")
    }

    static func skipScheduledEntry(
        _ entry: ScheduledDoseEntry,
        note: String? = nil,
        skippedAt: Date = .now,
        calendar: Calendar = .current,
        modelContext: ModelContext
    ) {
        guard canActOnScheduledEntry(entry, on: skippedAt, calendar: calendar, modelContext: modelContext) else { return }
        entry.status = .skipped
        entry.completedAt = nil
        if let note { entry.userNote = note }
        NotificationService.shared.cancelScheduledDoseNotification(for: entry)
        upsertDoseLog(
            for: entry,
            status: .skipped,
            note: note ?? entry.userNote,
            at: skippedAt,
            modelContext: modelContext
        )
        save(modelContext, context: "Skipping scheduled tracker entry")
    }

    static func canActOnScheduledEntry(
        _ entry: ScheduledDoseEntry,
        on date: Date = .now,
        calendar: Calendar = .current,
        modelContext: ModelContext
    ) -> Bool {
        entry.status == .planned &&
        calendar.isDate(entry.scheduledAt, inSameDayAs: date) &&
        !isPlanPaused(entry.planID, modelContext: modelContext)
    }

    private static func isPlanPaused(_ planID: String, modelContext: ModelContext) -> Bool {
        let descriptor = FetchDescriptor<DosePlan>(
            predicate: #Predicate { $0.planID == planID }
        )
        return ((try? modelContext.fetch(descriptor))?.first?.status == .paused)
    }

    private static func upsertDoseLog(
        for entry: ScheduledDoseEntry,
        status: ScheduledDoseStatus,
        note: String?,
        at date: Date,
        modelContext: ModelContext
    ) {
        let existingLog = doseLog(forScheduledEntryID: entry.entryID, modelContext: modelContext)
        let log = existingLog ?? DoseLog()
        log.scheduledEntryID = entry.entryID
        log.peptideID = entry.itemID ?? entry.entryID
        log.peptideName = entry.itemName
        log.timestamp = date
        log.doseAmount = entry.doseSummary
        log.route = entry.route ?? ""
        log.injectionSite = entry.injectionSite
        log.notes = note
        log.wasTaken = status == .completed
        log.wasSkipped = status == .skipped

        if existingLog == nil {
            modelContext.insert(log)
        }
    }

    private static func doseLog(
        forScheduledEntryID entryID: String,
        modelContext: ModelContext
    ) -> DoseLog? {
        let descriptor = FetchDescriptor<DoseLog>(
            predicate: #Predicate { $0.scheduledEntryID == entryID }
        )
        return (try? modelContext.fetch(descriptor))?.first
    }

    static func updateScheduledEntryNote(
        _ entry: ScheduledDoseEntry,
        note: String?,
        modelContext: ModelContext
    ) {
        entry.userNote = note
        save(modelContext, context: "Updating scheduled tracker entry note")
    }

    static func pausePlan(_ plan: DosePlan, modelContext: ModelContext) {
        plan.status = .paused
        NotificationService.shared.cancelScheduledDoseNotifications(for: plan.planID)
        save(modelContext, context: "Pausing tracker plan")
    }

    static func resumePlan(_ plan: DosePlan, modelContext: ModelContext) {
        plan.status = .active
        let entries = regenerateScheduledEntries(for: plan, modelContext: modelContext)
        if plan.notificationEnabled {
            NotificationService.shared.rescheduleNotifications(for: plan, entries: entries)
        }
        save(modelContext, context: "Resuming tracker plan")
    }

    static func deletePlan(_ plan: DosePlan, modelContext: ModelContext) {
        NotificationService.shared.cancelScheduledDoseNotifications(for: plan.planID)
        for entry in entries(for: plan.planID, modelContext: modelContext) {
            modelContext.delete(entry)
        }
        modelContext.delete(plan)
        save(modelContext, context: "Deleting tracker plan")
    }

    static func recordDose(
        peptideID: String,
        peptideName: String,
        dose: String,
        route: String,
        site: String?,
        notes: String?,
        at date: Date = .now,
        calendar: Calendar = .current,
        modelContext: ModelContext
    ) {
        _ = calendar
        let log = DoseLog()

        log.peptideID = peptideID
        log.peptideName = peptideName
        log.doseAmount = dose
        log.route = route
        log.injectionSite = site
        log.notes = notes
        log.timestamp = date
        log.wasTaken = true
        log.wasSkipped = false

        modelContext.insert(log)

        save(modelContext, context: "Recording manual tracker log")
    }

    static func recordDiaryNote(
        at date: Date = .now,
        note: String,
        weight: Double? = nil,
        weightUnit: String? = nil,
        mood: Int? = nil,
        energy: Int? = nil,
        sleepQuality: Int? = nil,
        sideEffects: String? = nil,
        workout: String? = nil,
        goalProgress: String? = nil,
        appetite: String? = nil,
        modelContext: ModelContext
    ) {
        let diaryNote = DiaryNote(
            timestamp: date,
            note: note,
            weight: weight,
            weightUnitRaw: weightUnit,
            mood: mood,
            energy: energy,
            sleepQuality: sleepQuality,
            sideEffects: sideEffects,
            workout: workout,
            goalProgress: goalProgress,
            appetite: appetite
        )
        modelContext.insert(diaryNote)
        save(modelContext, context: "Recording tracker diary note")
    }

    static func updateDiaryNote(
        _ diaryNote: DiaryNote,
        at date: Date,
        note: String,
        weight: Double? = nil,
        weightUnit: String? = nil,
        mood: Int? = nil,
        energy: Int? = nil,
        sleepQuality: Int? = nil,
        sideEffects: String? = nil,
        workout: String? = nil,
        goalProgress: String? = nil,
        appetite: String? = nil,
        modelContext: ModelContext
    ) {
        diaryNote.timestamp = date
        diaryNote.note = note
        diaryNote.weight = weight
        diaryNote.weightUnitRaw = weightUnit
        diaryNote.mood = mood
        diaryNote.energy = energy
        diaryNote.sleepQuality = sleepQuality
        diaryNote.sideEffects = sideEffects
        diaryNote.workout = workout
        diaryNote.goalProgress = goalProgress
        diaryNote.appetite = appetite

        save(modelContext, context: "Updating tracker diary note")
    }

    static func deleteDiaryNote(_ diaryNote: DiaryNote, modelContext: ModelContext) {
        modelContext.delete(diaryNote)
        save(modelContext, context: "Deleting tracker diary note")
    }

    static func updateDoseLog(
        _ log: DoseLog,
        peptideID: String,
        peptideName: String,
        dose: String,
        route: String,
        site: String?,
        notes: String?,
        at date: Date,
        modelContext: ModelContext
    ) {
        log.peptideID = peptideID
        log.peptideName = peptideName
        log.doseAmount = dose
        log.route = route
        log.injectionSite = site
        log.notes = notes
        log.timestamp = date
        log.wasTaken = true
        log.wasSkipped = false

        save(modelContext, context: "Updating tracker dose log")
    }

    static func deleteDoseLog(_ log: DoseLog, modelContext: ModelContext) {
        modelContext.delete(log)
        save(modelContext, context: "Deleting tracker dose log")
    }

    static func upsertMetric(
        date: Date = .now,
        energy: Int,
        mood: Int,
        recovery: Int,
        sleepQuality: Int,
        skin: Int,
        calendar: Calendar = .current,
        modelContext: ModelContext
    ) {
        let existingMetric = existingMetric(
            on: date,
            calendar: calendar,
            modelContext: modelContext
        )
        let metric = existingMetric ?? HealthMetric(date: date)

        metric.date = date
        metric.energy = energy
        metric.mood = mood
        metric.recovery = recovery
        metric.sleepQuality = sleepQuality
        metric.skin = skin

        if existingMetric == nil {
            modelContext.insert(metric)
        }

        save(modelContext, context: "Saving tracker metrics")
    }

    static func metricForDay(
        _ date: Date,
        calendar: Calendar = .current,
        modelContext: ModelContext
    ) -> HealthMetric? {
        existingMetric(on: date, calendar: calendar, modelContext: modelContext)
    }

    private static func existingMetric(
        on date: Date,
        calendar: Calendar,
        modelContext: ModelContext
    ) -> HealthMetric? {
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) ?? startOfDay
        let descriptor = FetchDescriptor<HealthMetric>(
            predicate: #Predicate {
                $0.date >= startOfDay &&
                $0.date < endOfDay
            },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        return try? modelContext.fetch(descriptor).first
    }
}

enum JourneyLogFilters {
    static func logs(for peptideID: String?, in logs: [DoseLog]) -> [DoseLog] {
        guard let peptideID, !peptideID.isEmpty else { return logs }
        return logs.filter { $0.peptideID == peptideID }
    }
}
