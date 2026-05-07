import SwiftUI

// MARK: - GoalsSelectionView (redesign v1, step 03)
// Implements `S03Goals` from Onboarding.jsx — high-signal outcome tiles.

struct GoalsSelectionView: View {
    @Binding var selectedGoals: Set<String>
    var onNext: () -> Void = {}
    var onBack: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            OnboardingStep(
                step: 3,
                label: "Goals",
                title: "Pick your quest.",
                subtitle: "Choose one or more.",
                onBack: onBack,
                onSkip: onNext
            ) {
                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: PB.Space.s3), count: 2),
                    spacing: PB.Space.s3
                ) {
                    ForEach(OnboardingGoalCatalog.options, id: \.name) { goal in
                        goalTile(name: goal.name, icon: goal.icon)
                    }
                }

                Text(selectedGoals.isEmpty ? "Select at least one" : "\(selectedGoals.count) selected")
                    .font(PBType.label)
                    .foregroundColor(selectedGoals.isEmpty ? PB.Semantic.warn : PB.Semantic.ok)
                    .frame(maxWidth: .infinity)
                }
            PBOnboardingCTABar(
                primary: "Continue",
                primaryDisabled: selectedGoals.isEmpty,
                onPrimary: onNext
            )
        }
    }

    private func goalTile(name: String, icon: String) -> some View {
        let isOn = selectedGoals.contains(name)
        return SelectableCard(
            title: name,
            subtitle: subtitle(for: name),
            icon: icon,
            isSelected: isOn,
            accent: accent(for: name),
            minHeight: 118
        ) {
            if isOn { selectedGoals.remove(name) } else { selectedGoals.insert(name) }
        }
    }

    private func subtitle(for name: String) -> String {
        switch name {
        case "Anti-Aging": "Skin + vitality"
        case "Weight Loss": "Metabolic"
        case "Muscle Growth": "Performance"
        case "Cognitive": "Focus"
        case "Recovery": "Repair"
        case "Sleep": "Rest"
        case "Skin & Hair": "Aesthetic"
        case "Longevity": "Aging"
        case "Mood": "Calm"
        case "Sexual Health": "Vitality"
        default: "Peptide matches"
        }
    }

    private func accent(for name: String) -> Color {
        switch name {
        case "Anti-Aging", "Longevity": PB.Semantic.warn
        case "Weight Loss", "Mood": PB.Gold.g500
        case "Muscle Growth", "Recovery": PB.Semantic.ok
        case "Cognitive", "Sleep": PB.Accent.a300
        case "Skin & Hair", "Sexual Health": PB.Accent.a500
        default: PB.Accent.a300
        }
    }
}

#Preview {
    GoalsSelectionView(selectedGoals: .constant(["Weight Loss", "Recovery"]))
        .background(PB.Surface.bg1)
        .preferredColorScheme(.dark)
}
