import SwiftUI

// MARK: - GoalsSelectionView (redesign v1, step 03)
// Implements `S03Goals` from Onboarding.jsx — 3-column square tiles.

struct GoalsSelectionView: View {
    @Binding var selectedGoals: Set<String>
    var onNext: () -> Void = {}
    var onBack: () -> Void = {}

    private let goals: [(name: String, icon: String)] = [
        ("Anti-Aging", "sparkles"),
        ("Weight Loss", "flame"),
        ("Muscle Growth", "figure.strengthtraining.traditional"),
        ("Cognitive", "brain"),
        ("Recovery", "heart"),
        ("Sleep", "moon"),
        ("Skin & Hair", "face.smiling"),
        ("Longevity", "hourglass"),
        ("Mood", "sun.max"),
        ("Sexual Health", "heart.fill"),
        ("Immune", "shield"),
        ("General Wellness", "leaf"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            PBOnboardingChrome(step: 3, total: 11, label: "Goals", onBack: onBack, onSkip: onNext)
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text("What are you\nresearching?")
                        .font(PBType.sans(30, weight: .semibold))
                        .tracking(-0.6)
                        .foregroundColor(PB.Text.primary)
                        .lineSpacing(1)
                    Text("Pick all that apply. We'll surface relevant peptides first.")
                        .font(PBType.sans(14.5))
                        .foregroundColor(PB.Text.secondary)
                        .lineSpacing(2)

                    LazyVGrid(
                        columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3),
                        spacing: 8
                    ) {
                        ForEach(goals, id: \.name) { goal in
                            goalTile(name: goal.name, icon: goal.icon)
                        }
                    }
                    .padding(.top, 14)

                    Text("\(selectedGoals.count) selected")
                        .pbMicro()
                        .frame(maxWidth: .infinity)
                        .padding(.top, 18)
                }
                .padding(.horizontal, 20)
                .padding(.top, 28)
                .padding(.bottom, 120)
            }
            .scrollIndicators(.hidden)
            PBOnboardingCTABar(
                primary: "Continue",
                primaryDisabled: selectedGoals.isEmpty,
                onPrimary: onNext
            )
        }
    }

    private func goalTile(name: String, icon: String) -> some View {
        let isOn = selectedGoals.contains(name)
        return Button {
            if isOn { selectedGoals.remove(name) } else { selectedGoals.insert(name) }
        } label: {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .regular))
                    .foregroundColor(isOn ? PB.Accent.a300 : PB.Text.tertiary)
                Text(name)
                    .font(PBType.sans(11.5, weight: .medium))
                    .foregroundColor(isOn ? PB.Text.primary : PB.Text.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
            .padding(10)
            .frame(maxWidth: .infinity)
            .aspectRatio(1, contentMode: .fit)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.md)
                    .fill(isOn ? PB.Accent.bg : PB.Surface.bg3)
                    .overlay(
                        RoundedRectangle(cornerRadius: PB.Radius.md)
                            .stroke(isOn ? PB.Accent.a500.opacity(0.45) : PB.Hairline.regular, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    GoalsSelectionView(selectedGoals: .constant(["Weight Loss", "Recovery"]))
        .background(PB.Surface.bg1)
        .preferredColorScheme(.dark)
}
