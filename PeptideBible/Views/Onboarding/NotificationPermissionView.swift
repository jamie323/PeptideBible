import SwiftUI

// MARK: - NotificationPermissionView (redesign v1, step 10)
// Implements `S10Notifications` — 5-item notification preference list with
// toggles + Enable / Maybe-later CTAs. Real permission prompt handled via
// NotificationService when the user taps Enable.

struct NotificationPermissionView: View {
    var onNext: () -> Void = {}
    var onBack: () -> Void = {}
    @Environment(\.openURL) private var openURL
    @State private var permissionState: NotificationPermissionStepState = .readyToAsk
    @State private var toggles: [Bool] = [true, true, true, true, false]

    private struct PrefItem: Identifiable {
        let id = UUID()
        let name: String
        let icon: String
    }

    private var items: [PrefItem] { [
        PrefItem(name: "Keep me posted", icon: "bell.badge.fill"),
        PrefItem(name: "Evidence updates", icon: "doc.text.magnifyingglass"),
        PrefItem(name: "Ranking changes", icon: "chart.line.uptrend.xyaxis"),
        PrefItem(name: "Pipeline alerts", icon: "flask.fill"),
        PrefItem(name: "Log reminders", icon: "bell.badge")
    ] }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingStep(
                step: 10,
                label: "Alerts",
                title: "Pick what we ping you about.",
                onBack: onBack,
                onSkip: onNext
            ) {
                VStack(spacing: PB.Space.s2) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { idx, item in
                        prefRow(item: item, isOn: toggles[idx]) {
                            toggles[idx].toggle()
                        }
                    }
                }
            }

            PBOnboardingCTABar(
                primary: primaryTitle,
                secondary: secondaryTitle,
                onPrimary: { Task { await handlePrimary() } },
                onSecondary: { onNext() }
            )
        }
        .task { await refresh() }
    }

    private var primaryTitle: String {
        switch permissionState {
        case .readyToAsk, .requesting: "Enable Notifications"
        case .authorized:              "Continue"
        case .denied:                  "Open Settings"
        }
    }

    private var secondaryTitle: String? {
        permissionState == .readyToAsk ? "Maybe later" : nil
    }

    private func refresh() async {
        let status = await NotificationService.shared.checkPermission()
        permissionState = NotificationPermissionStepState(status: status)
    }

    private func handlePrimary() async {
        switch permissionState {
        case .readyToAsk:
            permissionState = .requesting
            let granted = await NotificationService.shared.requestPermission()
            if granted {
                permissionState = .authorized
                onNext()
            } else {
                await refresh()
            }
        case .authorized:
            onNext()
        case .denied:
            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
        case .requesting:
            break
        }
    }

    private func prefRow(item: PrefItem, isOn: Bool, toggle: @escaping () -> Void) -> some View {
        HStack(spacing: 12) {
            Image(systemName: item.icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(PB.Accent.a300)
                .frame(width: 42, height: 42)
                .background(Circle().fill(PB.Accent.bg))
            Text(item.name)
                .font(PBType.title3)
                .foregroundColor(PB.Text.primary)
            Spacer()
            pillToggle(on: isOn, action: toggle)
        }
        .padding(PB.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.lg)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }

    private func pillToggle(on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack(alignment: on ? .trailing : .leading) {
                Capsule()
                    .fill(on ? PB.Accent.a500 : Color.white.opacity(0.08))
                    .frame(width: 40, height: 24)
                    .overlay(
                        Capsule().stroke(
                            on ? Color.clear : PB.Hairline.stronger,
                            lineWidth: 1
                        )
                    )
                Circle()
                    .fill(on ? PB.Surface.bg0 : PB.Text.secondary)
                    .frame(width: 18, height: 18)
                    .padding(.horizontal, 3)
            }
        }
        .buttonStyle(.plain)
        .animation(.easeOut(duration: 0.18), value: on)
    }
}

#Preview {
    NotificationPermissionView()
        .background(PB.Surface.bg1)
        .preferredColorScheme(.dark)
}
