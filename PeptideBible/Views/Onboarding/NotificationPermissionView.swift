import SwiftUI

struct NotificationPermissionView: View {
    var body: some View {
        VStack(spacing: PBSpacing.xl) {
            Spacer()

            Image(systemName: "bell.badge.fill")
                .font(.system(size: 60))
                .foregroundStyle(PBColors.electricBlue)

            VStack(spacing: PBSpacing.sm) {
                Text("Stay in the Loop")
                    .font(PBFont.screenTitle)
                    .foregroundStyle(PBColors.textPrimary)

                Text("Get notified about what matters to you")
                    .font(PBFont.bodyMedium)
                    .foregroundStyle(PBColors.textSecondary)
            }

            VStack(alignment: .leading, spacing: PBSpacing.md) {
                NotificationOption(icon: "chart.line.uptrend.xyaxis", text: "Peptide ranking changes", detail: "When your tracked peptides move up or down")
                NotificationOption(icon: "doc.text.magnifyingglass", text: "New research & evidence", detail: "Fresh studies and clinical trial results")
                NotificationOption(icon: "flask.fill", text: "Secret Lab intel drops", detail: "Weekly classified research updates")
                NotificationOption(icon: "syringe.fill", text: "Dose reminders", detail: "Never miss your scheduled peptides")
                NotificationOption(icon: "exclamationmark.triangle", text: "Supply alerts", detail: "When your vials are running low")
            }
            .padding(.horizontal)

            Button {
                // Request notification permission
            } label: {
                Text("Enable Notifications")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PBPrimaryButtonStyle())
            .padding(.horizontal, PBSpacing.xl)

            Button("Maybe Later") { }
                .foregroundStyle(PBColors.textMuted)
                .font(PBFont.bodySmall)

            Spacer()
        }
    }
}

struct NotificationOption: View {
    let icon: String
    let text: String
    let detail: String

    var body: some View {
        HStack(spacing: PBSpacing.md) {
            Image(systemName: icon)
                .foregroundStyle(PBColors.electricBlue)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(text)
                    .font(PBFont.labelSmall)
                    .foregroundStyle(PBColors.textPrimary)
                Text(detail)
                    .font(PBFont.bodySmall)
                    .foregroundStyle(PBColors.textSecondary)
            }
        }
    }
}
