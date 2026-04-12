import SwiftUI

struct ReminderSettingsView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: PBSpacing.lg) {
                Text("Manage reminders for each peptide in your stack from the My Stack screen.")
                    .font(PBFont.bodyMedium)
                    .foregroundStyle(PBColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding()
            }
        }
        .background(PBColors.deepSpaceNavy)
        .navigationTitle("Reminders")
    }
}
