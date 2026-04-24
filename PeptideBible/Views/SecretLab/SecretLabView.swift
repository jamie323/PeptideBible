import SwiftUI

// MARK: - SecretLabView (redesign v1)
// Implements `design-handoff/.../Phase 2 - Secret Lab.html` / `SecretLab.jsx`
// adapted to real data. The mockup splits the screen into Stacks / Builder /
// Trending; the app currently carries curated articles under the Secret Lab
// category, so the v2 layout is preserved (eyebrow · title · research
// warning pill · segmented tabs) and real articles fill the "Insights" tab.
//
// Stack-building / trending-pairs features need a data model that doesn't
// exist yet, so they're stubbed as "coming soon" states with TODOs.
//
// Pre-redesign layout preserved in `SecretLabView.swift.bak`.

struct SecretLabView: View {
    @State private var tab: LabTab = .insights
    @State private var showPaywall = false

    private let articles = ArticleCatalog.build()
        .filter { $0.category == .secretLab }
        .sorted { $0.publishedAt > $1.publishedAt }

    enum LabTab: String, CaseIterable {
        case insights, builder, trending

        var label: String {
            switch self {
            case .insights: "Insights"
            case .builder:  "Builder"
            case .trending: "Trending"
            }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                PB.Surface.bg1.ignoresSafeArea()
                scrollContent
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }

    private var scrollContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                segmentedTabs
                Group {
                    switch tab {
                    case .insights: insightsList
                    case .builder:  builderStub
                    case .trending: trendingStub
                    }
                }
                .padding(.top, 14)
                Color.clear.frame(height: 100)
            }
            .padding(.horizontal, PB.Space.s4)
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("— SECRET LAB").pbMicro()
                    Text("Stacks & frontier intel")
                        .font(PBType.sans(22, weight: .semibold))
                        .tracking(-0.5)
                        .foregroundColor(PB.Text.primary)
                }
                Spacer()
                researchPill
            }
            Text("Community-reported synergies and frontier signals with mechanism-based scoring. Not medical advice. Most combinations lack Phase 3 data.")
                .font(PBType.sans(12.5))
                .foregroundColor(PB.Text.secondary)
                .lineSpacing(2)
        }
        .padding(.top, 14)
    }

    private var researchPill: some View {
        HStack(spacing: 5) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 10, weight: .semibold))
            Text("RESEARCH")
                .font(PBType.mono(9, weight: .semibold))
                .tracking(1.2)
        }
        .foregroundColor(PB.Semantic.warn)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.sm)
                .fill(PB.Semantic.warnBg)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.sm).stroke(PB.Semantic.warn.opacity(0.30), lineWidth: 1))
        )
    }

    // MARK: - Segmented tabs

    private var segmentedTabs: some View {
        HStack(spacing: 2) {
            ForEach(LabTab.allCases, id: \.self) { t in
                Button { tab = t } label: {
                    Text(t.label.uppercased())
                        .font(PBType.mono(11, weight: .semibold))
                        .tracking(0.8)
                        .foregroundColor(tab == t ? PB.Text.primary : PB.Text.tertiary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                        .background(
                            RoundedRectangle(cornerRadius: PB.Radius.sm)
                                .fill(tab == t ? PB.Surface.bg4 : Color.clear)
                                .overlay(
                                    RoundedRectangle(cornerRadius: PB.Radius.sm)
                                        .stroke(tab == t ? PB.Hairline.stronger : Color.clear, lineWidth: 1)
                                )
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(2)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
        )
        .padding(.top, 16)
    }

    // MARK: - Insights (real articles)

    @ViewBuilder
    private var insightsList: some View {
        if articles.isEmpty {
            emptyInsights
        } else {
            VStack(spacing: 8) {
                ForEach(articles) { article in
                    insightCard(article: article)
                }
            }
        }
    }

    private func insightCard(article: Article) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(article.frontierTier?.label.uppercased() ?? "INSIGHT")
                    .font(PBType.mono(9, weight: .semibold))
                    .tracking(1.0)
                    .foregroundColor(tierColor(article.frontierTier))
                    .padding(.horizontal, 5).padding(.vertical, 2)
                    .background(
                        RoundedRectangle(cornerRadius: PB.Radius.xs)
                            .fill(tierColor(article.frontierTier).opacity(0.14))
                            .overlay(
                                RoundedRectangle(cornerRadius: PB.Radius.xs)
                                    .stroke(tierColor(article.frontierTier).opacity(0.35), lineWidth: 1)
                            )
                    )
                Spacer()
                Text(article.publishedAt.formatted(.dateTime.month(.abbreviated).day())).pbMicro()
            }

            Text(article.title)
                .font(PBType.sans(15, weight: .semibold))
                .tracking(-0.2)
                .foregroundColor(PB.Text.primary)
                .lineSpacing(2)

            Text(article.body)
                .font(PBType.bodySmall)
                .foregroundColor(PB.Text.secondary)
                .lineLimit(3)
                .lineSpacing(2)

            HStack(spacing: 10) {
                if let score = article.credibilityScore {
                    Label("\(score) cred", systemImage: "shield")
                        .font(PBType.mono(10))
                        .foregroundColor(PB.Semantic.ok)
                        .labelStyle(.titleOnly)
                    Text("CRED \(score)").pbMicro(color: PB.Semantic.ok).tracking(1.0)
                }
                if let hype = article.hypeScore {
                    Text("HYPE \(hype)").pbMicro(color: PB.Semantic.warn).tracking(1.0)
                }
                Spacer()
                if let source = article.sourceURL, let url = URL(string: source) {
                    Link(destination: url) {
                        Text("READ →").pbMicro(color: PB.Accent.a300).tracking(1.0)
                    }
                }
            }
        }
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }

    private func tierColor(_ tier: FrontierTier?) -> Color {
        switch tier {
        case .verifiedFrontier: return PB.Semantic.ok
        case .speculativeFrontier: return PB.Accent.a300
        case .mythical: return PB.Semantic.warn
        case nil: return PB.Text.tertiary
        }
    }

    private var emptyInsights: some View {
        VStack(spacing: 8) {
            Image(systemName: "flask")
                .font(.system(size: 22))
                .foregroundColor(PB.Text.tertiary)
            Text("No insights yet")
                .font(PBType.sans(13, weight: .semibold))
                .foregroundColor(PB.Text.primary)
            Text("Fresh frontier signals arrive weekly.")
                .font(PBType.bodySmall)
                .foregroundColor(PB.Text.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }

    // MARK: - Builder / Trending stubs (features TBD)

    private var builderStub: some View {
        VStack(spacing: 10) {
            stubCard(
                icon: "hammer",
                title: "Stack Builder",
                body: "Combine peptides, see synergy / interaction scoring, and save custom stacks. Shipping after Phase 2 data model extension."
            )
        }
    }

    private var trendingStub: some View {
        VStack(spacing: 10) {
            stubCard(
                icon: "chart.line.uptrend.xyaxis",
                title: "Trending pairs",
                body: "Most-built community stacks of the last 30 days. Shipping after stack-builder data ships."
            )
        }
    }

    private func stubCard(icon: String, title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(PB.Accent.a300)
                Text(title)
                    .font(PBType.sans(14, weight: .semibold))
                    .foregroundColor(PB.Text.primary)
                Spacer()
                Text("SOON").pbMicro(color: PB.Accent.a300).tracking(1.2)
            }
            Text(body)
                .font(PBType.bodySmall)
                .foregroundColor(PB.Text.secondary)
                .lineSpacing(2)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Surface.bg3)
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.md)
                        .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                        .foregroundColor(PB.Hairline.stronger)
                )
        )
    }
}

// MARK: - FrontierTier display helper

private extension FrontierTier {
    var label: String {
        switch self {
        case .verifiedFrontier:    "Verified"
        case .speculativeFrontier: "Speculative"
        case .mythical:            "Mythical"
        }
    }
}
