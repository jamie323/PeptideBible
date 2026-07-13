import SwiftUI

// MARK: - NewsArticleDetailView (legacy)
// Preserved so article links keep opening the
// existing detail UI while the feed layer is redesigned.

struct NewsArticleDetailView: View {
    let article: Article
    let onUnlock: () -> Void

    private var isPremiumPreview: Bool {
        article.category == .secretLab
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PB.Space.s6) {
                VStack(alignment: .leading, spacing: PB.Space.s4) {
                    Text(article.category.rawValue.uppercased())
                        .font(PBType.micro)
                        .foregroundStyle(isPremiumPreview ? PB.Gold.g500 : PB.Section.electricBlue)

                    Text(article.title)
                        .font(PBType.title1)
                        .foregroundStyle(PB.Text.primary)

                    Text(article.publishedAt.formatted(.dateTime.month(.wide).day().year()))
                        .font(PBType.sans(13, relativeTo: .footnote))
                        .foregroundStyle(PB.Text.tertiary)

                    if article.category == .secretLab {
                        FlowRow(spacing: 6) {
                            if let frontierTier = article.frontierTier {
                                IntelBadge(title: frontierTier.title, color: frontierTierColor(frontierTier))
                            }
                            if let truthSignal = article.truthSignal {
                                IntelBadge(title: truthSignal.title, color: truthSignalColor(truthSignal))
                            }
                        }

                        FrontierScoreLine(
                            credibilityScore: article.credibilityScore,
                            hypeScore: article.hypeScore,
                            hasSourceLink: article.sourceURL != nil
                        )
                    }
                }
                .padding(.top)

                if isPremiumPreview {
                    VStack(alignment: .leading, spacing: PB.Space.s4) {
                        Text(article.body)
                            .font(PBType.bodySmall)
                            .foregroundStyle(PB.Text.secondary)

                        if let disclaimer = article.disclaimer {
                            Text(disclaimer)
                                .font(PBType.sans(13, relativeTo: .footnote))
                                .foregroundStyle(PB.Text.tertiary)
                        }

                        if let sourceURL = article.sourceURL,
                           let url = URL(string: sourceURL) {
                            Link(destination: url) {
                                Label("Open linked source", systemImage: "arrow.up.right.square")
                                    .font(PBType.label)
                                    .foregroundStyle(PB.Section.electricBlue)
                            }
                        } else {
                            Text("No primary source is linked yet, so keep this one in the watchlist lane.")
                                .font(PBType.sans(13, relativeTo: .footnote))
                                .foregroundStyle(PB.Text.tertiary)
                        }

                        Text("Unlock Peptide Pass for the extended context, deeper watch notes, and premium Secret Lab coverage.")
                            .font(PBType.sans(13, relativeTo: .footnote))
                            .foregroundStyle(PB.Text.tertiary)

                        Button(action: onUnlock) {
                            HStack {
                                Image(systemName: "lock.open.fill")
                                Text("Unlock Secret Lab")
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(PBGoldButtonStyle())
                    }
                    .pbCard(isPremium: true)
                } else {
                    VStack(alignment: .leading, spacing: PB.Space.s4) {
                        Text(article.body)
                            .font(PBType.bodySmall)
                            .foregroundStyle(PB.Text.secondary)

                        if let sourceURL = article.sourceURL,
                           let url = URL(string: sourceURL) {
                            Link(destination: url) {
                                Label("Open source", systemImage: "arrow.up.right.square")
                                    .font(PBType.label)
                                    .foregroundStyle(PB.Section.electricBlue)
                            }
                        }
                    }
                    .pbCard(accent: PB.Section.electricBlue)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 120)
        }
        .background(PB.Section.deepSpaceNavy)
        .navigationBarTitleDisplayMode(.inline)
    }
}
