import SwiftUI

struct NewsFeedView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: PBSpacing.md) {
                ForEach(0..<5) { index in
                    NewsCard(
                        category: ["Research", "Ranking Change", "News", "Regulation", "Secret Lab"][index],
                        title: [
                            "New BPC-157 Study Shows Enhanced Gut Healing",
                            "Semaglutide Overtakes GHK-Cu in Popularity",
                            "FDA Updates Guidance on Peptide Compounding",
                            "Tirzepatide Phase 4 Results Released",
                            "Exclusive: Next-Gen Cognitive Peptide Breakthrough"
                        ][index],
                        date: "Apr \(12 - index), 2026",
                        isSecret: index == 4
                    )
                }
            }
            .padding(.horizontal)
            .padding(.top)
        }
        .background(PBColors.deepSpaceNavy)
        .navigationTitle("News")
    }
}

struct NewsCard: View {
    let category: String
    let title: String
    let date: String
    let isSecret: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: PBSpacing.md) {
            HStack {
                Text(category)
                    .font(PBFont.labelMicro)
                    .foregroundStyle(isSecret ? PBColors.moltenGold : PBColors.electricBlue)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background((isSecret ? PBColors.moltenGold : PBColors.electricBlue).opacity(0.15))
                    .clipShape(Capsule())
                Spacer()
                Text(date)
                    .font(PBFont.labelMicro)
                    .foregroundStyle(PBColors.textMuted)
            }

            Text(title)
                .font(PBFont.labelMedium)
                .foregroundStyle(PBColors.textPrimary)

            HStack {
                Button { } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "square.and.arrow.up")
                        Text("Share")
                    }
                    .font(PBFont.labelMicro)
                    .foregroundStyle(PBColors.textMuted)
                }
                Spacer()
                Text("Read more")
                    .font(PBFont.labelSmall)
                    .foregroundStyle(PBColors.electricBlue)
            }
        }
        .pbCard(isPremium: isSecret)
    }
}
