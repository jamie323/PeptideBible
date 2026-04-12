import SwiftUI

struct PeptideCardView: View {
    let peptide: Peptide

    var body: some View {
        VStack(alignment: .leading, spacing: PBSpacing.md) {
            // Top row: name + category
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(peptide.name)
                        .font(PBFont.labelLarge)
                        .foregroundStyle(PBColors.textPrimary)
                    Text(peptide.category.rawValue)
                        .font(PBFont.labelMicro)
                        .foregroundStyle(PBColors.textSecondary)
                }

                Spacer()

                // Trend indicator
                HStack(spacing: 4) {
                    Image(systemName: peptide.trendDirection == .up ? "arrow.up.right" : peptide.trendDirection == .down ? "arrow.down.right" : "arrow.right")
                    Text("#\(peptide.popularityRank)")
                        .font(PBFont.labelSmall)
                }
                .foregroundStyle(peptide.trendDirection == .up ? PBColors.bioGreen : PBColors.textSecondary)
            }

            // Elevator pitch
            Text(peptide.elevatorPitch)
                .font(PBFont.bodySmall)
                .foregroundStyle(PBColors.textSecondary)
                .lineLimit(2)

            // Evidence meter
            EvidenceMeterView(score: peptide.evidenceScore)

            // Tags
            HStack(spacing: PBSpacing.sm) {
                ForEach(peptide.administrationRoutes, id: \.self) { route in
                    Text(route.rawValue)
                        .font(PBFont.labelMicro)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(PBColors.electricBlue.opacity(0.15))
                        .foregroundStyle(PBColors.electricBlue)
                        .clipShape(Capsule())
                }

                if peptide.isFree {
                    Text("FREE")
                        .font(PBFont.labelMicro)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(PBColors.bioGreen.opacity(0.15))
                        .foregroundStyle(PBColors.bioGreen)
                        .clipShape(Capsule())
                }
            }
        }
        .pbCard(isPremium: peptide.isSecret)
    }
}
