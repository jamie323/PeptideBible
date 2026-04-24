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
        let sub: String
        let icon: String
    }

    private var items: [PrefItem] { [
        PrefItem(name: "Evidence updates", sub: "New studies on peptides you follow", icon: "doc.text.magnifyingglass"),
        PrefItem(name: "Ranking changes", sub: "When your tracked peptides move", icon: "chart.line.uptrend.xyaxis"),
        PrefItem(name: "Pipeline alerts", sub: "Phase transitions on watchlist items", icon: "flask"),
        PrefItem(name: "Dose reminders", sub: "Scheduled doses, never miss a day", icon: "syringe"),
        PrefItem(name: "Supply alerts", sub: "When your vials are running low", icon: "pill")
    ] }

    var body: some View {
        VStack(spacing: 0) {
            PBOnboardingChrome(step: 10, total: 11, label: "Notifications", onBack: onBack, onSkip: onNext)
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Image(systemName: "bell")
                        .font(.system(size: 22))
                        .foregroundColor(PB.Accent.a300)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(PB.Accent.bg)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(PB.Accent.a500.opacity(0.30), lineWidth: 1)
                                )
                        )
                        .padding(.bottom, 8)

                    Text("Stay in the loop.")
                        .font(PBType.sans(30, weight: .semibold))
                        .tracking(-0.6)
                        .foregroundColor(PB.Text.primary)
                    Text("Turn on notifications for what's worth interrupting for.")
                        .font(PBType.sans(14.5))
                        .foregroundColor(PB.Text.secondary)
                        .lineSpacing(2)

                    VStack(spacing: 0) {
                        ForEach(Array(items.enumerated()), id: \.element.id) { idx, item in
                            prefRow(item: item, isOn: toggles[idx], isLast: idx == items.count - 1) {
                                toggles[idx].toggle()
                            }
                        }
                    }
                    .padding(.top, 22)
                }
                .padding(.horizontal, 20)
                .padding(.top, 28)
                .padding(.bottom, 130)
            }
            .scrollIndicators(.hidden)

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

    private func prefRow(item: PrefItem, isOn: Bool, isLast: Bool, toggle: @escaping () -> Void) -> some View {
        HStack(spacing: 12) {
            Image(systemName: item.icon)
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(PB.Accent.a300)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(PBType.sans(14, weight: .semibold))
                    .foregroundColor(PB.Text.primary)
                Text(item.sub)
                    .font(PBType.sans(12))
                    .foregroundColor(PB.Text.tertiary)
            }
            Spacer()
            pillToggle(on: isOn, action: toggle)
        }
        .padding(.vertical, 14)
        .overlay(alignment: .bottom) {
            if !isLast { Rectangle().fill(PB.Hairline.regular).frame(height: 1) }
        }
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
