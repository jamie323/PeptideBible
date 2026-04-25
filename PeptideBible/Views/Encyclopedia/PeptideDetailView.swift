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
    @State private var justAdded = false
    @State private var saved = false
    @State private var scrollY: CGFloat = 0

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
                LockedPeptideView(peptide: peptide) { showPaywall = true }
            }
        }
        .background(PB.Surface.bg1.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showPaywall) { PaywallView() }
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
                heroBlock
                atAGlance
                evidenceCard
                researchDisclaimer
                whatItDoesCard
                if peptide.dosage != nil { dosingCard }
                usageNotesCard
                if peptide.history != nil { backgroundCard }
                if peptide.sideEffects != nil { consideredCard }
                sourcesFooter
                Color.clear.frame(height: 100) // reserve for sticky CTA
            }
            .padding(.horizontal, PB.Space.s4)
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
            }
            navIconButton(systemName: "square.and.arrow.up") {}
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
            Image(systemName: systemName)
                .font(.system(size: 15, weight: .semibold))
                .frame(width: 36, height: 36)
                .background(
                    Circle()
                        .fill(Color.white.opacity(0.04))
                        .overlay(Circle().stroke(PB.Hairline.regular, lineWidth: 1))
                )
        }
        .foregroundColor(PB.Text.secondary)
        .buttonStyle(.plain)
    }

    // MARK: - Hero

    private var heroBlock: some View {
        VStack(alignment: .leading, spacing: PB.Space.s3) {
            Text("\(peptide.category.displayName.uppercased()) · #\(peptide.popularityRank) IN LIBRARY")
                .pbEyebrow()

            Text(peptide.name)
                .font(.system(size: 36, weight: .semibold))
                .tracking(-0.8)
                .foregroundColor(PB.Text.primary)

            Text(peptide.elevatorPitch)
                .font(PBType.body)
                .foregroundColor(PB.Text.secondary)
                .frame(maxWidth: 320, alignment: .leading)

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
            statTile(label: "Rank", value: "#\(peptide.popularityRank)", sub: nil, accent: PB.Text.primary)
            statTile(label: "Trend", value: trendValue, sub: "30d", accent: PB.Accent.a300)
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
                SectionHead(idx: "01", title: "Evidence", aside: vm.lastVerifiedText.map { "Updated \($0)" })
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
                Text("Content is a research reference — not medical advice. Dosing shown reflects published protocols; personal use should be discussed with a licensed clinician.")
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
                SectionHead(idx: "02", title: "What it does")
                Text(peptide.overview)
                    .font(PBType.body)
                    .foregroundColor(PB.Text.secondary)
                    .lineSpacing(3)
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

    // MARK: - Dosing (scalar — titration table requires data model extension)

    @ViewBuilder
    private var dosingCard: some View {
        if let dosage = peptide.dosage {
            PBCard {
                VStack(alignment: .leading, spacing: PB.Space.s3) {
                    SectionHead(idx: "03", title: "Dosing protocol", aside: "Published")
                    dosingRow(label: "Typical dose", value: dosage.typicalDose)
                    dosingRow(label: "Frequency", value: dosage.frequency)
                    dosingRow(label: "Cycle length", value: dosage.cycleLength, isLast: dosage.notes == nil)
                    if let notes = dosage.notes {
                        dosingRow(label: "Notes", value: notes, isLast: true)
                    }
                }
            }
        }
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
                SectionHead(idx: peptide.dosage == nil ? "03" : "04", title: "Usage notes")
                UsageRow(
                    icon: "syringe",
                    title: "Route",
                    value: peptide.administrationRoutes.map(\.rawValue).joined(separator: " · ")
                )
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
                    SectionHead(idx: consideredIdx, title: "Reported considerations")
                    Text(sideEffects)
                        .font(PBType.body)
                        .foregroundColor(PB.Text.secondary)
                        .lineSpacing(3)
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
            Text("View bibliography →").pbMicro(color: PB.Accent.a300)
        }
        .padding(.horizontal, 4)
        .padding(.vertical, PB.Space.s2)
    }

    // MARK: - Sticky CTA bar

    private var ctaBar: some View {
        HStack(spacing: PB.Space.s2) {
            Button { /* navigate to stack — TODO */ } label: {
                Image(systemName: "square.stack.3d.up")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(PB.Text.primary)
                    .frame(width: 48, height: 48)
                    .background(
                        RoundedRectangle(cornerRadius: PB.Radius.md)
                            .fill(Color.white.opacity(0.04))
                            .overlay(
                                RoundedRectangle(cornerRadius: PB.Radius.md)
                                    .stroke(PB.Hairline.stronger, lineWidth: 1)
                            )
                    )
            }
            .buttonStyle(.plain)

            Button { showAddToStack = true } label: {
                Text("Add to my stack")
            }
            .buttonStyle(PBSolidButtonStyle(tone: .accent))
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
                .font(PBType.title3)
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
