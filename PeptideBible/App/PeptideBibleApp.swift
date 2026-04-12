import SwiftUI
import SwiftData

@main
struct PeptideBibleApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
        .modelContainer(for: [
            UserProfile.self,
            DoseLog.self,
            ActivePeptide.self,
            HealthMetric.self,
            ProgressPhoto.self,
            PeptideBookmark.self,
            DoseProtocol.self
        ])
    }
}
