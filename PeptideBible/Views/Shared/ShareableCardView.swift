import SwiftUI

struct ShareableCardView: View {
    let peptideName: String
    let category: String
    let evidenceScore: Int
    let elevatorPitch: String

    var body: some View {
        VStack(spacing: PBSpacing.md) {
            // Header
            HStack {
                VStack(alignment: .leading) {
                    Text(peptideName)
                        .font(PBFont.screenTitle)
                        .foregroundStyle(PBColors.textPrimary)
                    Text(category)
                        .font(PBFont.labelSmall)
                        .foregroundStyle(PBColors.electricBlue)
                }
                Spacer()
                ZStack {
                    Circle()
                        .stroke(PBColors.electricBlue, lineWidth: 3)
                        .frame(width: 50, height: 50)
                    Text("\(evidenceScore)")
                        .font(PBFont.labelLarge)
                        .foregroundStyle(PBColors.electricBlue)
                }
            }

            Text(elevatorPitch)
                .font(PBFont.bodyMedium)
                .foregroundStyle(PBColors.textSecondary)

            Divider()
                .background(PBColors.cardDarkElevated)

            HStack {
                Image(systemName: "book.fill")
                    .foregroundStyle(PBColors.electricBlue)
                Text("The Peptide Bible")
                    .font(PBFont.labelSmall)
                    .foregroundStyle(PBColors.textMuted)
            }
        }
        .padding(PBSpacing.lg)
        .background(PBColors.deepSpaceNavy)
        .clipShape(RoundedRectangle(cornerRadius: PBRadius.xl))
        .overlay(
            RoundedRectangle(cornerRadius: PBRadius.xl)
                .stroke(PBColors.electricBlue.opacity(0.3), lineWidth: 1)
        )
    }
}
