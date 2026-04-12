import SwiftUI

struct GoalResultsView: View {
    let selectedGoals: [String]

    var body: some View {
        ScrollView {
            VStack(spacing: PBSpacing.lg) {
                // Results header
                VStack(spacing: PBSpacing.sm) {
                    Text("Your Matches")
                        .font(PBFont.screenTitle)
                        .foregroundStyle(PBColors.textPrimary)

                    Text("Peptides ranked by how well they match your goals")
                        .font(PBFont.bodySmall)
                        .foregroundStyle(PBColors.textSecondary)
                }
                .padding(.top)

                // Placeholder results
                VStack(spacing: PBSpacing.md) {
                    GoalResultRow(name: "BPC-157", matchScore: 95, matchedGoals: ["Recovery", "Anti-Aging"])
                    GoalResultRow(name: "GHK-Cu", matchScore: 88, matchedGoals: ["Anti-Aging", "Skin & Hair"])
                    GoalResultRow(name: "TB-500", matchScore: 82, matchedGoals: ["Recovery", "Muscle Growth"])
                }
                .padding(.horizontal)
            }
        }
        .background(PBColors.deepSpaceNavy)
        .navigationTitle("Results")
    }
}

struct GoalResultRow: View {
    let name: String
    let matchScore: Int
    let matchedGoals: [String]

    var body: some View {
        HStack(spacing: PBSpacing.md) {
            // Match score circle
            ZStack {
                Circle()
                    .stroke(PBColors.electricBlue.opacity(0.3), lineWidth: 3)
                    .frame(width: 50, height: 50)
                Circle()
                    .trim(from: 0, to: CGFloat(matchScore) / 100)
                    .stroke(PBColors.bioGreen, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .frame(width: 50, height: 50)
                    .rotationEffect(.degrees(-90))
                Text("\(matchScore)%")
                    .font(PBFont.labelMicro)
                    .foregroundStyle(PBColors.textPrimary)
            }

            VStack(alignment: .leading, spacing: PBSpacing.xs) {
                Text(name)
                    .font(PBFont.labelMedium)
                    .foregroundStyle(PBColors.textPrimary)

                HStack(spacing: PBSpacing.xs) {
                    ForEach(matchedGoals, id: \.self) { goal in
                        Text(goal)
                            .font(PBFont.labelMicro)
                            .foregroundStyle(PBColors.electricBlue)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(PBColors.electricBlue.opacity(0.15))
                            .clipShape(Capsule())
                    }
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundStyle(PBColors.textMuted)
        }
        .pbCard()
    }
}
