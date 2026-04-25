import SwiftUI
import UIKit

struct NotificationPermissionView: View {
    let onComplete: () -> Void

    @Environment(\.openURL) private var openURL
    @State private var permissionState: NotificationPermissionStepState = .readyToAsk
    @State private var isCheckingStatus = true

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
                NotificationOption(icon: "flask.fill", text: "Emerging research updates", detail: "New compounds and pipeline watch summaries")
                NotificationOption(icon: "syringe.fill", text: "Dose reminders", detail: "Never miss your scheduled peptides")
                NotificationOption(icon: "exclamationmark.triangle", text: "Supply alerts", detail: "When your vials are running low")
            }
            .padding(.horizontal)

            VStack(spacing: PBSpacing.md) {
                if isCheckingStatus {
                    ProgressView()
                        .tint(PBColors.electricBlue)
                } else {
                    primaryActionButton

                    secondaryAction

                    helperCopy
                }
            }
            .padding(.horizontal, PBSpacing.xl)

            Spacer()
        }
        .task {
            await refreshPermissionState()
        }
    }

    private var primaryActionButton: some View {
        Button {
            Task {
                await handlePrimaryAction()
            }
        } label: {
            Text(primaryButtonTitle)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(PBPrimaryButtonStyle())
        .disabled(permissionState == .requesting)
    }

    @ViewBuilder
    private var secondaryAction: some View {
        switch permissionState {
        case .readyToAsk:
            Button("Maybe Later", action: onComplete)
                .foregroundStyle(PBColors.textMuted)
                .font(PBFont.bodySmall)
        case .denied:
            Button("Open Settings") {
                guard let settingsURL = URL(string: UIApplication.openSettingsURLString) else { return }
                openURL(settingsURL)
            }
            .foregroundStyle(PBColors.electricBlue)
            .font(PBFont.bodySmall)
        case .authorized, .requesting:
            EmptyView()
        }
    }

    @ViewBuilder
    private var helperCopy: some View {
        switch permissionState {
        case .authorized:
            Text("Notifications are enabled. You can change this any time in Settings.")
                .font(PBFont.bodySmall)
                .foregroundStyle(PBColors.bioGreen)
                .multilineTextAlignment(.center)
        case .denied:
            Text("Notifications are currently off. You can continue now and enable them later in Settings.")
                .font(PBFont.bodySmall)
                .foregroundStyle(PBColors.textSecondary)
                .multilineTextAlignment(.center)
        case .requesting:
            Text("Waiting for your notification preference…")
                .font(PBFont.bodySmall)
                .foregroundStyle(PBColors.textSecondary)
                .multilineTextAlignment(.center)
        case .readyToAsk:
            EmptyView()
        }
    }

    private var primaryButtonTitle: String {
        switch permissionState {
        case .readyToAsk:
            "Enable Notifications"
        case .requesting:
            "Checking…"
        case .authorized, .denied:
            "Continue"
        }
    }

    private func refreshPermissionState() async {
        isCheckingStatus = true
        let status = await NotificationService.shared.checkPermission()
        permissionState = NotificationPermissionStepState(status: status)
        isCheckingStatus = false
    }

    private func handlePrimaryAction() async {
        switch permissionState {
        case .readyToAsk:
            permissionState = .requesting
            let granted = await NotificationService.shared.requestPermission()
            if granted {
                permissionState = .authorized
            } else {
                let status = await NotificationService.shared.checkPermission()
                permissionState = NotificationPermissionStepState(status: status)
            }
        case .authorized, .denied:
            onComplete()
        case .requesting:
            break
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
