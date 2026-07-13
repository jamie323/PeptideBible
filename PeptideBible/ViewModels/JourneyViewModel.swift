import SwiftUI
import SwiftData

@Observable
final class JourneyViewModel {
    var selectedDate: Date = .now
    var streak: Int = 0
    var todaysDoses: [DoseLog] = []
    var activePeptides: [ActivePeptide] = []

    @discardableResult
    private func save(_ modelContext: ModelContext, context: String) -> Bool {
        do {
            try modelContext.save()
            return true
        } catch {
            assertionFailure("\(context) failed: \(error)")
            print("\(context) failed: \(error)")
            return false
        }
    }

    func loadTodaysData(modelContext: ModelContext) {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: selectedDate)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) ?? startOfDay

        // Fetch today's dose logs
        let doseDescriptor = FetchDescriptor<DoseLog>(
            predicate: #Predicate { $0.timestamp >= startOfDay && $0.timestamp < endOfDay },
            sortBy: [SortDescriptor(\.timestamp)]
        )
        todaysDoses = (try? modelContext.fetch(doseDescriptor)) ?? []

        // Fetch active peptides
        let activeDescriptor = FetchDescriptor<ActivePeptide>(
            predicate: #Predicate { $0.isActive == true },
            sortBy: [SortDescriptor(\.startDate)]
        )
        activePeptides = (try? modelContext.fetch(activeDescriptor)) ?? []

        calculateStreak(modelContext: modelContext)
    }

    func logDose(
        peptideID: String,
        peptideName: String,
        dose: String,
        route: String,
        site: String?,
        notes: String?,
        at date: Date? = nil,
        modelContext: ModelContext
    ) {
        // Check if this is the first-ever dose BEFORE insertion.
        let totalBefore = (try? modelContext.fetchCount(FetchDescriptor<DoseLog>(predicate: #Predicate { $0.wasTaken == true }))) ?? 0
        let logDate = date ?? selectedDate

        JourneyStore.recordDose(
            peptideID: peptideID,
            peptideName: peptideName,
            dose: dose,
            route: route,
            site: site,
            notes: notes,
            at: logDate,
            modelContext: modelContext
        )

        selectedDate = logDate
        // Celebrate first-ever dose
        if totalBefore == 0 {
            CelebrationManager.shared.trigger(.firstDose)
        }

        loadTodaysData(modelContext: modelContext)
        trackReviewMomentsAfterDose()

        // Celebrate first-time site rotation (once per unique site)
        if let site {
            let key = "celebrated.siteUsed.\(site)"
            if !UserDefaults.standard.bool(forKey: key) {
                UserDefaults.standard.set(true, forKey: key)
                if totalBefore > 0 {
                    // Skip if this is the very first dose (already celebrated)
                    CelebrationManager.shared.trigger(.firstSiteRotation)
                }
            }
        }

        celebrateStreakIfNeeded()
    }

    func markTaken(_ log: DoseLog, modelContext: ModelContext) {
        let totalBefore = (try? modelContext.fetchCount(FetchDescriptor<DoseLog>(predicate: #Predicate { $0.wasTaken == true }))) ?? 0
        log.wasTaken = true
        log.timestamp = .now
        guard save(modelContext, context: "Marking dose as taken") else { return }
        if totalBefore == 0 {
            CelebrationManager.shared.trigger(.firstDose)
        }
        loadTodaysData(modelContext: modelContext)
        trackReviewMomentsAfterDose()
        celebrateStreakIfNeeded()
    }

    func updateDoseLog(
        _ log: DoseLog,
        active: ActivePeptide,
        dose: String,
        route: String,
        site: String?,
        notes: String?,
        at date: Date,
        modelContext: ModelContext
    ) {
        JourneyStore.updateDoseLog(
            log,
            peptideID: active.peptideID,
            peptideName: active.peptideName,
            dose: dose,
            route: route,
            site: site,
            notes: notes,
            at: date,
            modelContext: modelContext
        )
        selectedDate = date
        loadTodaysData(modelContext: modelContext)
    }

    func deleteDoseLog(_ log: DoseLog, modelContext: ModelContext) {
        let logDate = log.timestamp
        JourneyStore.deleteDoseLog(log, modelContext: modelContext)
        selectedDate = logDate
        loadTodaysData(modelContext: modelContext)
    }

    /// Fires streak celebrations only once per milestone reached.
    private func celebrateStreakIfNeeded() {
        let milestones: [(Int, CelebrationEvent)] = [
            (3, .streak3), (7, .streak7), (30, .streak30), (100, .streak100)
        ]
        for (days, event) in milestones where streak == days {
            let key = "celebrated.streak.\(days)"
            if !UserDefaults.standard.bool(forKey: key) {
                UserDefaults.standard.set(true, forKey: key)
                CelebrationManager.shared.trigger(event)
            }
        }
    }

    func skipDose(_ log: DoseLog, modelContext: ModelContext) {
        log.wasSkipped = true
        guard save(modelContext, context: "Skipping dose") else { return }
        loadTodaysData(modelContext: modelContext)
    }

    func moveDay(by offset: Int) {
        selectedDate = Calendar.current.date(byAdding: .day, value: offset, to: selectedDate) ?? selectedDate
    }

    private func calculateStreak(modelContext: ModelContext) {
        // Count consecutive days with at least one taken dose going backwards from today
        var currentStreak = 0
        let calendar = Calendar.current
        var checkDate = calendar.startOfDay(for: .now)

        for _ in 0..<365 {
            let nextDay = calendar.date(byAdding: .day, value: 1, to: checkDate) ?? checkDate
            let descriptor = FetchDescriptor<DoseLog>(
                predicate: #Predicate { $0.timestamp >= checkDate && $0.timestamp < nextDay && $0.wasTaken == true }
            )
            let count = (try? modelContext.fetchCount(descriptor)) ?? 0
            if count > 0 {
                currentStreak += 1
                checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
            } else {
                break
            }
        }
        streak = currentStreak
    }

    private func trackReviewMomentsAfterDose() {
        let days = streak
        Task { @MainActor in
            ReviewService.shared.trackDoseLogged()
            ReviewService.shared.trackStreakUpdate(days)
        }
    }

    // Calendar Heat Map Data
    func adherenceData(for month: Date, modelContext: ModelContext) -> [Date: Double] {
        let calendar = Calendar.current
        guard let range = calendar.range(of: .day, in: .month, for: month),
              let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: month))
        else { return [:] }

        var data: [Date: Double] = [:]
        for day in range {
            guard let date = calendar.date(byAdding: .day, value: day - 1, to: monthStart) else { continue }
            let nextDate = calendar.date(byAdding: .day, value: 1, to: date) ?? date

            let takenDescriptor = FetchDescriptor<DoseLog>(
                predicate: #Predicate { $0.timestamp >= date && $0.timestamp < nextDate && $0.wasTaken == true }
            )
            let totalDescriptor = FetchDescriptor<DoseLog>(
                predicate: #Predicate { $0.timestamp >= date && $0.timestamp < nextDate }
            )
            let taken = (try? modelContext.fetchCount(takenDescriptor)) ?? 0
            let total = (try? modelContext.fetchCount(totalDescriptor)) ?? 0

            if total > 0 {
                data[date] = Double(taken) / Double(total)
            }
        }
        return data
    }
}
