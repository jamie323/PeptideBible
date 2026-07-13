import SwiftUI
import SwiftData

// MARK: - PeptideDetailView (redesign v1)
// Implements `design-handoff/.../Phase 2 - Peptide Detail.html` / `PeptideDetail.jsx`.
// PeptideDex profile detail.
//
// Sections mirror the mockup. Where the current Peptide model lacks structured
// data that the design assumes (titration table rows, RCT counts, side-effect
// percentages, category-momentum metrics, related compounds), sections degrade
// gracefully — hidden or filled with the available scalar value.

struct PeptideDetailView: View {
    let peptide: Peptide

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var vm: PeptideDetailViewModel
    @State private var showPaywall = false
    @State private var showAddToStack = false
    @State private var showBibliography = false
    @State private var showFullBrief = false
    @State private var showComparison = false
    @State private var showRankExplanation = false
    @State private var justAdded = false
    @State private var isAlreadyInStack = false
    @State private var saved = false
    @State private var titleVisible = false
    @State private var didTrackReviewMoment = false

    init(peptide: Peptide) {
        self.peptide = peptide
        self._vm = State(initialValue: PeptideDetailViewModel(peptide: peptide))
    }

    var body: some View {
        Group {
            if vm.canAccess {
                content
            } else {
                lockedContent
            }
        }
        .background(PB.Surface.bg1.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .fullScreenCover(isPresented: $showPaywall) { PaywallView() }
        .fullScreenCover(isPresented: $showBibliography) {
            BibliographySheet(peptide: peptide)
        }
        .fullScreenCover(isPresented: $showFullBrief) {
            FullPeptideBriefSheet(peptide: peptide)
        }
        .fullScreenCover(isPresented: $showComparison) {
            PeptideComparisonSheet(title: vm.comparisonTitle, peptides: vm.comparisonCandidates)
        }
        .alert("How This Ranking Works", isPresented: $showRankExplanation) {
            Button("Got it", role: .cancel) {
                showRankExplanation = false
            }
        } message: {
            Text(PeptideRankingEngine.explanation(for: peptide))
        }
        .sheet(isPresented: $showAddToStack) {
            AddToStackSheet(peptide: peptide) { active in
                guard !stackContainsCurrentPeptide() else {
                    isAlreadyInStack = true
                    showAddToStack = false
                    return
                }
                let stackCountBefore = (try? modelContext.fetchCount(FetchDescriptor<ActivePeptide>())) ?? 0
                modelContext.insert(active)
                try? modelContext.save()
                justAdded = true
                isAlreadyInStack = true
                showAddToStack = false
                if stackCountBefore == 0 {
                    CelebrationManager.shared.trigger(.firstStackAdd)
                }
            }
            .presentationDetents([.medium, .large])
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .onAppear {
            saved = SavedPeptideStore.isSaved(peptide)
            isAlreadyInStack = stackContainsCurrentPeptide()
            if !didTrackReviewMoment {
                didTrackReviewMoment = true
                ReviewService.shared.trackPeptideViewed()
            }
        }
        .overlay(alignment: .top) {
            if justAdded {
                AddedToStackToast()
                    .padding(.top, PB.Space.s4)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                            withAnimation { justAdded = false }
                        }
                    }
            }
        }
    }

    // MARK: - Scrollable content + sticky nav + sticky CTA

    private var content: some View {
        ZStack(alignment: .bottom) {
            ambientTopGlow
            scrollContent
            PBStickyBottomCTA { ctaBar }
        }
    }

    private var lockedContent: some View {
        ZStack(alignment: .topLeading) {
            LockedPeptideView(peptide: peptide) { showPaywall = true }
            navIconButton(systemName: "chevron.left") { dismiss() }
                .padding(.leading, PB.Space.s4)
                .padding(.top, PB.Space.s4)
        }
    }

    private var ambientTopGlow: some View {
        LinearGradient(
            colors: [PB.Accent.a700.opacity(0.22), .clear],
            startPoint: .top,
            endPoint: .center
        )
        .frame(height: 260)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    private var scrollContent: some View {
        GeometryReader { proxy in
            ScrollView(.vertical) {
                VStack(spacing: PB.Space.s3) {
                    scrollTracker
                    navBar
                    collectorHeroCard
                    whatItDoesCard
                    if vm.safetySnapshotIsActionable {
                        safetyUsageSnapshotCard
                    } else {
                        sourceLimitedSafetyCard
                    }
                    if peptide.verificationStatus == .draft || !vm.safetySnapshotIsActionable {
                        watchlistNoticeCard
                    }
                    sourcesFooter
                    Color.clear.frame(height: 100) // reserve for sticky CTA
                }
                .padding(.horizontal, PB.Space.s4)
                .safeAreaPadding(.top, PB.Space.s2)
                .frame(width: proxy.size.width, alignment: .top)
            }
            .coordinateSpace(name: "peptideScroll")
            .scrollIndicators(.hidden)
        }
    }

    private var scrollTracker: some View {
        GeometryReader { geo in
            Color.clear.preference(
                key: ScrollYPrefKey.self,
                value: -geo.frame(in: .named("peptideScroll")).minY
            )
        }
        .frame(height: 0)
        .onPreferenceChange(ScrollYPrefKey.self) { newValue in
            let shouldShowTitle = newValue > 160
            guard shouldShowTitle != titleVisible else { return }
            titleVisible = shouldShowTitle
        }
    }

    // MARK: - Nav bar (sticky, glass when titleVisible)

    private var navBar: some View {
        HStack(spacing: PB.Space.s2) {
            navIconButton(systemName: "chevron.left") { dismiss() }
            if titleVisible {
                Text(peptide.name)
                    .font(PBType.title3)
                    .foregroundColor(PB.Text.primary)
                    .transition(.opacity)
            }
            Spacer()
            navIconButton(systemName: saved ? "bookmark.fill" : "bookmark") {
                saved.toggle()
                SavedPeptideStore.setSaved(saved, for: peptide)
            }
            .accessibilityLabel(saved ? "Remove bookmark" : "Bookmark peptide")
            ShareLink(item: shareText) {
                navIcon(systemName: "square.and.arrow.up")
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, PB.Space.s2)
        .padding(.vertical, PB.Space.s2)
        .background(titleVisible ? navBarGlass : nil)
        .overlay(alignment: .bottom) {
            if titleVisible {
                Rectangle()
                    .fill(PB.Hairline.regular)
                    .frame(height: 1)
            }
        }
        .animation(.easeOut(duration: 0.18), value: titleVisible)
    }

    @ViewBuilder
    private var navBarGlass: some View {
        ZStack {
            PB.Surface.bg1.opacity(0.78)
            Rectangle().fill(.ultraThinMaterial)
        }
    }

    private func navIconButton(systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            navIcon(systemName: systemName)
        }
        .foregroundColor(PB.Text.secondary)
        .buttonStyle(.plain)
    }

    private func navIcon(systemName: String) -> some View {
        Image(systemName: systemName)
            .font(.system(size: 15, weight: .semibold))
            .frame(width: 36, height: 36)
            .background(
                Circle()
                    .fill(Color.white.opacity(0.04))
                    .overlay(Circle().stroke(PB.Hairline.regular, lineWidth: 1))
            )
            .foregroundColor(PB.Text.secondary)
    }

    private var shareText: String {
        "\(peptide.name) in Peptide Bible: \(peptide.elevatorPitch)"
    }

    // MARK: - Hero

    private var collectorHeroCard: some View {
        VStack(alignment: .leading, spacing: PB.Space.s3) {
            HStack(alignment: .center) {
                PBRarityBadge(rarity: peptide.pbRarity)
                Spacer()
                Text(peptide.pbDexNumber)
                    .font(PBType.mono(16, weight: .heavy))
                    .foregroundColor(PB.Text.primary)
            }

            HStack(alignment: .center, spacing: PB.Space.s3) {
                peptideArtPanel
                heroTextStack
                    .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
                    .layoutPriority(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(minimum: 0), spacing: 7), count: 3),
                spacing: 7
            ) {
                let bestRanking = PeptideRankingEngine.bestRanking(for: peptide)
                cardStat("Evidence", value: PeptideHeroCardCopy.evidenceStat(for: peptide), color: peptide.pbRarity.color)
                cardStat(
                    "Best Ranking",
                    value: bestRanking.badge,
                    color: rankingColor(bestRanking.metric),
                    showsHelp: true
                ) {
                    DexNavigationCoordinator.shared.open(.ranking(bestRanking.metric))
                    dismiss()
                }
                cardStat(vm.profileDepthTitle, value: "\(peptide.displaySourceCount)", color: PB.Accent.a300)
            }

            DetailFlowLayout(spacing: 7) {
                ForEach(Array(primaryBadges.prefix(3)), id: \.self) { badge in
                    heroChip(badge, color: badge == "FDA Approved" ? PB.Semantic.ok : peptide.pbRarity.color)
                }
            }
        }
        .padding(PB.Space.s4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
        .contentShape(Rectangle())
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            peptide.category.accentColor.opacity(0.26),
                            PB.Surface.bg3,
                            PB.Surface.bg0.opacity(0.82)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(holoFoil.clipShape(RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)))
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                        .stroke(peptide.category.accentColor.opacity(0.52), lineWidth: 1.6)
                )
                .shadow(color: peptide.category.accentColor.opacity(0.24), radius: 28, y: 10)
        )
    }

    private var heroTextStack: some View {
        VStack(alignment: .leading, spacing: PB.Space.s2) {
            Text(peptide.category.displayName.uppercased())
                .font(PBType.mono(10, weight: .heavy))
                .tracking(1.4)
                .foregroundColor(peptide.category.accentColor)

            Text(peptide.name)
                .font(PBType.sans(28, weight: .heavy, relativeTo: .title))
                .foregroundColor(PB.Text.primary)
                .lineLimit(3)
                .minimumScaleFactor(0.70)
                .allowsTightening(true)
                .fixedSize(horizontal: false, vertical: true)

            Text(cardTagline)
                .font(PBType.bodySmall)
                .foregroundColor(PB.Text.primary.opacity(0.88))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var peptideArtPanel: some View {
        ZStack {
            RoundedRectangle(cornerRadius: PB.Radius.lg, style: .continuous)
                .fill(
                    RadialGradient(
                        colors: [
                            peptide.category.accentColor.opacity(0.36),
                            PB.Surface.bg4,
                            PB.Surface.bg0
                        ],
                        center: .topLeading,
                        startRadius: 8,
                        endRadius: 120
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.lg, style: .continuous)
                        .stroke(Color.white.opacity(0.14), lineWidth: 1)
                )
            PeptideOrb(peptide: peptide, size: 94)
            Text(peptide.category.displayName.uppercased())
                .font(PBType.mono(8, weight: .heavy))
                .tracking(0.8)
                .foregroundColor(PB.Text.primary)
                .padding(.horizontal, 7)
                .padding(.vertical, 4)
                .background(Capsule().fill(Color.black.opacity(0.34)))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .padding(8)
        }
        .frame(width: 126, height: 146)
    }

    private var holoFoil: some View {
        LinearGradient(
            colors: [
                .clear,
                Color.white.opacity(peptide.pbRarity == .legendary || peptide.pbRarity == .rare ? 0.16 : 0.05),
                peptide.category.accentColor.opacity(0.10),
                .clear
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var cardTagline: String {
        if peptide.verificationStatus == .draft { return "Early research signal. Verify first." }
        if peptide.developmentStage == .approved { return "Approved profile. Sources linked." }
        return peptide.elevatorPitch
    }

    private var primaryBadges: [String] {
        PeptideHeroCardCopy.summaryTags(for: peptide)
            .filter { $0.caseInsensitiveCompare(peptide.category.displayName) != .orderedSame }
    }

    private func heroChip(_ text: String, color: Color) -> some View {
        Text(text)
            .font(PBType.sans(12, weight: .heavy, relativeTo: .caption))
            .foregroundColor(text == "FDA Approved" ? PB.Surface.bg0 : PB.Text.primary)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .frame(minHeight: 34)
            .lineLimit(2)
            .minimumScaleFactor(0.72)
            .fixedSize(horizontal: false, vertical: true)
            .background(
                Capsule()
                    .fill(text == "FDA Approved" ? color : color.opacity(0.14))
                    .overlay(Capsule().stroke(color.opacity(0.45), lineWidth: 1))
            )
    }

    private func cardStat(
        _ label: String,
        value: String,
        color: Color,
        showsHelp: Bool = false,
        onValueTap: (() -> Void)? = nil
    ) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Text(label)
                    .font(PBType.sans(10, weight: .heavy))
                    .foregroundColor(PB.Text.tertiary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                if showsHelp {
                    Button {
                        showRankExplanation = true
                    } label: {
                        Image(systemName: "questionmark.circle.fill")
                            .font(.system(size: 13, weight: .heavy))
                            .foregroundColor(color)
                            .frame(width: 28, height: 28)
                            .contentShape(Rectangle())
                            .accessibilityLabel("Explain ranking")
                            .accessibilityHint("Shows how this peptide's best ranking is calculated.")
                    }
                    .buttonStyle(.plain)
                }
            }
            Button {
                onValueTap?()
            } label: {
                HStack(spacing: 4) {
                    Text(value)
                        .font(PBType.mono(13.5, weight: .heavy))
                        .foregroundColor(PB.Text.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.62)
                        .allowsTightening(true)
                    if onValueTap != nil {
                        Image(systemName: "arrow.up.forward")
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundColor(color)
                    }
                }
            }
            .buttonStyle(.plain)
            .disabled(onValueTap == nil)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.sm)
                .fill(Color.white.opacity(0.06))
                .overlay(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(color)
                        .frame(width: 4)
                }
        )
        .dynamicTypeSize(...DynamicTypeSize.large)
    }

    private func rankingColor(_ metric: PeptideRankingMetric) -> Color {
        switch metric {
        case .overall: PB.Accent.a300
        case .hype: PB.Gold.g500
        case .evidence: PB.Semantic.ok
        case .frontier: PB.Section.neonCyan
        }
    }

    private func sourceFootnote(_ text: String) -> some View {
        Text(text)
            .font(PBType.mono(10, weight: .medium))
            .tracking(0.4)
            .foregroundColor(PB.Semantic.warn)
            .lineSpacing(2)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var safetyUsageSnapshotCard: some View {
        let summary = PeptideSafetyUsageSummary.make(for: peptide)

        return PBCard {
            VStack(alignment: .leading, spacing: PB.Space.s3) {
                SectionHead(idx: "03", title: "Dose & Safety", aside: sourceSnapshotAside)

                VStack(spacing: PB.Space.s3) {
                    snapshotTile(icon: "number", title: "Source amount", value: sourceDoseSnapshot(summary), color: PB.Gold.g500)
                    snapshotTile(icon: "clock", title: "Schedule", value: summary.frequency, color: PB.Accent.a300)
                    snapshotTile(icon: "calendar", title: "Cycle guide", value: cycleGuideSnapshot, color: PB.Accent.a300)
                    snapshotTile(icon: "point.3.connected.trianglepath.dotted", title: "Route / form", value: summary.route, color: PB.Accent.a300)
                    snapshotTile(icon: "shield.lefthalf.filled", title: "Side effects", value: summary.safetyStatus, color: safetySnapshotColor)
                    snapshotTile(icon: "exclamationmark.triangle", title: "Warnings", value: summary.avoidNote, color: PB.Semantic.warn)
                }

                sourceFootnote("Source context only. Not personal medical advice.")
            }
        }
    }

    private func sourceDoseSnapshot(_ summary: PeptideSafetyUsageSummary) -> String {
        guard let dosage = peptide.dosage else { return summary.doseStatus }
        if let amount = condensedSourceAmount(from: dosage.typicalDose) {
            return amount
        }
        return dosage.typicalDose
    }

    private var cycleGuideSnapshot: String {
        guard let cycle = peptide.dosage?.cycleLength.trimmingCharacters(in: .whitespacesAndNewlines),
              !cycle.isEmpty else {
            return "Not established from linked sources."
        }
        return cycle
    }

    private func condensedSourceAmount(from text: String) -> String? {
        let pattern = #"(\d+(?:\.\d+)?)\s*(mg|mcg|IU)"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            return nil
        }

        let range = NSRange(text.startIndex..., in: text)
        let matches = regex.matches(in: text, options: [], range: range)
        let amounts = matches.compactMap { match -> String? in
            guard let amountRange = Range(match.range(at: 1), in: text),
                  let unitRange = Range(match.range(at: 2), in: text) else { return nil }
            return "\(text[amountRange]) \(text[unitRange])"
        }

        let uniqueAmounts = Array(NSOrderedSet(array: amounts)) as? [String] ?? amounts
        guard let first = uniqueAmounts.first else { return nil }
        if uniqueAmounts.count >= 2 {
            return "\(first)-\(uniqueAmounts[1]) source range"
        }
        return "\(first) source amount"
    }

    private var sourceSnapshotAside: String {
        if peptide.hasSourceBackedDosage || peptide.hasSourceBackedSafety {
            return "Sources linked"
        }
        if peptide.verificationStatus == .draft {
            return "Verify first"
        }
        return "Check sources"
    }

    private var safetySnapshotColor: Color {
        switch peptide.verificationStatus {
        case .blocked:
            return PB.Semantic.err
        case .draft:
            return PB.Semantic.warn
        case .verified, .partiallyVerified:
            return peptide.hasSourceBackedSafety ? PB.Semantic.ok : PB.Semantic.warn
        }
    }

    private var doseSafetySubheaderFont: Font {
        PBType.sans(12.4, weight: .heavy, relativeTo: .caption)
    }

    private func snapshotTile(icon: String, title: String, value: String, color: Color) -> some View {
        HStack(alignment: .top, spacing: PB.Space.s3) {
            ZStack {
                RoundedRectangle(cornerRadius: PB.Radius.sm, style: .continuous)
                    .fill(color.opacity(0.18))
                    .frame(width: 42, height: 42)
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .heavy))
                    .foregroundColor(color)
            }
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(doseSafetySubheaderFont)
                    .foregroundColor(color)
                    .textCase(.uppercase)
                    .lineLimit(1)
                    .minimumScaleFactor(0.76)
                    .allowsTightening(true)

                Text(value)
                    .font(PBType.sans(13.2, weight: .medium, relativeTo: .footnote))
                    .foregroundColor(PB.Text.primary.opacity(0.94))
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .padding(PB.Space.s3)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md, style: .continuous)
                .fill(color.opacity(0.09))
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.md, style: .continuous)
                        .stroke(color.opacity(0.24), lineWidth: 1)
                )
        )
        .dynamicTypeSize(...DynamicTypeSize.medium)
    }

    // MARK: - What it does

    private var whatItDoesCard: some View {
        PBCard {
            VStack(alignment: .leading, spacing: PB.Space.s3) {
                SectionHead(idx: "02", title: "Fast Summary")
                Text(peptide.overview)
                    .font(PBType.body)
                    .foregroundColor(PB.Text.primary)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button {
                    showFullBrief = true
                } label: {
                    HStack {
                        Text("Open Detailed Brief")
                            .font(PBType.sans(15, weight: .heavy))
                        Spacer()
                        Image(systemName: "doc.text.magnifyingglass")
                    }
                    .foregroundColor(PB.Accent.a300)
                    .padding(.horizontal, 14)
                    .frame(height: 44)
                    .background(
                        RoundedRectangle(cornerRadius: PB.Radius.md)
                            .fill(PB.Accent.bg)
                            .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Accent.a500.opacity(0.32), lineWidth: 1))
                    )
                }
                .buttonStyle(.plain)
                if !vm.comparisonCandidates.isEmpty {
                    Button {
                        showComparison = true
                    } label: {
                        HStack {
                            Text(vm.comparisonTitle)
                                .font(PBType.sans(15, weight: .heavy))
                            Spacer()
                            Image(systemName: "rectangle.split.3x1")
                        }
                        .foregroundColor(PB.Semantic.ok)
                        .padding(.horizontal, 14)
                        .frame(height: 44)
                        .background(
                            RoundedRectangle(cornerRadius: PB.Radius.md)
                                .fill(PB.Semantic.ok.opacity(0.12))
                                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Semantic.ok.opacity(0.28), lineWidth: 1))
                        )
                    }
                    .buttonStyle(.plain)
                }
                Text("Opens the deeper dossier with source context, mechanism, evidence, hype signal, and tracking notes.")
                    .font(PBType.mono(10, weight: .medium))
                    .tracking(0.4)
                    .foregroundColor(PB.Text.tertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var sourceLimitedSafetyCard: some View {
        PBCard {
            VStack(alignment: .leading, spacing: PB.Space.s3) {
                SectionHead(idx: "03", title: "Dose & Safety", aside: "Source-limited")
                Text("This entry does not include source-backed dose, route, or safety instructions. It stays read-only until reviewed sources support practical context.")
                    .font(PBType.body)
                    .foregroundColor(PB.Text.secondary)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(spacing: PB.Space.s3) {
                    snapshotTile(icon: "number", title: "Source amount", value: "Not established from linked sources.", color: PB.Gold.g500)
                    snapshotTile(icon: "clock", title: "Schedule", value: "Not established from linked sources.", color: PB.Accent.a300)
                    snapshotTile(icon: "calendar", title: "Cycle guide", value: "Not established from linked sources.", color: PB.Accent.a300)
                    snapshotTile(icon: "point.3.connected.trianglepath.dotted", title: "Route / form", value: "Hidden until source-backed context is reviewed.", color: PB.Accent.a300)
                    snapshotTile(icon: "shield.lefthalf.filled", title: "Side effects", value: "Verify source packet first.", color: PB.Semantic.warn)
                    snapshotTile(icon: "exclamationmark.triangle", title: "Warnings", value: peptide.verificationStatus == .blocked ? "Do not use as a protocol." : "Research reference only.", color: PB.Semantic.warn)
                }
                sourceFootnote("Research reference only. Not medical advice or a protocol.")
            }
        }
    }

    private var watchlistNoticeCard: some View {
        PBCard {
            VStack(alignment: .leading, spacing: PB.Space.s3) {
                SectionHead(idx: "04", title: peptide.verificationStatus == .blocked ? "Caution status" : "Watchlist status", aside: peptide.verificationStatus == .blocked ? "Do not use" : "Verify first")
                Text(peptide.verificationStatus == .blocked ? "This entry is flagged for regulatory or safety concern. It is included for awareness and should not be used as a protocol." : "Discovery/watchlist entry. Dose, route, and safety guidance stay hidden until reviewed sources are attached.")
                    .font(PBType.body)
                    .foregroundColor(PB.Text.secondary)
                    .lineSpacing(3)
                Text("Lead to investigate, not evidence of efficacy or availability.")
                    .font(PBType.bodySmall)
                    .foregroundColor(PB.Semantic.warn)
            }
        }
    }

    // MARK: - Sources footer

    private var sourcesFooter: some View {
        HStack {
            Text("\(peptide.displaySourceCount) sources · \(vm.sourceSummary.isEmpty ? "library" : vm.sourceSummary)")
                .pbMicro()
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Spacer()
            Button { showBibliography = true } label: {
                Text("View sources →").pbMicro(color: PB.Accent.a300)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 4)
        .padding(.vertical, PB.Space.s2)
    }

    // MARK: - Sticky CTA bar

    private var ctaBar: some View {
        HStack {
            if !peptide.isTrackableInPersonalLog {
                Button { showBibliography = true } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "doc.text.magnifyingglass")
                        Text(peptide.verificationStatus == .blocked ? "Read Caution" : "Watch Sources")
                    }
                }
                .buttonStyle(PBOutlineButtonStyle())
            } else if isAlreadyInStack {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                    Text("Already in Tracker")
                }
                .font(PBType.title3)
                .foregroundColor(PB.Accent.a300)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 52)
                .padding(.horizontal, PB.Space.s5)
                .background(PB.Accent.bg)
                .clipShape(RoundedRectangle(cornerRadius: PB.Radius.md, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.md, style: .continuous)
                        .stroke(PB.Accent.a500.opacity(0.30), lineWidth: 1)
                )
            } else {
                Button { showAddToStack = true } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "plus")
                        Text("Add Log Entry")
                    }
                }
                .buttonStyle(PBSolidButtonStyle(tone: .accent))
            }
        }
    }

    private func stackContainsCurrentPeptide() -> Bool {
        let descriptor = FetchDescriptor<ActivePeptide>(
            predicate: #Predicate { $0.isActive == true }
        )
        let activeIDs = ((try? modelContext.fetch(descriptor)) ?? []).map(\.peptideID)
        return StackMembership.isAlreadyTracking(
            peptideID: peptide.id.uuidString,
            activePeptideIDs: activeIDs
        )
    }
}

// MARK: - Sub-views

private struct PeptideComparisonSheet: View {
    let title: String
    let peptides: [Peptide]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            PB.Surface.bg1.ignoresSafeArea()

            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: PB.Space.s3) {
                        Text("Side-by-side reference")
                            .font(PBType.sans(13, weight: .heavy))
                            .foregroundColor(PB.Accent.a300)
                        Text("Compare evidence, stage, source depth, and tracking eligibility. This is educational context only, not a dosing recommendation.")
                            .font(PBType.bodySmall)
                            .foregroundColor(PB.Text.secondary)
                            .lineSpacing(3)

                        ForEach(peptides) { peptide in
                            comparisonRow(peptide)
                        }
                    }
                    .padding(PB.Space.s4)
                }
                .background(PB.Surface.bg1)
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Done") { dismiss() }
                    }
                }
            }
            .background(PB.Surface.bg1.ignoresSafeArea())
            .toolbarBackground(PB.Surface.bg1, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }

    private func comparisonRow(_ peptide: Peptide) -> some View {
        PBCard {
            VStack(alignment: .leading, spacing: PB.Space.s3) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(peptide.name)
                            .font(PBType.title3)
                            .foregroundColor(PB.Text.primary)
                        Text(peptide.useCaseLine)
                            .font(PBType.bodySmall)
                            .foregroundColor(PB.Text.secondary)
                            .lineLimit(3)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer()
                    Text(peptide.pbDexNumber)
                        .font(PBType.mono(12, weight: .heavy))
                        .foregroundColor(PB.Text.tertiary)
                }

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 2), spacing: 8) {
                    compareMetric("Evidence", "\(peptide.evidenceScore)/100", PB.Semantic.ok)
                    compareMetric("Stage", peptide.developmentStage.dossierLabel, PB.Accent.a300)
                    compareMetric("Sources", "\(peptide.displaySourceCount)", PB.Gold.g500)
                    compareMetric("Tracker", peptide.isTrackableInPersonalLog ? "Eligible" : "Read-only", peptide.isTrackableInPersonalLog ? PB.Semantic.ok : PB.Semantic.warn)
                }
            }
        }
    }

    private func compareMetric(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(PBType.mono(10, weight: .heavy))
                .tracking(0.7)
                .foregroundColor(color)
                .textCase(.uppercase)
            Text(value)
                .font(PBType.sans(13, weight: .heavy))
                .foregroundColor(PB.Text.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.sm)
                .fill(color.opacity(0.10))
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.sm).stroke(color.opacity(0.22), lineWidth: 1))
        )
    }
}

struct PeptideDossier {
    struct Section: Identifiable, Equatable {
        let id = UUID()
        let icon: String
        let title: String
        let body: String
        let accent: Color

        static func == (lhs: Section, rhs: Section) -> Bool {
            lhs.title == rhs.title && lhs.body == rhs.body && lhs.icon == rhs.icon
        }
    }

    let summary: String
    let sections: [Section]

    static func make(for peptide: Peptide) -> PeptideDossier {
        var sections: [Section] = []

        sections.append(Section(
            icon: "target",
            title: "Primary Use Case",
            body: peptide.useCaseLine,
            accent: peptide.category.accentColor
        ))

        sections.append(Section(
            icon: "atom",
            title: "Mechanism Lens",
            body: peptide.bodyEffectBullets.joined(separator: " "),
            accent: PB.Accent.a300
        ))

        sections.append(Section(
            icon: "chart.bar.doc.horizontal",
            title: "Evidence Quality",
            body: "Evidence score \(peptide.evidenceScore)/100, \(peptide.evidenceBand.quickReadLabel.lowercased()), \(peptide.developmentStage.dossierLabel.lowercased()), and \(peptide.verificationStatus.dossierLabel.lowercased()).",
            accent: peptide.evidenceScore >= 70 ? PB.Semantic.ok : PB.Gold.g500
        ))

        sections.append(Section(
            icon: "doc.text.magnifyingglass",
            title: "Sources",
            body: peptide.displaySources.isEmpty
                ? "No public sources are attached yet, so practical details are intentionally limited."
                : "\(peptide.displaySourceCount) deduplicated sources linked. Primary source types: \(sourceTypeList(peptide.displaySources)).",
            accent: PB.Accent.a300
        ))

        let safetyUsage = PeptideSafetyUsageSummary.make(for: peptide)
        if safetyUsage.hasActionableSourceContext {
            sections.append(Section(
                icon: "shield.lefthalf.filled",
                title: "Dose & Safety",
                body: [
                    "Amount: \(sourceDoseLine(for: peptide, summary: safetyUsage))",
                    "Schedule: \(safetyUsage.frequency)",
                    "Route/form: \(safetyUsage.route)",
                    "Side effects: \(safetyUsage.safetyStatus)",
                    "Warnings: \(safetyUsage.avoidNote)"
                ].joined(separator: "\n"),
                accent: peptide.hasSourceBackedSafety ? PB.Semantic.ok : PB.Gold.g500
            ))
        } else {
            sections.append(Section(
                icon: "shield.lefthalf.filled",
                title: "Source Limits",
            body: "No source-backed dosing or safety protocol is shown for this entry. Treat it as a research reference and verify the sources before drawing practical conclusions.",
                accent: PB.Gold.g500
            ))
        }

        sections.append(Section(
            icon: "clock.arrow.circlepath",
            title: "Background",
            body: peptide.history ?? "Background is still being curated. Prioritize evidence score, source trail, and verification status before reading into hype.",
            accent: PB.Text.secondary
        ))

        sections.append(Section(
            icon: "flame.fill",
            title: "Market / Hype Signal",
            body: "\(peptide.popularitySignal). \(PeptideRankingEngine.bestRanking(for: peptide).badge) is this peptide's strongest rank. Hype rank #\(PeptideRankingEngine.hypeRank(for: peptide)). Trend: \(peptide.trendDirection.dossierLabel). \(PeptideRankingEngine.researchNote(for: peptide))",
            accent: PB.Gold.g500
        ))

        sections.append(Section(
            icon: "square.and.pencil",
            title: "What To Track",
            body: trackingGuidance(for: peptide),
            accent: PB.Accent.a300
        ))

        return PeptideDossier(
            summary: "\(peptide.name) is filed as \(peptide.category.displayName.lowercased()) / \(peptide.peptideClass.rawValue.lowercased()) with \(peptide.displaySourceCount) linked sources and a \(peptide.verificationStatus.dossierLabel.lowercased()) review status.",
            sections: sections
        )
    }

    private static func sourceTypeList(_ sources: [PeptideSource]) -> String {
        let labels = sources.map { $0.sourceType.dossierLabel }
        return Array(NSOrderedSet(array: labels)).compactMap { $0 as? String }.joined(separator: ", ")
    }

    private static func sourceDoseLine(for peptide: Peptide, summary: PeptideSafetyUsageSummary) -> String {
        guard let dosage = peptide.dosage else { return summary.doseStatus }
        if let notes = dosage.notes, !notes.isEmpty {
            return "\(dosage.typicalDose). \(notes)"
        }
        return dosage.typicalDose
    }

    private static func trackingGuidance(for peptide: Peptide) -> String {
        switch peptide.category {
        case .weightLoss:
            "Weight trend, appetite, nausea or GI symptoms, hydration, food intake, dose timing, skipped doses, and clinician-directed lab markers when relevant."
        case .recovery, .muscleGrowth:
            "Pain, range of motion, training load, soreness, sleep, injury notes, workout performance, and any injection-site or systemic side effects."
        case .moodAnxiety, .cognitive, .sleep:
            "Mood, anxiety, focus, sleep quality, timing, stimulant use, stress, side effects, and day-to-day context that could explain changes."
        case .skinHair, .antiAging:
            "Photos, irritation, skin texture, hair shedding, topical route notes, timing, and any sensitivity or reaction notes."
        default:
            "Baseline, goal progress, timing, dose notes, side effects, sleep, mood, energy, workout context, and anything unusual."
        }
    }
}

private struct SectionHead: View {
    let idx: String
    let title: String
    var aside: String? = nil

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text(idx).pbMicro(color: PB.Text.quaternary).tracking(1.2)
            Text(title)
                .font(PBType.title2)
                .foregroundColor(PB.Text.primary)
                .tracking(-0.2)
                .fixedSize(horizontal: false, vertical: true)
                .layoutPriority(1)
            Spacer()
            if let aside {
                Text(aside)
                    .pbMicro(color: PB.Text.secondary)
                    .multilineTextAlignment(.trailing)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 118, alignment: .trailing)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private extension DevelopmentStage {
    var dossierLabel: String {
        switch self {
        case .approved: "Approved"
        case .phase3: "Phase 3"
        case .phase2: "Phase 2"
        case .phase1: "Phase 1"
        case .preclinical: "Preclinical"
        case .experimental: "Experimental"
        case .unclear: "Stage unclear"
        }
    }
}

private extension VerificationStatus {
    var dossierLabel: String {
        switch self {
        case .verified: "Verified"
        case .partiallyVerified: "Partially verified"
        case .draft: "Draft watchlist"
        case .blocked: "Blocked caution"
        }
    }
}

private extension SourceType {
    var dossierLabel: String {
        switch self {
        case .clinicalTrials: "ClinicalTrials.gov"
        case .fda: "FDA"
        case .dailyMed: "DailyMed"
        case .pubmed: "PubMed"
        case .sponsor: "Sponsor"
        }
    }
}

private extension TrendDirection {
    var dossierLabel: String {
        switch self {
        case .up: "Rising"
        case .down: "Cooling"
        case .stable: "Stable"
        }
    }
}

private struct BibliographySheet: View {
    let peptide: Peptide
    @Environment(\.dismiss) private var dismiss

    private var sources: [PeptideSource] {
        peptide.displaySources
        .sorted { lhs, rhs in
            (lhs.publishedDate ?? .distantPast) > (rhs.publishedDate ?? .distantPast)
        }
    }

    var body: some View {
        ZStack {
            PB.Surface.bg1.ignoresSafeArea()

            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: PB.Space.s3) {
                        Text("Sources for \(peptide.name)")
                            .font(PBType.sans(22, weight: .semibold))
                            .foregroundColor(PB.Text.primary)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("Primary links and source notes used for this research summary.")
                            .font(PBType.bodySmall)
                            .foregroundColor(PB.Text.secondary)

                        if sources.isEmpty {
                            emptySourceState
                        } else {
                            ForEach(sources, id: \.url) { source in
                                sourceRow(source)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(PB.Space.s4)
                }
                .background(PB.Surface.bg1)
                .navigationTitle("Sources")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Done") { dismiss() }
                            .foregroundColor(PB.Accent.a300)
                    }
                }
            }
            .background(PB.Surface.bg1.ignoresSafeArea())
            .toolbarBackground(PB.Surface.bg1, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }

    private var emptySourceState: some View {
        VStack(alignment: .leading, spacing: PB.Space.s2) {
            Text("Verification pending")
                .font(PBType.title3)
                .foregroundColor(PB.Text.primary)
                Text("This watchlist entry is searchable for discovery, but we have not attached reviewed sources yet.")
                    .font(PBType.bodySmall)
                    .foregroundColor(PB.Text.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(PB.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }

    private func sourceRow(_ source: PeptideSource) -> some View {
        VStack(alignment: .leading, spacing: PB.Space.s2) {
            Text(source.publisher.uppercased())
                .pbMicro(color: PB.Accent.a300)
            Text(source.title)
                .font(PBType.sans(14, weight: .semibold))
                .foregroundColor(PB.Text.primary)
                .fixedSize(horizontal: false, vertical: true)
            if let notes = source.notes {
                Text(notes)
                    .font(PBType.bodySmall)
                    .foregroundColor(PB.Text.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if let url = URL(string: source.url) {
                Link(destination: url) {
                    Text("Open source →").pbMicro(color: PB.Accent.a300)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(PB.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }
}

// MARK: - FlowLayout
// Simple wrapping flex layout for badge rows. iOS 16+ Layout protocol.

private struct DetailFlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowH: CGFloat = 0
        for sv in subviews {
            let s = sv.sizeThatFits(.unspecified)
            if x + s.width > maxWidth, x > 0 {
                x = 0; y += rowH + spacing; rowH = 0
            }
            x += s.width + spacing
            rowH = max(rowH, s.height)
        }
        return CGSize(width: maxWidth.isFinite ? maxWidth : x, height: y + rowH)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x: CGFloat = bounds.minX, y: CGFloat = bounds.minY, rowH: CGFloat = 0
        for sv in subviews {
            let s = sv.sizeThatFits(.unspecified)
            if x + s.width > bounds.maxX, x > bounds.minX {
                x = bounds.minX; y += rowH + spacing; rowH = 0
            }
            sv.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(s))
            x += s.width + spacing
            rowH = max(rowH, s.height)
        }
    }
}

private struct FullPeptideBriefSheet: View {
    let peptide: Peptide
    @Environment(\.dismiss) private var dismiss

    private var dossier: PeptideDossier {
        PeptideDossier.make(for: peptide)
    }

    var body: some View {
        ZStack {
            PB.Surface.bg1.ignoresSafeArea()

            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: PB.Space.s4) {
                        Text(peptide.name)
                            .font(PBType.display)
                            .foregroundColor(.white)
                            .tracking(-0.8)
                        briefSection("Deep dossier", dossier.summary)
                        ForEach(dossier.sections) { section in
                            DossierBriefRow(section: section)
                        }
                        briefSection("Medical note", "Educational reference only. Peptide Bible does not diagnose, treat, prescribe, or recommend protocols. Review decisions with a licensed clinician.")
                    }
                    .padding(PB.Space.s5)
                }
                .background(PB.Surface.bg1)
                .navigationTitle("Detailed Brief")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Done") { dismiss() }
                            .foregroundColor(PB.Accent.a300)
                    }
                }
            }
            .background(PB.Surface.bg1.ignoresSafeArea())
            .toolbarBackground(PB.Surface.bg1, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }

    private func briefSection(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: PB.Space.s2) {
            Text(title.uppercased())
                .font(PBType.mono(14, weight: .heavy))
                .tracking(1.2)
                .foregroundColor(PB.Gold.g500)
            Text(body)
                .font(PBType.body)
                .foregroundColor(PB.Text.primary)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(PB.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.lg)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }
}

private struct DossierBriefRow: View {
    let section: PeptideDossier.Section

    var body: some View {
        HStack(alignment: .top, spacing: PB.Space.s3) {
            Image(systemName: section.icon)
                .font(.system(size: 16, weight: .heavy))
                .foregroundColor(section.accent)
                .frame(width: 38, height: 38)
                .background(Circle().fill(section.accent.opacity(0.14)))

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Text(section.title.uppercased())
                        .font(PBType.mono(14, weight: .heavy))
                        .tracking(0.9)
                        .foregroundColor(section.accent)
                    Rectangle()
                        .fill(section.accent.opacity(0.32))
                        .frame(height: 1)
                }
                Text(section.body)
                    .font(PBType.bodySmall)
                    .foregroundColor(PB.Text.primary.opacity(0.92))
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(PB.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.lg)
                .fill(section.accent.opacity(0.08))
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(section.accent.opacity(0.22), lineWidth: 1))
        )
    }
}

// MARK: - Scroll tracking pref key

private struct ScrollYPrefKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - Category display-name bridge

private extension PeptideCategory {
    var displayName: String {
        rawValue
    }
}
