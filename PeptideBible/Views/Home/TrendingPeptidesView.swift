import SwiftUI

struct TrendingPeptidesView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: PBSpacing.md) {
            HStack {
                Image(systemName: "flame.fill")
                    .foregroundStyle(.orange)
                Text("Trending Now")
                    .font(PBFont.sectionTitle)
                    .foregroundStyle(PBColors.textPrimary)
                Spacer()
                Text("See All")
                    .font(PBFont.labelSmall)
                    .foregroundStyle(PBColors.electricBlue)
            }
            .padding(.horizontal)

            Text("Most searched peptides this week")
                .font(PBFont.bodySmall)
                .foregroundStyle(PBColors.textSecondary)
                .padding(.horizontal)

            // Placeholder trending items
            VStack(spacing: PBSpacing.sm) {
                TrendingRow(rank: 1, name: "BPC-157", category: "Recovery", trend: .up)
                TrendingRow(rank: 2, name: "Semaglutide", category: "Weight Loss", trend: .up)
                TrendingRow(rank: 3, name: "GHK-Cu", category: "Anti-Aging", trend: .stable)
            }
            .padding(.horizontal)
        }
    }
}

struct TrendingRow: View {
    let rank: Int
    let name: String
    let category: String
    let trend: TrendDirection

    var body: some View {
        HStack(spacing: PBSpacing.md) {
            Text("#\(rank)")
                .font(PBFont.statSmall)
                .foregroundStyle(PBColors.electricBlue)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(PBFont.labelMedium)
                    .foregroundStyle(PBColors.textPrimary)
                Text(category)
                    .font(PBFont.labelMicro)
                    .foregroundStyle(PBColors.textSecondary)
            }

            Spacer()

            Image(systemName: trendIcon)
                .foregroundStyle(trendColor)
                .font(.caption)
        }
        .pbCard()
    }

    private var trendIcon: String {
        switch trend {
        case .up: "arrow.up.right"
        case .down: "arrow.down.right"
        case .stable: "arrow.right"
        }
    }

    private var trendColor: Color {
        switch trend {
        case .up: PBColors.bioGreen
        case .down: PBColors.errorRed
        case .stable: PBColors.textSecondary
        }
    }
}

#Preview {
    TrendingPeptidesView()
        .background(PBColors.deepSpaceNavy)
        .preferredColorScheme(.dark)
}
