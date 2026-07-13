import SwiftUI

enum SecretLabRanking {
    struct RankedRow: Identifiable, Equatable {
        var id: UUID { peptide.id }
        let rank: Int
        let peptide: Peptide
        let scoreLabel: String
    }

    static func labCandidates(from peptides: [Peptide]) -> [Peptide] {
        peptides.filter {
            $0.isSecret ||
                $0.verificationStatus == .draft ||
                $0.developmentStage == .phase3 ||
                $0.developmentStage == .phase2 ||
                $0.developmentStage == .phase1 ||
                $0.category == .experimental
        }
    }

    static func highestEvidenceCandidates(from peptides: [Peptide]) -> [Peptide] {
        labCandidates(from: peptides)
            .filter { !$0.sourcePacket.isEmpty && $0.evidenceScore > 0 }
            .sorted { lhs, rhs in
                if lhs.evidenceScore != rhs.evidenceScore {
                    return lhs.evidenceScore > rhs.evidenceScore
                }
                return lhs.displaySourceCount > rhs.displaySourceCount
            }
    }

    static func rankedRows(from peptides: [Peptide], filter: SecretLabSort = .hype, catalog: [Peptide]? = nil) -> [RankedRow] {
        let catalog = catalog ?? PeptideCatalog.build()
        var seen = Set<UUID>()
        return filter.sort(peptides)
            .filter { seen.insert($0.id).inserted }
            .map { peptide in
                RankedRow(
                    rank: filter.globalRank(for: peptide, catalog: catalog),
                    peptide: peptide,
                    scoreLabel: filter.scoreLabel(for: peptide)
                )
            }
            .sorted { lhs, rhs in
                if lhs.rank != rhs.rank { return lhs.rank < rhs.rank }
                if lhs.peptide.evidenceScore != rhs.peptide.evidenceScore {
                    return lhs.peptide.evidenceScore > rhs.peptide.evidenceScore
                }
                return lhs.peptide.name.localizedCaseInsensitiveCompare(rhs.peptide.name) == .orderedAscending
            }
    }
}

enum SecretLabSort: CaseIterable {
    case hype
    case evidence
    case frontierScore
    case pipeline
    case alphabetical

    func sort(_ peptides: [Peptide]) -> [Peptide] {
        switch self {
        case .hype:
            PeptideSortMode.mostDiscussed.sort(peptides)
        case .evidence:
            PeptideSortMode.strongestEvidence.sort(peptides)
        case .frontierScore:
            PeptideSortMode.frontier.sort(peptides)
        case .pipeline:
            peptides.sorted {
                if $0.developmentStage.rank != $1.developmentStage.rank { return $0.developmentStage.rank > $1.developmentStage.rank }
                return $0.evidenceScore > $1.evidenceScore
            }
        case .alphabetical:
            PeptideSortMode.alphabetical.sort(peptides)
        }
    }

    func scoreLabel(for peptide: Peptide) -> String {
        switch self {
        case .hype: "HYPE \(peptide.pbHypeScore)"
        case .evidence: "EVID \(peptide.evidenceScore)"
        case .frontierScore: "LAB \(peptide.pbHypeScore + peptide.evidenceScore)"
        case .pipeline: peptide.developmentStage.dossierLikeLabel
        case .alphabetical: "A-Z"
        }
    }

    func globalRank(for peptide: Peptide, catalog: [Peptide]) -> Int {
        switch self {
        case .hype:
            PeptideRankingEngine.hypeRank(for: peptide)
        case .evidence:
            PeptideRankingEngine.metricRanks(for: peptide, catalog: catalog)
                .first { $0.metric == .evidence }?.rank ?? fallbackRank(for: peptide, catalog: catalog)
        case .frontierScore:
            PeptideRankingEngine.metricRanks(for: peptide, catalog: catalog)
                .first { $0.metric == .frontier }?.rank ?? fallbackRank(for: peptide, catalog: catalog)
        case .pipeline, .alphabetical:
            fallbackRank(for: peptide, catalog: catalog)
        }
    }

    private func fallbackRank(for peptide: Peptide, catalog: [Peptide]) -> Int {
        (sort(catalog).firstIndex { $0.id == peptide.id } ?? max(0, catalog.count - 1)) + 1
    }
}

struct SecretLabView: View {
    @State private var showPaywall = false
    @State private var subscriptionService = SubscriptionService.shared
    @State private var path: [LabRoute] = []
    @State private var filter: LabFilter = .mostDiscussed

    private let catalog: [Peptide]
    private let articles: [Article]
    private let watchlist: [Peptide]
    private let peptidesByFilter: [LabFilter: [Peptide]]
    private let rankedRowsByFilter: [LabFilter: [SecretLabRanking.RankedRow]]

    init() {
        let catalog = PeptideCatalog.build()
        let articles = ArticleCatalog.build()
            .filter { $0.category == .secretLab }
            .sorted { $0.publishedAt > $1.publishedAt }
        let watchlist = SecretLabRanking.labCandidates(from: catalog)
        let peptidesByFilter = LabFilter.allCases.reduce(into: [LabFilter: [Peptide]]()) { result, filter in
            result[filter] = Self.filteredPeptides(for: filter, watchlist: watchlist, catalog: catalog, articles: articles)
        }
        self.catalog = catalog
        self.articles = articles
        self.watchlist = watchlist
        self.peptidesByFilter = peptidesByFilter
        self.rankedRowsByFilter = LabFilter.allCases.reduce(into: [LabFilter: [SecretLabRanking.RankedRow]]()) { result, filter in
            result[filter] = SecretLabRanking.rankedRows(
                from: peptidesByFilter[filter] ?? [],
                filter: filter.sort,
                catalog: catalog
            )
        }
    }

    private var trendingNow: [Peptide] {
        watchlist.sorted { $0.popularityRank < $1.popularityRank }
    }

    private var highestEvidence: [Peptide] {
        SecretLabRanking.highestEvidenceCandidates(from: catalog)
    }

    private var hotSignals: [Peptide] {
        PeptideSortMode.mostDiscussed.sort(watchlist).filter { $0.trendDirection == .up || $0.pbHypeScore >= 70 }
    }

    private var pipeline: [Peptide] {
        watchlist.filter {
            $0.developmentStage == .phase3 ||
                $0.developmentStage == .phase2 ||
                $0.developmentStage == .phase1
        }
        .sorted {
            if $0.developmentStage.rank != $1.developmentStage.rank { return $0.developmentStage.rank > $1.developmentStage.rank }
            return $0.evidenceScore > $1.evidenceScore
        }
    }

    private var highHypeLowEvidence: [Peptide] {
        watchlist
            .filter { $0.pbHypeScore >= 55 && $0.evidenceScore < 60 }
            .sorted { lhs, rhs in
                if lhs.pbHypeScore != rhs.pbHypeScore { return lhs.pbHypeScore > rhs.pbHypeScore }
                return lhs.evidenceScore < rhs.evidenceScore
            }
    }

    private var mythicalSignals: [Peptide] {
        watchlist
            .filter { $0.verificationStatus == .draft || $0.evidenceBand == .unclear }
            .sorted { $0.pbHypeScore > $1.pbHypeScore }
    }

    private var newestEmerging: [Article] {
        articles.sorted { $0.publishedAt > $1.publishedAt }
    }

    private var filteredPeptides: [Peptide] {
        peptidesByFilter[filter] ?? []
    }

    private var currentRows: [SecretLabRanking.RankedRow] {
        Array((rankedRowsByFilter[filter] ?? []).prefix(7))
    }

    private static func filteredPeptides(
        for filter: LabFilter,
        watchlist: [Peptide],
        catalog: [Peptide],
        articles: [Article]
    ) -> [Peptide] {
        switch filter {
        case .mostDiscussed:
            return watchlist.sorted { $0.popularityRank < $1.popularityRank }
        case .highestEvidence:
            return SecretLabRanking.highestEvidenceCandidates(from: catalog)
        case .frontierScore:
            return SecretLabSort.frontierScore.sort(watchlist)
        case .pipeline:
            return watchlist.filter {
                $0.developmentStage == .phase3 ||
                    $0.developmentStage == .phase2 ||
                    $0.developmentStage == .phase1
            }
            .sorted {
                if $0.developmentStage.rank != $1.developmentStage.rank { return $0.developmentStage.rank > $1.developmentStage.rank }
                return $0.evidenceScore > $1.evidenceScore
            }
        case .alphabetical:
            return SecretLabSort.alphabetical.sort(watchlist)
        case .newest:
            var seen = Set<UUID>()
            let articleMatches = articles.compactMap { article in
                watchlist.first { article.title.localizedCaseInsensitiveContains($0.name) }
            }
            return (articleMatches + watchlist.sorted { $0.popularityRank < $1.popularityRank })
                .filter { seen.insert($0.id).inserted }
        }
    }

    private var secondaryLabTitle: String {
        filter == .highestEvidence ? "Hype" : "Highest Evidence"
    }

    private var secondaryLabPeptides: [Peptide] {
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

                if subscriptionService.canAccessSecretLab() {
                    ScrollView {
                        VStack(alignment: .leading, spacing: PB.Space.s5) {
                            header
                            filterRow
                            labSpotlight
                            signalList(title: filter.title, rows: currentRows)
                            emergingBriefs
                            Color.clear.frame(height: 150)
                        }
                        .padding(.horizontal, PB.Space.s4)
                        .safeAreaPadding(.top, PB.Space.s2)
                        .padding(.top, PB.Space.s4)
                    }
                    .scrollIndicators(.hidden)
                } else {
                    lockedLabLanding
                }
            }
            .toolbar(.hidden, for: .navigationBar)
                    .navigationDestination(for: LabRoute.self) { route in
                switch route {
                case .peptide(let peptide):
                    PeptideDetailView(peptide: peptide)
                case .brief(let article):
                    LabBriefDetailView(article: article)
                }
            }
        }
        .fullScreenCover(isPresented: $showPaywall) { PaywallView() }
        .task {
            await subscriptionService.updateSubscriptionStatus()
        }
    }

    private var lockedLabLanding: some View {
        VStack(alignment: .leading, spacing: PB.Space.s4) {
            Spacer(minLength: 20)
            Text("— PEPTIDE PASS").pbMicro(color: PB.Gold.g500).pbMonoDynamicType()
            Text("Unlock the Secret Lab.")
                .font(PBType.display)
                .foregroundColor(.white)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
            Text("Frontier briefs, unique Lab rankings, source links, trend signals, and emerging peptide watchlists are premium.")
                .font(PBType.body)
                .foregroundColor(PB.Text.secondary)
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: PB.Space.s2) {
                lockedFeature("Frontier briefs", "Early research context with sources linked.", "doc.text.magnifyingglass")
                lockedFeature("Trend rankings", "Unique ranks, evidence, and attention signals.", "chart.line.uptrend.xyaxis")
                lockedFeature("Source links", "Open the paper trail before trusting a claim.", "link")
            }
            .padding(.vertical, PB.Space.s2)

            Button { showPaywall = true } label: {
                HStack {
                    Image(systemName: "lock.open.fill")
                    Text("Unlock Peptide Pass")
                    Spacer()
                    Image(systemName: "arrow.up.right")
                }
            }
            .buttonStyle(PBSolidButtonStyle(tone: .gold))
            .accessibilityLabel("Unlock Secret Lab with Peptide Pass")

            Button {
                Task { await subscriptionService.restorePurchases() }
            } label: {
                Text("Restore purchase")
                    .font(PBType.label)
                    .foregroundColor(PB.Text.secondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
            }
            .buttonStyle(.plain)
            Spacer()
        }
        .padding(.horizontal, PB.Space.s4)
        .safeAreaPadding(.top, PB.Space.s2)
    }

    private func lockedFeature(_ title: String, _ subtitle: String, _ icon: String) -> some View {
        HStack(spacing: PB.Space.s3) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .heavy))
                .foregroundColor(PB.Gold.g500)
                .frame(width: 42, height: 42)
                .background(Circle().fill(PB.Gold.bg))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(PBType.title3)
                    .foregroundColor(PB.Text.primary)
                Text(subtitle)
                    .font(PBType.bodySmall)
                    .foregroundColor(PB.Text.secondary)
                    .lineLimit(2)
            }
            Spacer()
            Image(systemName: "lock.fill")
                .font(.system(size: 12, weight: .heavy))
                .foregroundColor(PB.Gold.g500)
        }
        .padding(PB.Space.s3)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.lg)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(PB.Gold.g500.opacity(0.24), lineWidth: 1))
        )
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: PB.Space.s4) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("— TOP SECRET").pbMicro(color: PB.Gold.g500)
                    Text("Secret Lab")
                        .font(PBType.display)
                        .foregroundColor(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                    Text("Track what is moving before it goes mainstream.")
                        .font(PBType.sans(18, weight: .heavy))
                        .foregroundColor(PB.Text.primary)
                }
                Spacer()
                Image(systemName: "folder.badge.gearshape")
                    .font(.system(size: 48, weight: .heavy))
                    .foregroundColor(PB.Gold.g500)
                    .frame(width: 92, height: 92)
                    .background(
                        RoundedRectangle(cornerRadius: PB.Radius.xl)
                            .fill(PB.Surface.bg0.opacity(0.55))
                            .overlay(RoundedRectangle(cornerRadius: PB.Radius.xl).stroke(PB.Gold.g500.opacity(0.42), lineWidth: 1))
                    )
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
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
            ForEach(LabFilter.allCases, id: \.self) { item in
                Button {
                    guard filter != item else { return }
                    var transaction = Transaction()
                    transaction.animation = nil
                    withTransaction(transaction) {
                        filter = item
                    }
                } label: {
                    Text(item.title)
                        .font(PBType.label)
                        .foregroundColor(filter == item ? PB.Surface.bg0 : PB.Text.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                        .frame(maxWidth: .infinity, minHeight: 38)
                        .background(
                            Capsule()
                                .fill(filter == item ? PB.Gold.g500 : PB.Surface.bg3)
                                .overlay(Capsule().stroke(filter == item ? Color.clear : PB.Hairline.regular, lineWidth: 1))
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Secret Lab filter \(item.title)")
            }
        }
    }

    private var labSpotlight: some View {
        let peptide = filteredPeptides.first ?? trendingNow.first
        return Group {
            if let peptide {
                Button {
                    openLabRoute(.peptide(peptide))
                } label: {
                    VStack(alignment: .leading, spacing: PB.Space.s4) {
                        HStack {
                            PBBadge(text: "HOT FILE", style: .gold)
                            Spacer()
                            Text("#\(peptide.popularityRank) attention rank")
                                .font(PBType.sans(12, weight: .heavy))
                                .foregroundColor(PB.Gold.g500)
                        }
                        HStack(spacing: PB.Space.s4) {
                            PeptideOrb(peptide: peptide, size: 76)
                            VStack(alignment: .leading, spacing: 6) {
                                Text(peptide.name)
                                    .font(PBType.title1)
                                    .foregroundColor(.white)
                                    .lineLimit(2)
                                Text(peptide.plainEnglishFunction)
                                    .font(PBType.sans(15, weight: .heavy))
                                    .foregroundColor(PB.Text.primary)
                                    .lineLimit(3)
                                Text("\(peptide.category.rawValue) • \(peptide.peptideClass.shortPurposeLabel)")
                                    .font(PBType.sans(12, weight: .heavy))
                                    .foregroundColor(peptide.peptideClass.accentColor)
                                    .lineLimit(2)
                            }
                        }
                        Text("Open classified brief →")
                            .font(PBType.sans(16, weight: .heavy))
                            .foregroundColor(PB.Gold.g500)
                    }
                    .padding(PB.Space.s4)
                    .background(
                        RoundedRectangle(cornerRadius: PB.Radius.xl)
                            .fill(
                                LinearGradient(
                                    colors: [peptide.peptideClass.accentColor.opacity(0.18), PB.Gold.g500.opacity(0.10), PB.Surface.bg3],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .overlay(RoundedRectangle(cornerRadius: PB.Radius.xl).stroke(PB.Gold.g500.opacity(0.32), lineWidth: 1))
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func labBoard(title: String, subtitle: String, peptides: [Peptide], accent: Color) -> some View {
        VStack(alignment: .leading, spacing: PB.Space.s3) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(PBType.title2)
                        .tracking(-0.4)
                        .foregroundColor(PB.Text.primary)
                    Text(subtitle)
                        .font(PBType.bodySmall)
                        .foregroundColor(PB.Text.secondary)
                        .lineLimit(1)
                }
                Spacer()
                Text("\(peptides.count)")
                    .pbMicro(color: accent)
            }
            LazyVGrid(columns: [.init(.flexible()), .init(.flexible())], spacing: PB.Space.s3) {
                ForEach(peptides) { peptide in
                    PeptideSignalCard(peptide: peptide, signal: signalLabel(for: peptide)) {
                        openLabRoute(.peptide(peptide))
                    }
                }
            }
        }
    }

    private func signalList(title: String, rows: [SecretLabRanking.RankedRow]) -> some View {
        VStack(alignment: .leading, spacing: PB.Space.s3) {
            Text(title)
                .font(PBType.title2)
                .foregroundColor(.white)
            VStack(spacing: PB.Space.s2) {
                ForEach(rows) { row in
                    Button {
                        openLabRoute(.peptide(row.peptide))
                    } label: {
                        HStack(spacing: PB.Space.s3) {
                            PeptideOrb(peptide: row.peptide, size: 48)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(row.peptide.name)
                                    .font(PBType.sans(17, weight: .heavy))
                                    .foregroundColor(.white)
                                    .lineLimit(1)
                                Text(row.peptide.peptideClass.shortPurposeLabel)
                                    .font(PBType.sans(13, weight: .heavy))
                                    .foregroundColor(row.peptide.peptideClass.accentColor)
                                    .lineLimit(1)
                                Text(row.peptide.category.rawValue)
                                    .font(PBType.mono(9, weight: .heavy))
                                    .foregroundColor(PB.Text.quaternary)
                                    .lineLimit(1)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 3) {
                                Text(row.scoreLabel)
                                    .font(PBType.mono(9, weight: .heavy))
                                    .foregroundColor(PB.Text.primary)
                                Text("#\(row.rank)")
                                    .font(PBType.mono(15, weight: .heavy))
                                    .foregroundColor(PB.Gold.g500)
                            }
                        }
                        .padding(PB.Space.s3)
                        .background(
                            RoundedRectangle(cornerRadius: PB.Radius.lg)
                                .fill(row.peptide.peptideClass.accentColor.opacity(0.09))
                                .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(row.peptide.peptideClass.accentColor.opacity(0.25), lineWidth: 1))
                        )
                    }
                    .buttonStyle(.plain)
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
        Button {
            openLabRoute(.brief(article))
        } label: {
            VStack(alignment: .leading, spacing: PB.Space.s2) {
                HStack {
                    PBBadge(text: article.frontierTier?.label ?? "Lab", style: article.frontierTier == .mythical ? .warn : .blue)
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
                    Text("Open brief →")
                        .font(PBType.label)
                        .foregroundColor(PB.Accent.a300)
                }
            }
            .padding(PB.Space.s4)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.lg)
                    .fill(PB.Surface.bg3)
                    .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(PB.Hairline.regular, lineWidth: 1))
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var premiumCTA: some View {
        if subscriptionService.canAccessSecretLab() {
            EmptyView()
        } else {
        Button { showPaywall = true } label: {
            HStack(spacing: PB.Space.s3) {
                Image(systemName: "lock.open.fill")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(PB.Gold.g500)
                    .frame(width: 46, height: 46)
                    .background(Circle().fill(PB.Gold.bg))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Unlock Peptide Pass")
                        .font(PBType.title3)
                        .foregroundColor(PB.Text.primary)
                    Text("Hype ranks, sources, classified briefs.")
                        .font(PBType.bodySmall)
                        .foregroundColor(PB.Text.primary)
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
    }

    private func openLabRoute(_ route: LabRoute) {
        guard subscriptionService.canAccessSecretLab() else {
            showPaywall = true
            return
        }

        path.append(route)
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

    private func signalLabel(for peptide: Peptide) -> String {
        if peptide.verificationStatus == .draft { return "MYTH" }
        if peptide.developmentStage == .phase3 { return "P3" }
        if peptide.evidenceScore >= 80 { return "STRONG" }
        if peptide.pbHypeScore >= 70 { return "HOT" }
        return signalText(peptide)
    }
}

private enum LabFilter: CaseIterable {
    case mostDiscussed
    case highestEvidence
    case frontierScore
    case pipeline
    case alphabetical
    case newest

    var sort: SecretLabSort {
        switch self {
        case .mostDiscussed: .hype
        case .highestEvidence: .evidence
        case .frontierScore: .frontierScore
        case .pipeline: .pipeline
        case .alphabetical: .alphabetical
        case .newest: .hype
        }
    }

    var title: String {
        switch self {
        case .mostDiscussed: "Hype rank"
        case .highestEvidence: "Highest evidence"
        case .frontierScore: "Frontier score"
        case .pipeline: "Clinical stage"
        case .alphabetical: "A-Z"
        case .newest: "Newest"
        }
    }

    var subtitle: String {
        switch self {
        case .mostDiscussed: "Ranked by attention and popularity."
        case .highestEvidence: "Best-supported frontier cards."
        case .frontierScore: "Research-stage and attention combined."
        case .pipeline: "Phase and development-stage ordering."
        case .alphabetical: "Name-first scan."
        case .newest: "Latest visible research briefs."
        }
    }
}

private enum LabRoute: Hashable {
    case peptide(Peptide)
    case brief(Article)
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

private extension DevelopmentStage {
    var rank: Int {
        switch self {
        case .approved: 6
        case .phase3: 5
        case .phase2: 4
        case .phase1: 3
        case .preclinical: 2
        case .experimental: 1
        case .unclear: 0
        }
    }

    var dossierLikeLabel: String {
        switch self {
        case .approved: "APPROVED"
        case .phase3: "PHASE 3"
        case .phase2: "PHASE 2"
        case .phase1: "PHASE 1"
        case .preclinical: "PRECLIN"
        case .experimental: "EXPER"
        case .unclear: "UNCLEAR"
        }
    }
}
