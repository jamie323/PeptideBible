import Foundation

// MARK: - Reminder Service
// Manages the logic for dose scheduling, snooze, and nag mode

@Observable
final class ReminderService {
    static let shared = ReminderService()

    private init() {}

    // MARK: - Check if dose is due

    func isDoseDue(for peptide: ActivePeptide, on date: Date = .now) -> Bool {
        guard peptide.isActive else { return false }

        let calendar = Calendar.current
        let daysSinceStart = calendar.dateComponents([.day], from: peptide.startDate, to: date).day ?? 0

        switch peptide.frequency {
        case "daily":
            return true
        case "eod": // every other day
            return daysSinceStart % 2 == 0
        case "twice_weekly":
            let weekday = calendar.component(.weekday, from: date)
            return weekday == 2 || weekday == 5 // Mon + Thu
        case "weekly":
            let startWeekday = calendar.component(.weekday, from: peptide.startDate)
            let currentWeekday = calendar.component(.weekday, from: date)
            return startWeekday == currentWeekday
        default:
            return true
        }
    }

    // MARK: - Supply calculation

    func estimatedDaysRemaining(for peptide: ActivePeptide) -> Int? {
        guard let supply = peptide.supplyRemaining, supply > 0 else { return nil }

        let dosesPerWeek: Double = switch peptide.frequency {
        case "daily": 7
        case "eod": 3.5
        case "twice_weekly": 2
        case "weekly": 1
        default: 7
        }

        let doseAmount = Double(peptide.dosage) ?? 1
        let dosesRemaining = supply / doseAmount
        let weeksRemaining = dosesRemaining / dosesPerWeek
        return Int(weeksRemaining * 7)
    }

    // MARK: - Snooze

    func snoozeDose(for peptide: ActivePeptide, minutes: Int = 30) {
        NotificationService.shared.cancelDoseReminder(for: peptide.peptideID)
        NotificationService.shared.scheduleNagReminder(for: peptide, delayMinutes: minutes)
    }
}
