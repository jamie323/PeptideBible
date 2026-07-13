import SwiftUI

struct PeptideCardView: View {
    let peptide: Peptide

    var body: some View {
        VStack(alignment: .leading, spacing: PB.Space.s4) {
            // Top row: name + category
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(peptide.name)
                        .font(PBType.sans(17, weight: .semibold, relativeTo: .body))
                        .foregroundStyle(PB.Text.primary)
                    Text(peptide.category.rawValue)
                        .font(PBType.micro)
                        .foregroundStyle(PB.Text.secondary)
                }

                Spacer()

                // Trend indicator
                HStack(spacing: 4) {
                    Image(systemName: peptide.trendDirection == .up ? "arrow.up.right" : peptide.trendDirection == .down ? "arrow.down.right" : "arrow.right")
                    Text("#\(peptide.popularityRank)")
                        .font(PBType.sans(13, weight: .semibold, relativeTo: .footnote))
                }
                .foregroundStyle(peptide.trendDirection == .up ? PB.Semantic.ok : PB.Text.secondary)
            }

            // Elevator pitch
            Text(peptide.elevatorPitch)
                .font(PBType.sans(13, relativeTo: .footnote))
                .foregroundStyle(PB.Text.secondary)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)

            // Evidence meter
            EvidenceMeterView(score: peptide.evidenceScore)

            // Tags
            HStack(spacing: PB.Space.s2) {
                ForEach(peptide.administrationRoutes, id: \.self) { route in
                    Text(route.displayName)
                        .font(PBType.micro)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(PB.Section.electricBlue.opacity(0.15))
                        .foregroundStyle(PB.Section.electricBlue)
                        .clipShape(Capsule())
                }

                if peptide.isFree {
                    Text("FREE")
                        .font(PBType.micro)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(PB.Semantic.ok.opacity(0.15))
                        .foregroundStyle(PB.Semantic.ok)
                        .clipShape(Capsule())
                }
            }
        }
        .pbCard(isPremium: peptide.isSecret)
    }
}
