import Foundation
import SwiftData

// MARK: - User Profile (SwiftData — local)

@Model
final class UserProfile {
    var knowledgeLevel: String // beginner, intermediate, expert
    var currentPeptides: [String]
    var selectedGoals: [String]
    var interestedInSecret: Bool
    var subscriptionStatus: String // free, monthly, yearly
    var onboardingComplete: Bool
    var onboardingCompletedAt: Date?
    var createdAt: Date

    init(
        knowledgeLevel: String = "beginner",
        currentPeptides: [String] = [],
        selectedGoals: [String] = [],
        interestedInSecret: Bool = false,
        subscriptionStatus: String = "free",
        onboardingComplete: Bool = false
    ) {
        self.knowledgeLevel = knowledgeLevel
        self.currentPeptides = currentPeptides
        self.selectedGoals = selectedGoals
        self.interestedInSecret = interestedInSecret
        self.subscriptionStatus = subscriptionStatus
        self.onboardingComplete = onboardingComplete
        self.onboardingCompletedAt = nil
        self.createdAt = .now
    }
}

extension UserProfile {
    var goalReportExperience: GoalReportInput.Experience {
        switch knowledgeLevel.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "expert", "advanced":
            .advanced
        case "intermediate":
            .intermediate
        default:
            .beginner
        }
    }

    var goalReportInput: GoalReportInput {
        GoalReportInput(
            goals: selectedGoals.isEmpty ? GoalReportInput.starter.goals : selectedGoals,
            experience: goalReportExperience,
            evidencePreference: interestedInSecret ? .frontierAllowed : .approvedOrHuman,
            routeComfort: .any,
            riskComfort: goalReportExperience == .beginner ? .low : .medium,
            timeline: .twelveWeeks,
            currentPeptides: currentPeptides,
            avoidedEffects: [],
            doctorInvolvement: .researching
        )
    }
}

// MARK: - Dose Log (SwiftData — local)

@Model
final class DoseLog {
    var peptideID: String
    var peptideName: String
    var timestamp: Date
    var doseAmount: String
    var route: String // SubQ, IM, Oral, Nasal
    var injectionSite: String?
    var notes: String?
    var wasTaken: Bool
    var wasSkipped: Bool
    var scheduledEntryID: String?

    init(
        peptideID: String = "",
        peptideName: String = "",
        timestamp: Date = .now,
        doseAmount: String = "",
        route: String = "SubQ",
        injectionSite: String? = nil,
        notes: String? = nil,
        wasTaken: Bool = false,
        wasSkipped: Bool = false,
        scheduledEntryID: String? = nil
    ) {
        self.peptideID = peptideID
        self.peptideName = peptideName
        self.timestamp = timestamp
        self.doseAmount = doseAmount
        self.route = route
        self.injectionSite = injectionSite
        self.notes = notes
        self.wasTaken = wasTaken
        self.wasSkipped = wasSkipped
        self.scheduledEntryID = scheduledEntryID
    }
}

// MARK: - Diary Note (SwiftData — local)

enum DiaryWeightUnit: String, Codable, CaseIterable, Identifiable {
    case kg
    case lb
    case stone = "st"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .kg: "kg"
        case .lb: "lb"
        case .stone: "st"
        }
    }
}

@Model
final class DiaryNote {
    var timestamp: Date
    var note: String
    var weight: Double?
    var weightUnitRaw: String?
    var mood: Int?
    var energy: Int?
    var sleepQuality: Int?
    var sideEffects: String?
    var workout: String?
    var goalProgress: String?
    var appetite: String?

    init(
        timestamp: Date = .now,
        note: String = "",
        weight: Double? = nil,
        weightUnitRaw: String? = nil,
        mood: Int? = nil,
        energy: Int? = nil,
        sleepQuality: Int? = nil,
        sideEffects: String? = nil,
        workout: String? = nil,
        goalProgress: String? = nil,
        appetite: String? = nil
    ) {
        self.timestamp = timestamp
        self.note = note
        self.weight = weight
        self.weightUnitRaw = weightUnitRaw
        self.mood = mood
        self.energy = energy
        self.sleepQuality = sleepQuality
        self.sideEffects = sideEffects
        self.workout = workout
        self.goalProgress = goalProgress
        self.appetite = appetite
    }

    var formattedWeight: String? {
        guard let weight else { return nil }
        let unit = (weightUnitRaw?.trimmingCharacters(in: .whitespacesAndNewlines)).flatMap { $0.isEmpty ? nil : $0 } ?? DiaryWeightUnit.kg.rawValue
        return "Weight \(weight.formatted()) \(unit)"
    }
}

// MARK: - Active Peptide (SwiftData — local)

@Model
final class ActivePeptide {
    var peptideID: String
    var peptideName: String
    var dosage: String
    var frequency: String // daily, eod, twice_weekly, weekly
    var route: String
    var startDate: Date
    var endDate: Date?
    var reminderHour: Int
    var reminderMinute: Int
    var reminderWindowMins: Int
    var supplyRemaining: Double?
    var supplyUnit: String?
    var isActive: Bool

    init(
        peptideID: String = "",
        peptideName: String = "",
        dosage: String = "",
        frequency: String = "daily",
        route: String = "SubQ",
        startDate: Date = .now,
        reminderHour: Int = 8,
        reminderMinute: Int = 0,
        reminderWindowMins: Int = 60
    ) {
        self.peptideID = peptideID
        self.peptideName = peptideName
        self.dosage = dosage
        self.frequency = frequency
        self.route = route
        self.startDate = startDate
        self.endDate = nil
        self.reminderHour = reminderHour
        self.reminderMinute = reminderMinute
        self.reminderWindowMins = reminderWindowMins
        self.supplyRemaining = nil
        self.supplyUnit = nil
        self.isActive = true
    }
}

// MARK: - Health Metric (SwiftData — local)

@Model
final class HealthMetric {
    var date: Date
    var energy: Int? // 1-5
    var mood: Int?
    var recovery: Int?
    var pain: Int?
    var sleepQuality: Int?
    var skin: Int?
    var weight: Double?
    var notes: String?

    init(date: Date = .now) {
        self.date = date
    }
}

// MARK: - Supplement / Medicine Tracker

enum TrackableItemType: String, Codable, CaseIterable, Identifiable {
    case peptide
    case trtHormone
    case supplement
    case medication
    case other

    var id: String { rawValue }

    var label: String {
        switch self {
        case .peptide: "Peptide"
        case .trtHormone: "TRT / hormone"
        case .supplement: "Supplement"
        case .medication: "Medication"
        case .other: "Other item"
        }
    }

    var icon: String {
        switch self {
        case .peptide: "atom"
        case .trtHormone: "waveform.path.ecg"
        case .supplement: "leaf.fill"
        case .medication: "cross.case.fill"
        case .other: "square.grid.2x2.fill"
        }
    }
}

enum DoseScheduleType: String, Codable, CaseIterable, Identifiable {
    case daily
    case weekly
    case monthly
    case everyNDays

    var id: String { rawValue }

    var label: String {
        switch self {
        case .daily: "Daily"
        case .weekly: "Weekly"
        case .monthly: "Monthly"
        case .everyNDays: "Every X days"
        }
    }
}

enum DosePlanStatus: String, Codable, CaseIterable {
    case active
    case paused
    case completed
    case archived
}

enum ScheduledDoseStatus: String, Codable, CaseIterable {
    case planned
    case completed
    case skipped
    case missed
}

@Model
final class TrackableItem {
    var itemID: String
    var name: String
    var typeRaw: String
    var notes: String?
    var defaultDoseAmount: String?
    var defaultUnit: String?
    var route: String?
    var createdAt: Date
    var archivedAt: Date?

    init(
        itemID: String = UUID().uuidString,
        name: String,
        typeRaw: String = TrackableItemType.other.rawValue,
        notes: String? = nil,
        defaultDoseAmount: String? = nil,
        defaultUnit: String? = nil,
        route: String? = nil,
        createdAt: Date = .now,
        archivedAt: Date? = nil
    ) {
        self.itemID = itemID
        self.name = name
        self.typeRaw = typeRaw
        self.notes = notes
        self.defaultDoseAmount = defaultDoseAmount
        self.defaultUnit = defaultUnit
        self.route = route
        self.createdAt = createdAt
        self.archivedAt = archivedAt
    }

    var type: TrackableItemType {
        get { TrackableItemType(rawValue: typeRaw) ?? .other }
        set { typeRaw = newValue.rawValue }
    }
}

@Model
final class DosePlan {
    var planID: String
    var itemID: String?
    var itemName: String
    var itemTypeRaw: String
    var doseAmount: String
    var doseUnit: String
    var route: String?
    var injectionSite: String?
    var scheduleTypeRaw: String
    var intervalDays: Int
    var selectedWeekdays: [Int]
    var startDate: Date
    var endDate: Date?
    var durationWeeks: Int?
    var durationMonths: Int?
    var occurrenceLimit: Int?
    var reminderHour: Int
    var reminderMinute: Int
    var notificationEnabled: Bool
    var statusRaw: String
    var notes: String?
    var createdAt: Date
    var updatedAt: Date

    init(
        planID: String = UUID().uuidString,
        itemID: String? = nil,
        itemName: String,
        itemTypeRaw: String = TrackableItemType.other.rawValue,
        doseAmount: String,
        doseUnit: String,
        route: String? = nil,
        injectionSite: String? = nil,
        scheduleTypeRaw: String = DoseScheduleType.daily.rawValue,
        intervalDays: Int = 1,
        selectedWeekdays: [Int] = [],
        startDate: Date = .now,
        endDate: Date? = nil,
        durationWeeks: Int? = nil,
        durationMonths: Int? = nil,
        occurrenceLimit: Int? = nil,
        reminderHour: Int = 8,
        reminderMinute: Int = 0,
        notificationEnabled: Bool = false,
        statusRaw: String = DosePlanStatus.active.rawValue,
        notes: String? = nil,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.planID = planID
        self.itemID = itemID
        self.itemName = itemName
        self.itemTypeRaw = itemTypeRaw
        self.doseAmount = doseAmount
        self.doseUnit = doseUnit
        self.route = route
        self.injectionSite = injectionSite
        self.scheduleTypeRaw = scheduleTypeRaw
        self.intervalDays = max(1, intervalDays)
        self.selectedWeekdays = selectedWeekdays
        self.startDate = startDate
        self.endDate = endDate
        self.durationWeeks = durationWeeks
        self.durationMonths = durationMonths
        self.occurrenceLimit = occurrenceLimit
        self.reminderHour = reminderHour
        self.reminderMinute = reminderMinute
        self.notificationEnabled = notificationEnabled
        self.statusRaw = statusRaw
        self.notes = notes
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var itemType: TrackableItemType {
        get { TrackableItemType(rawValue: itemTypeRaw) ?? .other }
        set { itemTypeRaw = newValue.rawValue }
    }

    var scheduleType: DoseScheduleType {
        get { DoseScheduleType(rawValue: scheduleTypeRaw) ?? .daily }
        set { scheduleTypeRaw = newValue.rawValue }
    }

    var status: DosePlanStatus {
        get { DosePlanStatus(rawValue: statusRaw) ?? .active }
        set { statusRaw = newValue.rawValue }
    }

    var doseSummary: String {
        [doseAmount, doseUnit].filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.joined(separator: " ")
    }

    func frequencySummary(calendar: Calendar = .current) -> String {
        switch scheduleType {
        case .daily:
            return "Daily"
        case .weekly:
            guard !selectedWeekdays.isEmpty else { return "Weekly" }
            let days = selectedWeekdays.sorted().map { calendar.weekdaySymbols[safe: $0 - 1] ?? "day" }
            let dayLabel = days.joined(separator: ", ")
            if days.count == 2 {
                return "Twice weekly: \(dayLabel)"
            }
            return "Weekly: \(dayLabel)"
        case .monthly:
            return "Monthly"
        case .everyNDays:
            return "Every \(max(1, intervalDays)) days"
        }
    }

    func plainEnglishSummary(calendar: Calendar = .current) -> String {
        let frequency: String
        switch scheduleType {
        case .daily:
            frequency = "daily"
        case .weekly:
            if selectedWeekdays.isEmpty {
                frequency = "weekly"
            } else {
                let days = selectedWeekdays.sorted().map { calendar.weekdaySymbols[safe: $0 - 1] ?? "day" }
                frequency = days.count == 2
                    ? "twice weekly on \(days.joined(separator: ", "))"
                    : "weekly on \(days.joined(separator: ", "))"
            }
        case .monthly:
            frequency = "monthly"
        case .everyNDays:
            frequency = "every \(max(1, intervalDays)) days"
        }

        let time = String(format: "%02d:%02d", reminderHour, reminderMinute)
        let duration: String
        if let durationWeeks {
            duration = " for \(durationWeeks) weeks"
        } else if let durationMonths {
            duration = " for \(durationMonths) months"
        } else if let occurrenceLimit {
            duration = " for \(occurrenceLimit) occurrences"
        } else if let endDate {
            duration = " until \(endDate.formatted(.dateTime.month(.abbreviated).day().year()))"
        } else {
            duration = " for the next 90 days"
        }
        let context = [route, injectionSite]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: " · ")
        let contextSuffix = context.isEmpty ? "" : " · \(context)"
        return "\(itemName) - \(doseSummary) \(frequency) at \(time)\(duration)\(contextSuffix)"
    }
}

@Model
final class ScheduledDoseEntry {
    var entryID: String
    var planID: String
    var itemID: String?
    var itemName: String
    var itemTypeRaw: String
    var scheduledAt: Date
    var doseAmount: String
    var doseUnit: String
    var route: String?
    var injectionSite: String?
    var statusRaw: String
    var completedAt: Date?
    var userNote: String?
    var notificationID: String?

    init(
        entryID: String,
        planID: String,
        itemID: String? = nil,
        itemName: String,
        itemTypeRaw: String,
        scheduledAt: Date,
        doseAmount: String,
        doseUnit: String,
        route: String? = nil,
        injectionSite: String? = nil,
        statusRaw: String = ScheduledDoseStatus.planned.rawValue,
        completedAt: Date? = nil,
        userNote: String? = nil,
        notificationID: String? = nil
    ) {
        self.entryID = entryID
        self.planID = planID
        self.itemID = itemID
        self.itemName = itemName
        self.itemTypeRaw = itemTypeRaw
        self.scheduledAt = scheduledAt
        self.doseAmount = doseAmount
        self.doseUnit = doseUnit
        self.route = route
        self.injectionSite = injectionSite
        self.statusRaw = statusRaw
        self.completedAt = completedAt
        self.userNote = userNote
        self.notificationID = notificationID ?? "scheduled-dose-\(entryID)"
    }

    var status: ScheduledDoseStatus {
        get { ScheduledDoseStatus(rawValue: statusRaw) ?? .planned }
        set { statusRaw = newValue.rawValue }
    }

    var doseSummary: String {
        [doseAmount, doseUnit].filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.joined(separator: " ")
    }

    static func stableID(planID: String, scheduledAt: Date) -> String {
        "\(planID)-\(Int(scheduledAt.timeIntervalSince1970))"
    }
}

struct SupplementScheduleGenerator {
    static let defaultRollingWindowDays = 90
    static let maxGeneratedEntries = 730

    static func entries(for plan: DosePlan, calendar: Calendar = .current) -> [ScheduledDoseEntry] {
        let start = scheduledDate(on: plan.startDate, hour: plan.reminderHour, minute: plan.reminderMinute, calendar: calendar)
        var dates: [Date] = []

        switch plan.scheduleType {
        case .daily:
            dates = sequenceDates(start: start, step: .day, value: 1, plan: plan, calendar: calendar)
        case .everyNDays:
            dates = sequenceDates(start: start, step: .day, value: max(1, plan.intervalDays), plan: plan, calendar: calendar)
        case .weekly:
            dates = weeklyDates(start: start, plan: plan, calendar: calendar)
        case .monthly:
            dates = sequenceDates(start: start, step: .month, value: 1, plan: plan, calendar: calendar)
        }

        return dates.prefix(maxGeneratedEntries).map { date in
            ScheduledDoseEntry(
                entryID: ScheduledDoseEntry.stableID(planID: plan.planID, scheduledAt: date),
                planID: plan.planID,
                itemID: plan.itemID,
                itemName: plan.itemName,
                itemTypeRaw: plan.itemTypeRaw,
                scheduledAt: date,
                doseAmount: plan.doseAmount,
                doseUnit: plan.doseUnit,
                route: plan.route,
                injectionSite: plan.injectionSite
            )
        }
    }

    private static func sequenceDates(
        start: Date,
        step: Calendar.Component,
        value: Int,
        plan: DosePlan,
        calendar: Calendar
    ) -> [Date] {
        var dates: [Date] = []
        var current = start
        while shouldInclude(current, start: start, count: dates.count, plan: plan, calendar: calendar) {
            dates.append(current)
            guard let next = calendar.date(byAdding: step, value: value, to: current), next > current else { break }
            current = scheduledDate(on: next, hour: plan.reminderHour, minute: plan.reminderMinute, calendar: calendar)
        }
        return dates
    }

    private static func weeklyDates(start: Date, plan: DosePlan, calendar: Calendar) -> [Date] {
        let weekdays = plan.selectedWeekdays.isEmpty ? [calendar.component(.weekday, from: start)] : plan.selectedWeekdays.sorted()
        var dates: [Date] = []
        var current = start
        while shouldInclude(current, start: start, count: dates.count, plan: plan, calendar: calendar) {
            if weekdays.contains(calendar.component(.weekday, from: current)) {
                dates.append(scheduledDate(on: current, hour: plan.reminderHour, minute: plan.reminderMinute, calendar: calendar))
            }
            guard let next = calendar.date(byAdding: .day, value: 1, to: current), next > current else { break }
            current = next
        }
        return dates
    }

    private static func shouldInclude(
        _ date: Date,
        start: Date,
        count: Int,
        plan: DosePlan,
        calendar: Calendar
    ) -> Bool {
        if count >= maxGeneratedEntries { return false }
        if let occurrenceLimit = plan.occurrenceLimit { return count < occurrenceLimit }
        if let durationWeeks = plan.durationWeeks {
            let endExclusive = calendar.date(byAdding: .day, value: durationWeeks * 7, to: start) ?? start
            return date < endExclusive
        }
        if let durationMonths = plan.durationMonths {
            let endExclusive = calendar.date(byAdding: .month, value: durationMonths, to: start) ?? start
            return date < endExclusive
        }
        if let endDate = plan.endDate {
            let endOfDay = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: endDate)) ?? endDate
            return date < endOfDay
        }
        let rollingEnd = calendar.date(byAdding: .day, value: defaultRollingWindowDays, to: start) ?? start
        return date < rollingEnd
    }

    private static func scheduledDate(on date: Date, hour: Int, minute: Int, calendar: Calendar) -> Date {
        var components = calendar.dateComponents([.year, .month, .day], from: date)
        components.hour = hour
        components.minute = minute
        components.second = 0
        return calendar.date(from: components) ?? date
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
