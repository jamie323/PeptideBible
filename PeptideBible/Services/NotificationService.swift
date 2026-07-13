import Foundation
import UserNotifications

// MARK: - Notification Service

private final class TrackerNotificationForegroundDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .list, .sound, .badge])
    }
}

private enum TrackerNotificationID {
    static let reminderCategory = "SUPPLEMENT_TRACKER_REMINDER"
    static let legacyDoseCategory = "DOSE_REMINDER"
    static let takenAction = "TRACKER_DOSE_TAKEN"
    static let skippedAction = "TRACKER_DOSE_SKIPPED"
}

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

    private let foregroundDelegate = TrackerNotificationForegroundDelegate()
    private var reminderAuthorizationOptions: UNAuthorizationOptions {
        var options: UNAuthorizationOptions = [.alert, .badge, .sound]
        if #available(iOS 15.0, *) {
            options.insert(.timeSensitive)
        }
        return options
    }

    private init() {
        UNUserNotificationCenter.current().delegate = foregroundDelegate
        registerTrackerNotificationCategories()
    }

    private func registerTrackerNotificationCategories() {
        let takenAction = UNNotificationAction(
            identifier: TrackerNotificationID.takenAction,
            title: "Taken",
            options: [.foreground]
        )
        let skippedAction = UNNotificationAction(
            identifier: TrackerNotificationID.skippedAction,
            title: "Skip",
            options: [.foreground]
        )
        let trackerReminder = UNNotificationCategory(
            identifier: TrackerNotificationID.reminderCategory,
            actions: [takenAction, skippedAction],
            intentIdentifiers: [],
            options: [.customDismissAction]
        )
        let legacyDoseReminder = UNNotificationCategory(
            identifier: TrackerNotificationID.legacyDoseCategory,
            actions: [takenAction, skippedAction],
            intentIdentifiers: [],
            options: [.customDismissAction]
        )
        UNUserNotificationCenter.current().setNotificationCategories([trackerReminder, legacyDoseReminder])
    }

    // MARK: - Permission

    func requestPermission() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(options: reminderAuthorizationOptions)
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
        content.title = "Tracker reminder"
        content.subtitle = peptide.peptideName
        content.body = "\(peptide.peptideName) - \(peptide.dosage) \(peptide.route)"
        content.sound = .default
        content.summaryArgument = peptide.peptideName
        content.badge = NSNumber(value: 1)
        if #available(iOS 15.0, *) {
            content.interruptionLevel = .timeSensitive
            content.relevanceScore = 1.0
        }
        content.categoryIdentifier = TrackerNotificationID.legacyDoseCategory
        content.threadIdentifier = "supplement-tracker-legacy-\(peptide.peptideID)"
        content.targetContentIdentifier = peptide.peptideID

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

    // MARK: - Supplement / Medicine Tracker Reminders

    func scheduleNotifications(for plan: DosePlan, entries: [ScheduledDoseEntry]) {
        guard plan.notificationEnabled, plan.status == .active else { return }
        let futureEntries = Array(entries
            .filter { $0.scheduledAt > .now && $0.status == .planned }
            .sorted { $0.scheduledAt < $1.scheduledAt }
            .prefix(60))
        guard !futureEntries.isEmpty else { return }

        let schedule = { [weak self] in
            guard let self else { return }
            for entry in futureEntries {
                self.scheduleScheduledDoseNotification(for: entry, plan: plan)
            }
        }

        UNUserNotificationCenter.current().getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .authorized, .provisional, .ephemeral:
                schedule()
            case .notDetermined:
                UNUserNotificationCenter.current().requestAuthorization(options: self.reminderAuthorizationOptions) { granted, _ in
                    guard granted else { return }
                    schedule()
                }
            case .denied:
                return
            @unknown default:
                return
            }
        }
    }

    func scheduleScheduledDoseNotification(for entry: ScheduledDoseEntry, plan: DosePlan) {
        guard entry.scheduledAt > .now, entry.status == .planned else { return }

        let content = UNMutableNotificationContent()
        content.title = "Tracker reminder"
        content.subtitle = entry.itemName
        let dose = entry.doseSummary.trimmingCharacters(in: .whitespacesAndNewlines)
        if dose.isEmpty {
            content.body = "\(entry.itemName) is due now."
        } else {
            content.body = "\(entry.itemName) - \(dose) is due now."
        }
        content.sound = .default
        content.summaryArgument = entry.itemName
        content.badge = NSNumber(value: 1)
        if #available(iOS 15.0, *) {
            content.interruptionLevel = .timeSensitive
            content.relevanceScore = 1.0
        }
        content.categoryIdentifier = TrackerNotificationID.reminderCategory
        content.threadIdentifier = "supplement-tracker-\(plan.planID)"
        content.targetContentIdentifier = entry.entryID
        var userInfo: [String: String] = [
            "planID": plan.planID,
            "entryID": entry.entryID
        ]
        if let itemID = entry.itemID {
            userInfo["itemID"] = itemID
        }
        content.userInfo = userInfo

        guard let trigger = notificationTrigger(for: entry.scheduledAt) else { return }
        let identifier = entry.notificationID ?? "scheduled-dose-\(entry.entryID)"
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request) { error in
            if let error {
                print("Failed to schedule tracker notification \(identifier): \(error.localizedDescription)")
            }
        }
    }

    private func notificationTrigger(for date: Date) -> UNNotificationTrigger? {
        let secondsUntilFire = date.timeIntervalSinceNow
        guard secondsUntilFire > 1 else { return nil }

        if secondsUntilFire <= 60 {
            return UNTimeIntervalNotificationTrigger(timeInterval: max(5, secondsUntilFire), repeats: false)
        }

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute, .second],
            from: date
        )
        return UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
    }

    func cancelScheduledDoseNotification(for entry: ScheduledDoseEntry) {
        let identifier = entry.notificationID ?? "scheduled-dose-\(entry.entryID)"
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }

    func cancelScheduledDoseNotifications(for planID: String) {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            let identifiers = requests
                .map(\.identifier)
                .filter { $0.contains(planID) }
            guard !identifiers.isEmpty else { return }
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
        }
    }

    func rescheduleNotifications(for plan: DosePlan, entries: [ScheduledDoseEntry]) {
        cancelScheduledDoseNotifications(for: plan.planID)
        scheduleNotifications(for: plan, entries: entries)
    }

    func pendingTrackerNotificationCount(planID: String) async -> Int {
        await withCheckedContinuation { continuation in
            UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
                continuation.resume(returning: requests.filter { $0.identifier.contains(planID) }.count)
            }
        }
    }

    // MARK: - Supply Alert

    func scheduleSupplyAlert(peptideName: String, peptideID: String, daysRemaining: Int) {
        guard daysRemaining <= 14 else { return }

        let content = UNMutableNotificationContent()
        content.title = "Supply log"
        content.body = "Approximately \(daysRemaining) days left in your saved tracker."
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
        content.body = "You haven't added today's tracker log yet."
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
