import SwiftUI

// MARK: - PBOnboardingChrome
// Progress header shared across every onboarding step in the Phase 2
// redesign. Matches the `StepChrome` component in
// design-handoff/.../components/Onboarding.jsx:
//
//   [<back>                                      SKIP]
//   ────────────█▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒────
//
// Drop at the top of each step view. CTA bar companion is PBOnboardingCTABar.

struct PBOnboardingChrome: View {
    let step: Int
    let total: Int
    let label: String
    var onBack: () -> Void = {}
    var onSkip: (() -> Void)? = nil

    private var progress: CGFloat { CGFloat(step) / CGFloat(total) }

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 0) {
                if step > 1 {
                    chromeButton(icon: "chevron.left", disabled: false, action: onBack)
                } else {
                    Color.clear.frame(width: 34, height: 34)
                }
                Spacer()
                if let onSkip {
                    Button("SKIP", action: onSkip)
                        .font(PBType.mono(12, weight: .semibold))
                        .tracking(1.0)
                        .foregroundColor(PB.Text.secondary)
                        .padding(.horizontal, 10)
                        .frame(height: 34)
                } else {
                    Color.clear.frame(width: 34, height: 34)
                }
            }
            .frame(height: 34)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.10)).frame(height: 5)
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [PB.Accent.a500, PB.Accent.a300, PB.Gold.g500.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * progress, height: 5)
                        .shadow(color: PB.Accent.a500.opacity(0.55), radius: 8)
                        .animation(.spring(response: 0.38, dampingFraction: 0.85), value: progress)
                }
            }
            .frame(height: 5)
        }
        .padding(.horizontal, PB.Space.s5)
        .padding(.top, PB.Space.s2)
        .padding(.bottom, PB.Space.s2)
    }

    private func chromeButton(icon: String, disabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(disabled ? PB.Text.quaternary.opacity(0.5) : PB.Text.secondary)
                .frame(width: 34, height: 34)
                .background(
                    Circle()
                        .fill(disabled ? Color.clear : PB.Surface.bg3)
                        .overlay(Circle().stroke(disabled ? Color.clear : PB.Hairline.regular, lineWidth: 1))
                )
        }
        .buttonStyle(.plain)
        .disabled(disabled)
    }
}

// MARK: - PBOnboardingCTABar
// Sticky bottom bar with a primary accent CTA, optional secondary text
// action, and tertiary helper line. Enforces the 28pt home-indicator inset.

struct PBOnboardingCTABar: View {
    let primary: String
    var secondary: String? = nil
    var tertiary: String? = nil
    var primaryDisabled: Bool = false
    var onPrimary: () -> Void
    var onSecondary: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 4) {
            if let tertiary {
                Text(tertiary)
                    .font(PBType.bodySmall)
                    .foregroundColor(PB.Text.tertiary)
                    .padding(.bottom, 6)
            }
            Button(action: onPrimary) {
                HStack(spacing: 6) {
                    Text(primary)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .semibold))
                }
            }
            .buttonStyle(PBSolidButtonStyle(tone: .accent))
            .disabled(primaryDisabled)
            .opacity(primaryDisabled ? 0.4 : 1)

            if let secondary, let onSecondary {
                Button(secondary, action: onSecondary)
                    .font(PBType.sans(13))
                    .foregroundColor(PB.Text.tertiary)
                    .padding(.top, 2)
                    .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, PB.Space.s4)
        .padding(.top, PB.Space.s3)
        .padding(.bottom, PB.SafeArea.ctaBottomInset)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                colors: [PB.Surface.bg0, PB.Surface.bg0.opacity(0)],
                startPoint: .bottom,
                endPoint: .top
            )
            .ignoresSafeArea(edges: .bottom)
        )
    }
}

#Preview {
    VStack(spacing: 0) {
        PBOnboardingChrome(step: 3, total: 11, label: "Goals", onSkip: {})
        Spacer()
        PBOnboardingCTABar(primary: "Continue", tertiary: "Takes about 60 seconds") {}
    }
    .background(PB.Surface.bg1)
    .preferredColorScheme(.dark)
}
