import SwiftUI
import SwiftData

@main
struct PeptideBibleApp: App {
    init() {
        RevenueCatConfiguration.configureIfNeeded()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
        .modelContainer(for: [
            UserProfile.self,
            DoseLog.self,
            ActivePeptide.self,
            HealthMetric.self
        ])
    }
}
