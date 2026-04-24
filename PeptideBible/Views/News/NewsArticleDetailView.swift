import SwiftUI

// MARK: - NewsArticleDetailView (legacy)
// Preserved from NewsFeedView.swift.bak so article links keep opening the
// existing detail UI while the feed layer is redesigned.

struct NewsArticleDetailView: View {
    let article: Article
    let onUnlock: () -> Void

    private var isPremiumPreview: Bool {
        article.category == .secretLab
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PBSpacing.lg) {
                VStack(alignment: .leading, spacing: PBSpacing.md) {
                    Text(article.category.rawValue.uppercased())
                        .font(PBFont.labelMicro)
                        .foregroundStyle(isPremiumPreview ? PBColors.moltenGold : PBColors.electricBlue)

                    Text(article.title)
                        .font(PBFont.screenTitle)
                        .foregroundStyle(PBColors.textPrimary)

                    Text(article.publishedAt.formatted(.dateTime.month(.wide).day().year()))
                        .font(PBFont.bodySmall)
                        .foregroundStyle(PBColors.textMuted)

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
                    VStack(alignment: .leading, spacing: PBSpacing.md) {
                        Text(article.body)
                            .font(PBFont.bodyMedium)
                            .foregroundStyle(PBColors.textSecondary)

                        if let disclaimer = article.disclaimer {
                            Text(disclaimer)
                                .font(PBFont.bodySmall)
                                .foregroundStyle(PBColors.textMuted)
                        }

                        if let sourceURL = article.sourceURL,
                           let url = URL(string: sourceURL) {
                            Link(destination: url) {
                                Label("Open linked source", systemImage: "arrow.up.right.square")
                                    .font(PBFont.labelMedium)
                                    .foregroundStyle(PBColors.electricBlue)
                            }
                        } else {
                            Text("No primary source packet is linked yet, so keep this one in the rumor lane.")
                                .font(PBFont.bodySmall)
                                .foregroundStyle(PBColors.textMuted)
                        }

                        Text("Unlock Bible Pass for the extended context, deeper watch notes, and premium Secret Lab coverage.")
                            .font(PBFont.bodySmall)
                            .foregroundStyle(PBColors.textMuted)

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
                    VStack(alignment: .leading, spacing: PBSpacing.md) {
                        Text(article.body)
                            .font(PBFont.bodyMedium)
                            .foregroundStyle(PBColors.textSecondary)

                        if let sourceURL = article.sourceURL,
                           let url = URL(string: sourceURL) {
                            Link(destination: url) {
                                Label("Open source", systemImage: "arrow.up.right.square")
                                    .font(PBFont.labelMedium)
                                    .foregroundStyle(PBColors.electricBlue)
                            }
                        }
                    }
                    .pbCard(accent: PBColors.electricBlue)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 120)
        }
        .background(PBColors.deepSpaceNavy)
        .navigationBarTitleDisplayMode(.inline)
    }
}
