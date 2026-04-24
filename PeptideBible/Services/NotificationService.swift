import Foundation
import UserNotifications

// MARK: - Notification Service

enum NotificationPermissionStepState: Equatable {
    case readyToAsk
    case requesting
    case authorized
    case denied

    init(status: UNAuthorizationStatus) {
        switch status {
        case .notDetermined:
            self = .readyToAsk
        case .authorized, .provisional, .ephemeral:
            self = .authorized
        case .denied:
            self = .denied
        @unknown default:
            self = .denied
        }
    }
}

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
        content.body = "\(peptide.dosage) \(peptide.route)"
        content.sound = .default
        content.categoryIdentifier = "DOSE_REMINDER"

        var dateComponents = DateComponents()
        dateComponents.hour = peptide.reminderHour
        dateComponents.minute = peptide.reminderMinute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(
            identifier: "dose-\(peptide.peptideID)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    func cancelDoseReminder(for peptideID: String) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: ["dose-\(peptideID)"])
    }

    // MARK: - Supply Alert

    func scheduleSupplyAlert(peptideName: String, peptideID: String, daysRemaining: Int) {
        guard daysRemaining <= 14 else { return }

        let content = UNMutableNotificationContent()
        content.title = "\(peptideName) running low"
        content.body = "Approximately \(daysRemaining) days of supply remaining. Time to reorder."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "supply-\(peptideID)",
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
            identifier: "nag-\(peptide.peptideID)",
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
