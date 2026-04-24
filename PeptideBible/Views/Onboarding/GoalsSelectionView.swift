import SwiftUI

struct GoalsSelectionView: View {
    @Binding var selectedGoals: Set<String>

    var body: some View {
        VStack(spacing: PBSpacing.xl) {
            Spacer()

            VStack(spacing: PBSpacing.sm) {
                Text("What do you want most?")
                    .font(PBFont.screenTitle)
                    .foregroundStyle(PBColors.textPrimary)
                    .multilineTextAlignment(.center)

                Text("Pick a few priorities.")
                    .font(PBFont.bodySmall)
                    .foregroundStyle(PBColors.textSecondary)
            }

            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: PBSpacing.md) {
                    ForEach(OnboardingGoalCatalog.options, id: \.name) { goal in
                        Button {
                            if selectedGoals.contains(goal.name) {
                                selectedGoals.remove(goal.name)
                            } else {
                                selectedGoals.insert(goal.name)
                            }
                        } label: {
                            VStack(spacing: PBSpacing.sm) {
                                Image(systemName: goal.icon)
                                    .font(.system(size: 24, weight: .bold))
                                Text(goal.name)
                                    .font(PBFont.labelSmall)
                                    .multilineTextAlignment(.center)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .foregroundStyle(selectedGoals.contains(goal.name) ? PBColors.textPrimary : PBColors.textSecondary)
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: 116)
                            .padding(.vertical, PBSpacing.md)
                            .background(selectedGoals.contains(goal.name) ? PBColors.cardDarkElevated : PBColors.cardDark)
                            .clipShape(RoundedRectangle(cornerRadius: PBRadius.lg))
                            .overlay(
                                RoundedRectangle(cornerRadius: PBRadius.lg)
                                    .stroke(selectedGoals.contains(goal.name) ? PBColors.neonCyan : Color.white.opacity(0.08), lineWidth: 1.5)
                            )
                        }
                    }
                }
                .padding(.horizontal)
            }

            Spacer()
        }
    }
}
