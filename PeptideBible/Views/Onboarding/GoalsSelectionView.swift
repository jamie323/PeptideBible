import SwiftUI

struct GoalsSelectionView: View {
    @Binding var selectedGoals: Set<String>

    private let goals: [(name: String, icon: String)] = [
        ("Anti-Aging", "sparkles"),
        ("Weight Loss", "flame.fill"),
        ("Muscle Growth", "figure.strengthtraining.traditional"),
        ("Cognitive Enhancement", "brain.head.profile.fill"),
        ("Recovery & Healing", "bandage.fill"),
        ("Better Sleep", "moon.fill"),
        ("Skin & Hair", "face.smiling.fill"),
        ("Longevity", "hourglass"),
        ("Mood & Anxiety", "sun.max.fill"),
        ("Sexual Health", "heart.fill"),
        ("Immune Support", "shield.fill"),
        ("General Wellness", "leaf.fill"),
    ]

    var body: some View {
        VStack(spacing: PBSpacing.xl) {
            Spacer()

            VStack(spacing: PBSpacing.sm) {
                Text("What do you want\nto achieve?")
                    .font(PBFont.screenTitle)
                    .foregroundStyle(PBColors.textPrimary)
                    .multilineTextAlignment(.center)

                Text("Select all that interest you")
                    .font(PBFont.bodyMedium)
                    .foregroundStyle(PBColors.textSecondary)
            }

            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: PBSpacing.md) {
                    ForEach(goals, id: \.name) { goal in
                        Button {
                            if selectedGoals.contains(goal.name) {
                                selectedGoals.remove(goal.name)
                            } else {
                                selectedGoals.insert(goal.name)
                            }
                        } label: {
                            VStack(spacing: PBSpacing.sm) {
                                Image(systemName: goal.icon)
                                    .font(.title2)
                                Text(goal.name)
                                    .font(PBFont.labelMicro)
                                    .multilineTextAlignment(.center)
                            }
                            .foregroundStyle(selectedGoals.contains(goal.name) ? .white : PBColors.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, PBSpacing.md)
                            .background(selectedGoals.contains(goal.name) ? PBColors.electricBlue : PBColors.cardDark)
                            .clipShape(RoundedRectangle(cornerRadius: PBRadius.md))
                        }
                    }
                }
                .padding(.horizontal)
            }

            Spacer()
        }
    }
}
