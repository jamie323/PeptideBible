import SwiftUI

struct ReminderSettingsView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: PB.Space.s6) {
                Text("Manage reminders for each tracked item from the Tracker screen.")
                    .font(PBType.bodySmall)
                    .foregroundStyle(PB.Text.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
            }
        }
        .background(PB.Section.deepSpaceNavy)
        .navigationTitle("Reminders")
    }
}
