import SwiftUI
import SwiftData

// MARK: - PeptideDetailView (redesign v1)
// Implements `design-handoff/.../Phase 2 - Peptide Detail.html` / `PeptideDetail.jsx`.
// Pre-redesign layout preserved in `PeptideDetailView.swift.bak`.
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
    @State private var justAdded = false
    @State private var saved = false
    @State private var scrollY: CGFloat = 0
    @State private var didTrackReviewMoment = false

    init(peptide: Peptide) {
        self.peptide = peptide
        self._vm = State(initialValue: PeptideDetailViewModel(peptide: peptide))
    }

    private var titleVisible: Bool { scrollY > 160 }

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
        .sheet(isPresented: $showPaywall) { PaywallView() }
        .sheet(isPresented: $showBibliography) {
            BibliographySheet(peptide: peptide)
        }
        .sheet(isPresented: $showAddToStack) {
            AddToStackSheet(peptide: peptide) { active in
                let stackCountBefore = (try? modelContext.fetchCount(FetchDescriptor<ActivePeptide>())) ?? 0
                modelContext.insert(active)
                try? modelContext.save()
                justAdded = true
                showAddToStack = false
                if stackCountBefore == 0 {
                    CelebrationManager.shared.trigger(.firstStackAdd)
                }
            }
            .presentationDetents([.medium, .large])
        }
        .onAppear {
            saved = UserDefaults.standard.bool(forKey: savedKey)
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
        ScrollView {
            VStack(spacing: PB.Space.s3) {
                scrollTracker
                navBar
                collectorHeroCard
                quickReadCard
                if peptide.verificationStatus == .draft {
                    watchlistNoticeCard
                } else {
                    if peptide.dosage != nil { dosingCompactCard }
                    safetyCompactCard
                    mechanismCompactCard
                }
                sourcesFooter
                Color.clear.frame(height: 100) // reserve for sticky CTA
            }
            .padding(.horizontal, PB.Space.s4)
            .safeAreaPadding(.top, PB.Space.s2)
        }
        .coordinateSpace(name: "peptideScroll")
        .scrollIndicators(.hidden)
    }

    private var scrollTracker: some View {
        GeometryReader { geo in
            Color.clear.preference(
                key: ScrollYPrefKey.self,
                value: -geo.frame(in: .named("peptideScroll")).minY
            )
        }
        .frame(height: 0)
        .onPreferenceChange(ScrollYPrefKey.self) { scrollY = $0 }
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
                UserDefaults.standard.set(saved, forKey: savedKey)
            }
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

    private var savedKey: String {
        "savedPeptide.\(peptide.id.uuidString)"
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

            HStack(alignment: .center, spacing: PB.Space.s4) {
                peptideArtPanel
                VStack(alignment: .leading, spacing: PB.Space.s2) {
                    Text(peptide.category.displayName.uppercased())
                        .font(PBType.mono(10, weight: .heavy))
                        .tracking(1.4)
                        .foregroundColor(peptide.pbRarity.color)

                    Text(peptide.name)
                        .font(PBType.sans(34, weight: .heavy))
                        .tracking(-1.1)
                        .foregroundColor(PB.Text.primary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.75)

                    Text(cardTagline)
                        .font(PBType.bodySmall)
                        .foregroundColor(PB.Text.secondary)
                        .lineLimit(4)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            HStack(spacing: 7) {
                cardStat("Evidence", value: peptide.verificationStatus == .draft ? "?" : "\(peptide.evidenceScore)", color: peptide.pbRarity.color)
                cardStat("Attention", value: "\(peptide.pbHypeScore)", color: PB.Gold.g500)
                cardStat("Sources", value: "\(peptide.sourcePacket.count)", color: PB.Accent.a300)
            }

            DetailFlowLayout(spacing: 7) {
                ForEach(Array(primaryBadges.prefix(3)), id: \.self) { badge in
                    heroChip(badge, color: badge == "FDA" ? PB.Semantic.ok : peptide.pbRarity.color)
                }
            }
        }
        .padding(PB.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            peptide.pbRarity.color.opacity(0.26),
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
                        .stroke(peptide.pbRarity.color.opacity(0.52), lineWidth: 1.6)
                )
                .shadow(color: peptide.pbRarity.color.opacity(0.24), radius: 28, y: 10)
        )
    }

    private var peptideArtPanel: some View {
        ZStack {
            RoundedRectangle(cornerRadius: PB.Radius.lg, style: .continuous)
                .fill(
                    RadialGradient(
                        colors: [
                            peptide.pbRarity.color.opacity(0.36),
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
            PeptideOrb(peptide: peptide, size: 104)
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
        .frame(width: 142, height: 156)
    }

    private var holoFoil: some View {
        LinearGradient(
            colors: [
                .clear,
                Color.white.opacity(peptide.pbRarity == .legendary || peptide.pbRarity == .rare ? 0.16 : 0.05),
                peptide.pbRarity.color.opacity(0.10),
                .clear
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var cardTagline: String {
        if peptide.verificationStatus == .draft { return "Watchlist signal. Verify first." }
        if peptide.developmentStage == .approved { return "Approved profile. Sources linked." }
        return peptide.elevatorPitch
    }

    private var primaryBadges: [String] {
        var badges = peptide.benefits.map(compactBenefit)
        if peptide.developmentStage == .approved { badges.insert("FDA", at: 0) }
        if peptide.verificationStatus == .verified { badges.append("Verified") }
        return Array(NSOrderedSet(array: badges).compactMap { $0 as? String })
    }

    private func compactBenefit(_ text: String) -> String {
        let lower = text.lowercased()
        if lower.contains("weight") || lower.contains("fat") { return "Weight" }
        if lower.contains("diabetes") { return "Type 2 diabetes" }
        if lower.contains("clinical") || lower.contains("trial") { return "Trials" }
        if lower.contains("repair") { return "Repair" }
        if lower.contains("recovery") { return "Recovery" }
        if lower.contains("sleep") { return "Sleep" }
        if lower.contains("cognitive") || lower.contains("neuro") { return "Brain" }
        if lower.contains("longevity") || lower.contains("aging") { return "Longevity" }
        if lower.contains("experimental") { return "Experimental" }
        let words = text
            .replacingOccurrences(of: " interest", with: "")
            .replacingOccurrences(of: " use", with: "")
            .split(separator: " ")
            .prefix(2)
        return words.joined(separator: " ")
    }

    private func heroChip(_ text: String, color: Color) -> some View {
        Text(text)
            .font(PBType.sans(13, weight: .heavy))
            .foregroundColor(text == "FDA" ? PB.Surface.bg0 : PB.Text.primary)
            .padding(.horizontal, 12)
            .frame(height: 34)
            .background(
                Capsule()
                    .fill(text == "FDA" ? color : color.opacity(0.14))
                    .overlay(Capsule().stroke(color.opacity(0.45), lineWidth: 1))
            )
    }

    private func cardStat(_ label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(PBType.sans(10, weight: .heavy))
                .foregroundColor(PB.Text.tertiary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(value)
                .font(PBType.mono(20, weight: .heavy))
                .foregroundColor(PB.Text.primary)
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
    }

    private var quickReadCard: some View {
        PBCard {
            VStack(alignment: .leading, spacing: PB.Space.s3) {
                SectionHead(idx: "01", title: "Quick Read", aside: peptide.pbRarity.rawValue)
                VStack(spacing: 8) {
                    quickRow(icon: "shield.lefthalf.filled", title: "Evidence", value: evidenceShort)
                    quickRow(icon: "flame.fill", title: "Attention", value: "#\(peptide.popularityRank) in library")
                    quickRow(icon: "doc.text.magnifyingglass", title: "Sources", value: "\(peptide.sourcePacket.count) linked")
                }
            }
        }
    }

    private var evidenceShort: String {
        if peptide.verificationStatus == .draft { return "Watchlist only" }
        return "\(peptide.evidenceScore)/100 · \(compactBand)"
    }

    private func quickRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: PB.Space.s3) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .heavy))
                .foregroundColor(peptide.pbRarity.color)
                .frame(width: 32, height: 32)
                .background(Circle().fill(peptide.pbRarity.color.opacity(0.13)))
            Text(title)
                .font(PBType.label)
                .foregroundColor(PB.Text.secondary)
            Spacer()
            Text(value)
                .font(PBType.label)
                .foregroundColor(PB.Text.primary)
                .lineLimit(2)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 3)
    }

    @ViewBuilder
    private var dosingCompactCard: some View {
        if let dosage = peptide.dosage {
            PBCard {
                VStack(alignment: .leading, spacing: PB.Space.s3) {
                    SectionHead(idx: "02", title: "Dose Context", aside: sourceBackedDoseAside)
                    HStack(spacing: 8) {
                        doseChip("Range", dosage.typicalDose, color: PB.Gold.g500)
                        doseChip("Cadence", dosage.frequency, color: PB.Accent.a300)
                    }
                    if let notes = dosage.notes {
                        Text(notes)
                            .font(PBType.bodySmall)
                            .foregroundColor(PB.Text.secondary)
                            .lineLimit(2)
                    }
                    Text("Educational source context, not personal medical advice.")
                        .font(PBType.mono(10, weight: .semibold))
                        .tracking(0.7)
                        .foregroundColor(PB.Semantic.warn)
                }
            }
        }
    }

    private func doseChip(_ label: String, _ value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(PBType.mono(9, weight: .heavy))
                .tracking(0.8)
                .foregroundColor(color)
            Text(value)
                .font(PBType.title3)
                .foregroundColor(PB.Text.primary)
                .lineLimit(2)
                .minimumScaleFactor(0.78)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(PB.Space.s3)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(color.opacity(0.09))
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(color.opacity(0.25), lineWidth: 1))
        )
    }

    private var safetyCompactCard: some View {
        PBCard {
            VStack(alignment: .leading, spacing: PB.Space.s3) {
                SectionHead(idx: peptide.dosage == nil ? "02" : "03", title: "Safety")
                Text(peptide.sideEffects ?? "No safety notes are shown until a reviewed source packet is attached.")
                    .font(PBType.body)
                    .foregroundColor(PB.Text.secondary)
                    .lineLimit(3)
                    .lineSpacing(2)
            }
        }
    }

    private var mechanismCompactCard: some View {
        PBCard {
            VStack(alignment: .leading, spacing: PB.Space.s3) {
                SectionHead(idx: peptide.dosage == nil ? "03" : "04", title: "Mechanism")
                if !peptide.administrationRoutes.isEmpty {
                    quickRow(icon: "point.3.connected.trianglepath.dotted", title: "Administration", value: peptide.administrationRoutes.map(\.displayName).joined(separator: " · "))
                }
                quickRow(icon: "chart.line.uptrend.xyaxis", title: "Stage", value: vm.developmentStageText)
            }
        }
    }

    private var heroBlock: some View {
        VStack(alignment: .leading, spacing: PB.Space.s3) {
            Text("\(peptide.category.displayName.uppercased()) · #\(peptide.popularityRank) IN LIBRARY")
                .pbEyebrow()

            Text(peptide.name)
                .font(PBType.display)
                .tracking(-1.0)
                .foregroundColor(PB.Text.primary)

            Text(peptide.elevatorPitch)
                .font(PBType.body)
                .foregroundColor(PB.Text.secondary)
                .frame(maxWidth: 320, alignment: .leading)
                .lineLimit(2)

            DetailFlowLayout(spacing: 6) {
                if vm.verificationBadgeText == "Verified" {
                    PBBadge(text: "Verified", style: .ok, icon: "checkmark")
                }
                ForEach(peptide.benefits.prefix(3), id: \.self) { benefit in
                    PBBadge(text: benefit, style: .blue)
                }
                if case .approvedHumanUse = peptide.evidenceBand {
                    PBBadge(text: "FDA approved", style: .ok, icon: "checkmark.seal")
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, PB.Space.s4)
    }

    // MARK: - At-a-glance stats

    private var atAGlance: some View {
        HStack(spacing: PB.Space.s2) {
            statTile(label: "Evidence", value: "\(peptide.evidenceScore)", sub: "/100", accent: PB.Semantic.ok)
            statTile(label: "Popularity", value: "#\(peptide.popularityRank)", sub: nil, accent: PB.Text.primary)
            statTile(label: "Stage", value: compactStage, sub: nil, accent: PB.Accent.a300)
        }
    }

    private var trendValue: String {
        switch peptide.trendDirection {
        case .up: return "↑"
        case .down: return "↓"
        case .stable: return "→"
        }
    }

    private func statTile(label: String, value: String, sub: String?, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).pbMicro().tracking(1.4)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(PBType.mono(18, weight: .semibold))
                    .foregroundColor(accent)
                if let sub {
                    Text(sub).font(PBType.mono(10)).foregroundColor(PB.Text.tertiary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(Color.white.opacity(0.02))
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.md)
                        .stroke(PB.Hairline.regular, lineWidth: 1)
                )
        )
    }

    // MARK: - Evidence card

    private var evidenceCard: some View {
        PBCard {
            VStack(alignment: .leading, spacing: PB.Space.s3) {
                SectionHead(idx: "01", title: "Evidence Score", aside: vm.lastVerifiedText.map { "Updated \($0)" })
                PBEvidenceMeterV1(score: peptide.evidenceScore)
                HStack(spacing: PB.Space.s2) {
                    DetailMiniStat(label: "Sources", value: "\(peptide.sourcePacket.count)")
                    DetailMiniStat(label: "Band", value: compactBand)
                    DetailMiniStat(label: "Stage", value: compactStage)
                }
                .padding(.top, PB.Space.s2)
                if !vm.sourceSummary.isEmpty {
                    Text(vm.sourceSummary)
                        .font(PBType.bodySmall)
                        .foregroundColor(PB.Text.secondary)
                        .lineSpacing(2)
                        .lineLimit(2)
                }
            }
        }
    }

    private var compactBand: String {
        switch peptide.evidenceBand {
        case .approvedHumanUse: "Approved"
        case .lateStageClinical: "Late"
        case .midStageClinical: "Mid"
        case .earlyStageClinical: "Early"
        case .preclinical: "Preclin"
        case .unclear: "—"
        }
    }

    private var compactStage: String {
        switch peptide.developmentStage {
        case .approved: "Approved"
        case .phase3: "Phase 3"
        case .phase2: "Phase 2"
        case .phase1: "Phase 1"
        case .preclinical: "Preclin"
        case .experimental: "Exp"
        case .unclear: "—"
        }
    }

    // MARK: - Research disclaimer (warn callout)

    private var researchDisclaimer: some View {
        HStack(alignment: .top, spacing: PB.Space.s3) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(PB.Semantic.warn)
                .padding(.top, 1)
            VStack(alignment: .leading, spacing: 4) {
                Text("Research summary · educational use").pbMicro(color: PB.Semantic.warn).tracking(1.4)
                Text("Research reference only. Dosing reflects linked source context, not personal medical advice.")
                    .font(PBType.bodySmall)
                    .foregroundColor(PB.Text.secondary)
                    .lineSpacing(2)
            }
        }
        .padding(PB.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.lg)
                .fill(PB.Semantic.warnBg)
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.lg)
                        .stroke(PB.Semantic.warn.opacity(0.28), lineWidth: 1)
                )
        )
    }

    // MARK: - What it does

    private var whatItDoesCard: some View {
        PBCard {
            VStack(alignment: .leading, spacing: PB.Space.s3) {
                    SectionHead(idx: "02", title: "Overview")
                Text(peptide.overview)
                    .font(PBType.body)
                    .foregroundColor(PB.Text.secondary)
                    .lineSpacing(3)
                    .lineLimit(4)
                if !peptide.benefits.isEmpty {
                    DetailFlowLayout(spacing: 6) {
                        ForEach(peptide.benefits, id: \.self) { b in
                            PBBadge(text: b, style: .neutral)
                        }
                    }
                }
            }
        }
    }

    private var watchlistNoticeCard: some View {
        PBCard {
            VStack(alignment: .leading, spacing: PB.Space.s3) {
                SectionHead(idx: "02", title: "Watchlist status", aside: "Verification pending")
                Text("Discovery/watchlist entry. Dose, route, and safety guidance stay hidden until a reviewed source packet is attached.")
                    .font(PBType.body)
                    .foregroundColor(PB.Text.secondary)
                    .lineSpacing(3)
                Text("Lead to investigate, not evidence of efficacy or availability.")
                    .font(PBType.bodySmall)
                    .foregroundColor(PB.Semantic.warn)
            }
        }
    }

    // MARK: - Dosing (scalar — titration table requires data model extension)

    @ViewBuilder
    private var dosingCard: some View {
        if let dosage = peptide.dosage {
            PBCard {
                VStack(alignment: .leading, spacing: PB.Space.s3) {
                    SectionHead(idx: "03", title: "Published dose context", aside: sourceBackedDoseAside)
                    dosingRow(label: "Reported range", value: dosage.typicalDose)
                    dosingRow(label: "Frequency", value: dosage.frequency)
                    dosingRow(label: "Cycle length", value: dosage.cycleLength, isLast: dosage.notes == nil)
                    if let notes = dosage.notes {
                        dosingRow(label: "Notes", value: notes, isLast: true)
                    }
                }
            }
        }
    }

    private var sourceBackedDoseAside: String {
        peptide.dosageSources.isEmpty ? "Unverified" : "Source linked"
    }

    private func dosingRow(label: String, value: String, isLast: Bool = false) -> some View {
        HStack(alignment: .top) {
            Text(label).pbMicro().tracking(1.4).frame(width: 96, alignment: .leading)
            Text(value)
                .font(PBType.body)
                .foregroundColor(PB.Text.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 9)
        .overlay(alignment: .bottom) {
            if !isLast {
                Rectangle().fill(PB.Hairline.regular).frame(height: 1)
            }
        }
    }

    // MARK: - Usage notes

    private var usageNotesCard: some View {
        PBCard {
            VStack(alignment: .leading, spacing: PB.Space.s3) {
                    SectionHead(idx: peptide.dosage == nil ? "03" : "04", title: "Mechanism")
                if !peptide.administrationRoutes.isEmpty {
                    UsageRow(
                        icon: "syringe",
                        title: "Route",
                        value: peptide.administrationRoutes.map(\.rawValue).joined(separator: " · ")
                    )
                }
                if let dosage = peptide.dosage {
                    UsageRow(icon: "clock", title: "Cadence", value: dosage.frequency)
                }
                UsageRow(
                    icon: "stethoscope",
                    title: "Stage",
                    value: vm.developmentStageText,
                    isLast: true
                )
            }
        }
    }

    // MARK: - Background (history as paragraph — structured timeline parsing TODO)

    @ViewBuilder
    private var backgroundCard: some View {
        if let history = peptide.history {
            PBCard {
                VStack(alignment: .leading, spacing: PB.Space.s3) {
                    SectionHead(idx: backgroundIdx, title: "Background")
                    Text(history)
                        .font(PBType.body)
                        .foregroundColor(PB.Text.secondary)
                        .lineSpacing(3)
                        .lineLimit(5)
                }
            }
        }
    }

    private var backgroundIdx: String {
        var n = 3
        if peptide.dosage != nil { n += 1 }
        n += 1 // usage notes
        return String(format: "%02d", n)
    }

    // MARK: - Reported considerations

    @ViewBuilder
    private var consideredCard: some View {
        if let sideEffects = peptide.sideEffects {
            PBCard {
                VStack(alignment: .leading, spacing: PB.Space.s3) {
                    SectionHead(idx: consideredIdx, title: "Safety / Notes")
                    Text(sideEffects)
                        .font(PBType.body)
                        .foregroundColor(PB.Text.secondary)
                        .lineSpacing(3)
                        .lineLimit(5)
                }
            }
        }
    }

    private var consideredIdx: String {
        var n = 3
        if peptide.dosage != nil { n += 1 }
        n += 1 // usage notes
        if peptide.history != nil { n += 1 }
        return String(format: "%02d", n)
    }

    // MARK: - Sources footer

    private var sourcesFooter: some View {
        HStack {
            Text("\(peptide.sourcePacket.count) sources · \(vm.sourceSummary.isEmpty ? "library" : vm.sourceSummary)")
                .pbMicro()
                .lineLimit(1)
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
            if peptide.verificationStatus == .draft {
                Button { showBibliography = true } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "doc.text.magnifyingglass")
                        Text("Check Sources")
                    }
                }
                .buttonStyle(PBOutlineButtonStyle())
            } else {
                Button { showAddToStack = true } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "plus")
                        Text("Add to My Peptides")
                    }
                }
                .buttonStyle(PBSolidButtonStyle(tone: .accent))
            }
        }
    }
}

// MARK: - Sub-views

private struct SectionHead: View {
    let idx: String
    let title: String
    var aside: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(idx).pbMicro(color: PB.Text.quaternary).tracking(1.2)
            Text(title)
                .font(PBType.title2)
                .foregroundColor(PB.Text.primary)
                .tracking(-0.2)
            Spacer()
            if let aside { Text(aside).pbMicro() }
        }
    }
}

private struct DetailMiniStat: View {
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).pbMicro().tracking(1.4)
            Text(value)
                .font(PBType.mono(15, weight: .semibold))
                .foregroundColor(PB.Text.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct UsageRow: View {
    let icon: String
    let title: String
    let value: String
    var isLast: Bool = false

    var body: some View {
        HStack(alignment: .center, spacing: PB.Space.s3) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(PB.Accent.a300)
                .frame(width: 24)
            Text(title).pbMicro().tracking(1.4).frame(width: 88, alignment: .leading)
            Text(value)
                .font(PBType.body)
                .foregroundColor(PB.Text.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 10)
        .overlay(alignment: .bottom) {
            if !isLast {
                Rectangle().fill(PB.Hairline.regular).frame(height: 1)
            }
        }
    }
}

private struct BibliographySheet: View {
    let peptide: Peptide
    @Environment(\.dismiss) private var dismiss

    private var sources: [PeptideSource] {
        Array(
            Set(peptide.sourcePacket + peptide.dosageSources + peptide.safetySources + peptide.historySources)
        )
        .sorted { lhs, rhs in
            (lhs.publishedDate ?? .distantPast) > (rhs.publishedDate ?? .distantPast)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PB.Space.s3) {
                    Text("Sources for \(peptide.name)")
                        .font(PBType.sans(22, weight: .semibold))
                        .foregroundColor(PB.Text.primary)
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
                .padding(PB.Space.s4)
            }
            .background(PB.Surface.bg1.ignoresSafeArea())
            .navigationTitle("Sources")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(PB.Accent.a300)
                }
            }
        }
    }

    private var emptySourceState: some View {
        VStack(alignment: .leading, spacing: PB.Space.s2) {
            Text("Verification pending")
                .font(PBType.title3)
                .foregroundColor(PB.Text.primary)
            Text("This watchlist entry is searchable for discovery, but we have not attached a reviewed source packet yet.")
                .font(PBType.bodySmall)
                .foregroundColor(PB.Text.secondary)
        }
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
            if let notes = source.notes {
                Text(notes)
                    .font(PBType.bodySmall)
                    .foregroundColor(PB.Text.secondary)
                    .lineLimit(3)
            }
            if let url = URL(string: source.url) {
                Link(destination: url) {
                    Text("Open source →").pbMicro(color: PB.Accent.a300)
                }
            }
        }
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
        "\(self)".split(separator: "_")
            .map { $0.capitalized }
            .joined(separator: " ")
    }
}
