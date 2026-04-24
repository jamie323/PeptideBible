import SwiftUI

struct NewsFeedView: View {
    @State private var vm = NewsFeedViewModel()
    @State private var showPaywall = false

    var body: some View {
        ScrollView {
            VStack(spacing: PBSpacing.md) {
                ForEach(vm.articles) { article in
                    NavigationLink {
                        NewsArticleDetailView(article: article) {
                            showPaywall = true
                        }
                    } label: {
                        NewsCard(
                            article: article,
                            summary: vm.teaser(for: article),
                            shareText: vm.shareText(for: article),
                            isPremiumPreview: vm.isPremiumPreview(article)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
            .padding(.top)
            .padding(.bottom, 120)
        }
        .background(PBColors.deepSpaceNavy)
        .navigationTitle("News")
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }
}

struct NewsCard: View {
    let article: Article
    let summary: String
    let shareText: String
    let isPremiumPreview: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: PBSpacing.md) {
            HStack {
                Text(article.category.rawValue)
                    .font(PBFont.labelMicro)
                    .foregroundStyle(isPremiumPreview ? PBColors.moltenGold : PBColors.electricBlue)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background((isPremiumPreview ? PBColors.moltenGold : PBColors.electricBlue).opacity(0.15))
                    .clipShape(Capsule())
                Spacer()
                Text(article.publishedAt.formatted(.dateTime.month(.abbreviated).day().year()))
                    .font(PBFont.labelMicro)
                    .foregroundStyle(PBColors.textMuted)
            }

            Text(article.title)
                .font(PBFont.labelMedium)
                .foregroundStyle(PBColors.textPrimary)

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

            Text(summary)
                .font(PBFont.bodySmall)
                .foregroundStyle(PBColors.textSecondary)
                .lineLimit(3)

            HStack {
                ShareLink(item: shareText) {
                    Label("Share", systemImage: "square.and.arrow.up")
                        .font(PBFont.labelMicro)
                        .foregroundStyle(PBColors.textMuted)
                }
                Spacer()
                HStack(spacing: 4) {
                    Text(isPremiumPreview ? "Preview" : "Read more")
                        .font(PBFont.labelSmall)
                        .foregroundStyle(isPremiumPreview ? PBColors.moltenGold : PBColors.electricBlue)
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(isPremiumPreview ? PBColors.moltenGold : PBColors.electricBlue)
                }
            }
        }
        .pbCard(isPremium: isPremiumPreview)
    }
}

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
