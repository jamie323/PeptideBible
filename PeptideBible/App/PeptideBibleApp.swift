import SwiftUI
import SwiftData

@main
struct PeptideBibleApp: App {
    init() {
        let launchRoute = AppLaunchRoute.current()
        if AppStartupPolicy.shouldConfigureRevenueCatOnLaunch(for: launchRoute) {
            RevenueCatConfiguration.configureIfNeeded()
        }
        // Dev convenience: `--reset-onboarding` clears the gate so the next
        // launch lands in onboarding without uninstalling the app.
        if ProcessInfo.processInfo.arguments.contains("--reset-onboarding") {
            UserDefaults.standard.set(false, forKey: "hasCompletedOnboarding")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
        .modelContainer(for: [
            UserProfile.self,
            DoseLog.self,
            DiaryNote.self,
            ActivePeptide.self,
            HealthMetric.self,
            TrackableItem.self,
            DosePlan.self,
            ScheduledDoseEntry.self
        ])
    }
}
