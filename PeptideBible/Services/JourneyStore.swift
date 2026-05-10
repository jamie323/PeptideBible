import Foundation
import SwiftData

enum JourneyStore {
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
        let existingLog = existingDoseLog(
            peptideID: peptideID,
            on: date,
            calendar: calendar,
            modelContext: modelContext
        )
        let log = existingLog ?? DoseLog()

        log.peptideID = peptideID
        log.peptideName = peptideName
        log.doseAmount = dose
        log.route = route
        log.injectionSite = site
        log.notes = notes
        log.timestamp = date
        log.wasTaken = true
        log.wasSkipped = false

        if existingLog == nil {
            modelContext.insert(log)
        }

        try? modelContext.save()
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

        try? modelContext.save()
    }

    static func metricForDay(
        _ date: Date,
        calendar: Calendar = .current,
        modelContext: ModelContext
    ) -> HealthMetric? {
        existingMetric(on: date, calendar: calendar, modelContext: modelContext)
    }

    private static func existingDoseLog(
        peptideID: String,
        on date: Date,
        calendar: Calendar,
        modelContext: ModelContext
    ) -> DoseLog? {
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) ?? startOfDay
        let descriptor = FetchDescriptor<DoseLog>(
            predicate: #Predicate {
                $0.peptideID == peptideID &&
                $0.timestamp >= startOfDay &&
                $0.timestamp < endOfDay
            },
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        return try? modelContext.fetch(descriptor).first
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
