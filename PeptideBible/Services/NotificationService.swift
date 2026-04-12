import Foundation
import UserNotifications

// MARK: - Notification Service

final class NotificationService {
    static let shared = NotificationService()

    private init() {}

    // MARK: - Permission

    func requestPermission() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .badge, .sound])
        } catch {
            return false
        }
    }

    func checkPermission() async -> UNAuthorizationStatus {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
    }

    // MARK: - Dose Reminders

    func scheduleDoseReminder(for peptide: ActivePeptide) {
        let content = UNMutableNotificationContent()
        content.title = "Time for \(peptide.peptideName)"
        content.body = "\(String(format: "%.0f", peptide.dosage)) \(peptide.doseUnit) \(peptide.route)"
        content.sound = .default
        content.categoryIdentifier = "DOSE_REMINDER"

        var dateComponents = DateComponents()
        dateComponents.hour = peptide.reminderHour
        dateComponents.minute = peptide.reminderMinute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(
            identifier: "dose-\(peptide.peptideID.uuidString)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    func cancelDoseReminder(for peptideID: UUID) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: ["dose-\(peptideID.uuidString)"])
    }

    // MARK: - Supply Alert

    func scheduleSupplyAlert(peptideName: String, peptideID: UUID, daysRemaining: Int) {
        guard daysRemaining <= 14 else { return }

        let content = UNMutableNotificationContent()
        content.title = "\(peptideName) running low"
        content.body = "Approximately \(daysRemaining) days of supply remaining. Time to reorder."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "supply-\(peptideID.uuidString)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    // MARK: - Nag Mode

    func scheduleNagReminder(for peptide: ActivePeptide, delayMinutes: Int = 10) {
        let content = UNMutableNotificationContent()
        content.title = "Don't forget: \(peptide.peptideName)"
        content.body = "You haven't logged your dose yet."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: TimeInterval(delayMinutes * 60),
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: "nag-\(peptide.peptideID.uuidString)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    // MARK: - Cancel All

    func cancelAllReminders() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
