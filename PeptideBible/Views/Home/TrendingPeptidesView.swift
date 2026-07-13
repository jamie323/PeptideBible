import SwiftUI

struct TrendingPeptidesView: View {
    private let peptides = PeptideCatalog.build()
        .sorted { $0.popularityRank < $1.popularityRank }
        .prefix(3)

    var body: some View {
        VStack(alignment: .leading, spacing: PB.Space.s4) {
            HStack {
                Image(systemName: "flame.fill")
                    .foregroundStyle(.orange)
                Text("Trending Now")
                    .font(PBType.title2)
                    .foregroundStyle(PB.Text.primary)
                Spacer()
                Text("See All")
                    .font(PBType.sans(13, weight: .semibold, relativeTo: .footnote))
                    .foregroundStyle(PB.Section.electricBlue)
            }
            .padding(.horizontal)

            Text("Editorial watchlist based on current research attention")
                .font(PBType.sans(13, relativeTo: .footnote))
                .foregroundStyle(PB.Text.secondary)
                .padding(.horizontal)

            VStack(spacing: PB.Space.s2) {
                ForEach(Array(peptides.enumerated()), id: \.element.id) { index, peptide in
                    TrendingRow(
                        rank: index + 1,
                        name: peptide.name,
                        category: peptide.category.rawValue,
                        trend: peptide.trendDirection
                    )
                }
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
        HStack(spacing: PB.Space.s4) {
            Text("#\(rank)")
                .font(PBType.sans(24, weight: .heavy))
                .foregroundStyle(PB.Section.homeAzure)
                .frame(width: 48)

            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(PBType.sans(17, weight: .semibold, relativeTo: .body))
                    .foregroundStyle(PB.Text.primary)
                Text(category)
                    .font(PBType.sans(13, weight: .semibold, relativeTo: .footnote))
                    .foregroundStyle(PB.Text.secondary)
            }

            Spacer()

            Image(systemName: trendIcon)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(trendColor)
        }
        .pbCard(accent: PB.Section.homeAzure)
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
        case .up: PB.Semantic.ok
        case .down: PB.Semantic.err
        case .stable: PB.Text.secondary
        }
    }
}

#Preview {
    TrendingPeptidesView()
        .background(PB.Section.deepSpaceNavy)
        .preferredColorScheme(.dark)
}
