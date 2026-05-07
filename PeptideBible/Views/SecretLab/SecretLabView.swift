import SwiftUI

struct SecretLabView: View {
    @State private var showPaywall = false
    @State private var path: [LabRoute] = []
    @State private var filter: LabFilter = .mostDiscussed

    private let articles = ArticleCatalog.build()
        .filter { $0.category == .secretLab }
        .sorted { $0.publishedAt > $1.publishedAt }

    private let watchlist = PeptideCatalog.build()
        .filter { $0.isSecret || $0.verificationStatus == .draft || $0.developmentStage == .phase3 || $0.category == .experimental }

    private var trendingNow: [Peptide] {
        watchlist.sorted { $0.popularityRank < $1.popularityRank }
    }

    private var highestEvidence: [Peptide] {
        watchlist.sorted { $0.evidenceScore > $1.evidenceScore }
    }

    private var newestEmerging: [Article] {
        articles.sorted { $0.publishedAt > $1.publishedAt }
    }

    private var filteredPeptides: [Peptide] {
        switch filter {
        case .mostDiscussed:
            trendingNow
        case .highestEvidence:
            highestEvidence
        case .newest:
            newestEmerging.compactMap { article in
                watchlist.first { article.title.localizedCaseInsensitiveContains($0.name) }
            } + trendingNow
        case .category:
            watchlist.sorted { $0.category.rawValue < $1.category.rawValue }
        }
    }

    private var secondaryRadarTitle: String {
        filter == .highestEvidence ? "Most Discussed" : "Highest Evidence"
    }

    private var secondaryRadarPeptides: [Peptide] {
        filter == .highestEvidence ? trendingNow : highestEvidence
    }

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                PB.Surface.bg1.ignoresSafeArea()
                LinearGradient(
                    colors: [PB.Gold.g500.opacity(0.16), PB.Accent.a700.opacity(0.14), .clear],
                    startPoint: .topLeading,
                    endPoint: .center
                )
                .ignoresSafeArea()
                .allowsHitTesting(false)

                ScrollView {
                    VStack(alignment: .leading, spacing: PB.Space.s5) {
                        header
                        filterRow
                        radarGrid(title: filter.title, peptides: Array(filteredPeptides.prefix(4)), accent: PB.Gold.g500)
                        radarGrid(title: secondaryRadarTitle, peptides: Array(secondaryRadarPeptides.prefix(4)), accent: PB.Semantic.ok)
                        emergingBriefs
                        premiumCTA
                        Color.clear.frame(height: 150)
                    }
                    .padding(.horizontal, PB.Space.s4)
                    .safeAreaPadding(.top, PB.Space.s2)
                    .padding(.top, PB.Space.s4)
                }
                .scrollIndicators(.hidden)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: LabRoute.self) { route in
                switch route {
                case .peptide(let peptide):
                    PeptideDetailView(peptide: peptide)
                }
            }
        }
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: PB.Space.s4) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("— SECRET LAB").pbMicro(color: PB.Gold.g500)
                    Text("Rare Card Radar")
                        .font(PBType.display)
                        .tracking(-1.0)
                        .foregroundColor(PB.Text.primary)
                    Text("Before it goes mainstream.")
                        .font(PBType.body)
                        .foregroundColor(PB.Text.secondary)
                }
                Spacer()
                RadarSweepView(accent: PB.Gold.g500)
                    .frame(width: 108, height: 108)
            }

            HStack(spacing: PB.Space.s2) {
                metricPill("Trending", value: "\(trendingNow.count)", color: PB.Gold.g500)
                metricPill("Evidence", value: "\(highestEvidence.first?.evidenceScore ?? 0)", color: PB.Semantic.ok)
                metricPill("New", value: "\(newestEmerging.count)", color: PB.Accent.a300)
            }
        }
        .padding(PB.Space.s5)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.xl)
                .fill(
                    LinearGradient(
                        colors: [PB.Gold.g500.opacity(0.14), PB.Surface.bg3],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.xl).stroke(PB.Gold.g500.opacity(0.30), lineWidth: 1))
        )
    }

    private var filterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: PB.Space.s2) {
                ForEach(LabFilter.allCases, id: \.self) { item in
                    Button { filter = item } label: {
                        Text(item.title)
                            .font(PBType.label)
                            .foregroundColor(filter == item ? PB.Surface.bg0 : PB.Text.secondary)
                            .padding(.horizontal, 14)
                            .frame(height: 38)
                            .background(
                                Capsule()
                                    .fill(filter == item ? PB.Gold.g500 : PB.Surface.bg3)
                                    .overlay(Capsule().stroke(filter == item ? Color.clear : PB.Hairline.regular, lineWidth: 1))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func radarGrid(title: String, peptides: [Peptide], accent: Color) -> some View {
        VStack(alignment: .leading, spacing: PB.Space.s3) {
            SectionHeader(title: title)
            LazyVGrid(columns: [.init(.flexible()), .init(.flexible())], spacing: PB.Space.s3) {
                ForEach(peptides) { peptide in
                    PeptideSignalCard(peptide: peptide) {
                        path.append(.peptide(peptide))
                    }
                }
            }
        }
    }

    private var emergingBriefs: some View {
        VStack(alignment: .leading, spacing: PB.Space.s3) {
            SectionHeader(title: "New / Emerging")
            VStack(spacing: PB.Space.s2) {
                ForEach(newestEmerging.prefix(4)) { article in
                    articleSignal(article)
                }
            }
        }
    }

    private func articleSignal(_ article: Article) -> some View {
        VStack(alignment: .leading, spacing: PB.Space.s2) {
            HStack {
                PBBadge(text: article.frontierTier?.label ?? "Radar", style: article.frontierTier == .mythical ? .warn : .blue)
                Spacer()
                if let score = article.credibilityScore {
                    Text("Cred \(score)").pbMicro(color: PB.Semantic.ok)
                }
            }
            Text(article.title)
                .font(PBType.title3)
                .foregroundColor(PB.Text.primary)
                .lineLimit(2)
            HStack {
                if let hype = article.hypeScore {
                    Text("Attention \(hype)").pbMicro(color: PB.Gold.g500)
                }
                Spacer()
                if let source = article.sourceURL, let url = URL(string: source) {
                    Link("Source", destination: url)
                        .font(PBType.label)
                        .foregroundColor(PB.Accent.a300)
                }
            }
        }
        .padding(PB.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.lg)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }

    private var premiumCTA: some View {
        Button { showPaywall = true } label: {
            HStack(spacing: PB.Space.s3) {
                Image(systemName: "lock.open.fill")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(PB.Gold.g500)
                    .frame(width: 46, height: 46)
                    .background(Circle().fill(PB.Gold.bg))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Unlock full radar")
                        .font(PBType.title3)
                        .foregroundColor(PB.Text.primary)
                    Text("Sources, rankings, weekly briefs.")
                        .font(PBType.bodySmall)
                        .foregroundColor(PB.Text.secondary)
                        .lineLimit(1)
                }
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(PB.Gold.g500)
            }
            .padding(PB.Space.s4)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.xl)
                    .fill(PB.Gold.g500.opacity(0.10))
                    .overlay(RoundedRectangle(cornerRadius: PB.Radius.xl).stroke(PB.Gold.g500.opacity(0.30), lineWidth: 1))
            )
        }
        .buttonStyle(.plain)
    }

    private func metricPill(_ title: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(PBType.mono(18, weight: .semibold))
                .foregroundColor(color)
            Text(title).pbMicro(color: PB.Text.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(color.opacity(0.10))
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(color.opacity(0.24), lineWidth: 1))
        )
    }

    private func signalText(_ peptide: Peptide) -> String {
        if peptide.verificationStatus == .draft { return "Watch" }
        if peptide.evidenceScore >= 75 { return "Ev \(peptide.evidenceScore)" }
        return "#\(peptide.popularityRank)"
    }
}

private enum LabFilter: CaseIterable {
    case mostDiscussed
    case highestEvidence
    case newest
    case category

    var title: String {
        switch self {
        case .mostDiscussed: "Most discussed"
        case .highestEvidence: "Highest evidence"
        case .newest: "Newest"
        case .category: "Category"
        }
    }
}

private enum LabRoute: Hashable {
    case peptide(Peptide)
}

private extension FrontierTier {
    var label: String {
        switch self {
        case .verifiedFrontier: "Verified"
        case .speculativeFrontier: "Speculative"
        case .mythical: "Mythical"
        }
    }
}
