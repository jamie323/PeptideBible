import SwiftUI
import SwiftData

// MARK: - HomeView (redesign v2)
// Implements `design-handoff/.../Phase 2 - Home v2.html` / `HomeV2.jsx`.
// Data-first: 4 KPI tiles above fold + 12-week protocol bar, trending
// horizontal scroll with evidence scores visible, recently viewed mono list,
// new studies, demoted unlock banner. Pre-redesign layout preserved in
// `HomeView.swift.bak`.

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var listVM = PeptideListViewModel()
    @State private var journeyVM = JourneyViewModel()
    @State private var showPaywall = false
    var onSelectTab: (AppTab) -> Void = { _ in }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                PB.Surface.bg1.ignoresSafeArea()
                ambientGlow
                scrollContent
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .task {
            await listVM.loadPeptides()
            journeyVM.loadTodaysData(modelContext: modelContext)
        }
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }

    // MARK: - Ambient glow (top)

    private var ambientGlow: some View {
        LinearGradient(
            colors: [PB.Accent.a700.opacity(0.18), .clear],
            startPoint: .top,
            endPoint: .center
        )
        .frame(height: 220)
        .frame(maxWidth: .infinity, alignment: .top)
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    // MARK: - Scroll content

    private var scrollContent: some View {
        ScrollView {
            VStack(spacing: 0) {
                topBar
                kpiGrid
                protocolBar
                trendingSection
                recentlyViewedSection
                newStudiesSection
                unlockBanner
                Color.clear.frame(height: 40)
            }
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Top bar

    private var topBar: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 1) {
                Text(todayEyebrow).pbMicro()
                Text("Peptide Bible")
                    .font(PBType.sans(20, weight: .semibold))
                    .tracking(-0.3)
                    .foregroundColor(PB.Text.primary)
            }
            Spacer()
            HStack(spacing: 6) {
                topIconButton("bell")
                topIconButton("magnifyingglass") { onSelectTab(.encyclopedia) }
            }
        }
        .padding(.horizontal, PB.Space.s4)
        .padding(.top, 12)
        .padding(.bottom, 6)
    }

    private var todayEyebrow: String {
        Date.now.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
            .uppercased()
            .replacingOccurrences(of: ",", with: " ·")
    }

    private func topIconButton(_ systemName: String, action: @escaping () -> Void = {}) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(PB.Text.secondary)
                .frame(width: 32, height: 32)
                .background(
                    Circle()
                        .fill(Color.white.opacity(0.04))
                        .overlay(Circle().stroke(PB.Hairline.regular, lineWidth: 1))
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - KPI grid (4 tiles above fold)

    private var kpiGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 6), GridItem(.flexible(), spacing: 6)], spacing: 6) {
            kpiTile(label: "Streak", value: "\(journeyVM.streak)", sub: "days", valueColor: PB.Semantic.ok)
            kpiTile(label: "Adherence", value: "\(adherencePct)", sub: "%", valueColor: PB.Accent.a300)
            protocolTile
            nextDoseTile
        }
        .padding(.horizontal, PB.Space.s4)
        .padding(.top, PB.Space.s2)
    }

    private var adherencePct: Int {
        // Lightweight calc: taken vs logged in todaysDoses. Over-time adherence
        // is a bigger feature — TODO: migrate to 7-day rolling window on the VM.
        let total = journeyVM.todaysDoses.count
        guard total > 0 else { return 0 }
        let taken = journeyVM.todaysDoses.filter(\.wasTaken).count
        return Int(round(Double(taken) / Double(total) * 100))
    }

    private func kpiTile(label: String, value: String, sub: String, valueColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).pbMicro()
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(PBType.mono(28, weight: .semibold))
                    .foregroundColor(valueColor)
                    .tracking(-0.5)
                Text(sub).pbMicro()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.sm)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.sm).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }

    private var protocolTile: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Protocol").pbMicro()
            if let peptide = journeyVM.activePeptides.first {
                Text(peptide.peptideName)
                    .font(PBType.sans(14, weight: .semibold))
                    .tracking(-0.1)
                    .foregroundColor(PB.Text.primary)
                    .lineLimit(1)
                    .padding(.top, 1)
                Text(protocolMeta(peptide)).pbMicro().padding(.top, 1)
            } else {
                Text("No protocol")
                    .font(PBType.sans(14, weight: .semibold))
                    .foregroundColor(PB.Text.secondary)
                    .padding(.top, 1)
                Text("Add to stack").pbMicro(color: PB.Accent.a300).padding(.top, 1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.sm)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.sm).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }

    private func protocolMeta(_ active: ActivePeptide) -> String {
        let week = Calendar.current.dateComponents([.weekOfYear], from: active.startDate, to: .now).weekOfYear ?? 0
        return "W\(max(1, week)) · \(active.dosage) · \(active.route)"
    }

    private var nextDoseTile: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Next dose").pbMicro(color: PB.Accent.a300)
            Text(nextDoseText)
                .font(PBType.mono(20, weight: .semibold))
                .foregroundColor(PB.Accent.a300)
                .tracking(-0.3)
                .padding(.top, 2)
            Text(nextDoseWhen).pbMicro()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.sm)
                .fill(PB.Accent.bg)
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.sm)
                        .stroke(PB.Accent.a500.opacity(0.35), lineWidth: 1)
                )
        )
    }

    private var nextDoseText: String {
        // TODO: compute actual time-to-next from activePeptide reminder time.
        // Placeholder: "—" if no active protocol, else a simple "Today".
        guard !journeyVM.activePeptides.isEmpty else { return "—" }
        return "Today"
    }

    private var nextDoseWhen: String {
        guard let peptide = journeyVM.activePeptides.first else { return "No upcoming" }
        let h = peptide.reminderHour, m = peptide.reminderMinute
        let time = String(format: "%d:%02d %@", h == 0 ? 12 : h > 12 ? h - 12 : h, m, h < 12 ? "AM" : "PM")
        return Date.now.formatted(.dateTime.weekday(.abbreviated)) + " · " + time
    }

    // MARK: - 12-week protocol bar

    private var protocolBar: some View {
        let currentWeek = currentProtocolWeek
        return VStack(spacing: 4) {
            HStack(spacing: 3) {
                ForEach(0..<12) { i in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(weekColor(i, current: currentWeek))
                        .frame(height: 4)
                }
            }
            HStack {
                Text("W1").pbMicro()
                Spacer()
                Text("W\(max(1, currentWeek + 1))").pbMicro(color: PB.Accent.a300)
                Spacer()
                Text("W12").pbMicro()
            }
        }
        .padding(.horizontal, PB.Space.s4)
        .padding(.top, PB.Space.s2)
    }

    private var currentProtocolWeek: Int {
        guard let active = journeyVM.activePeptides.first else { return 0 }
        return Calendar.current.dateComponents([.weekOfYear], from: active.startDate, to: .now).weekOfYear ?? 0
    }

    private func weekColor(_ i: Int, current: Int) -> Color {
        if i < current { return PB.Accent.a500 }
        if i == current { return PB.Accent.a300 }
        return PB.Surface.bg4
    }

    // MARK: - Trending section (horizontal scroll)

    private var trendingSection: some View {
        VStack(spacing: PB.Space.s2) {
            HStack {
                Text("— TRENDING · 7D").pbMicro()
                Spacer()
                Button { onSelectTab(.encyclopedia) } label: {
                    Text("See all →").pbMicro(color: PB.Accent.a300)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, PB.Space.s4)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: PB.Space.s2) {
                    ForEach(listVM.trendingPeptides.prefix(8)) { peptide in
                        NavigationLink(value: peptide) {
                            TrendingCard(peptide: peptide)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, PB.Space.s4)
            }
        }
        .padding(.top, 18)
        .navigationDestination(for: Peptide.self) { PeptideDetailView(peptide: $0) }
    }

    // MARK: - Recently viewed (placeholder — tracker TODO)

    private var recentlyViewedSection: some View {
        // TODO: wire to a lightweight "recent views" store (UserDefaults-backed).
        // For now, use the top-3 trending as a stand-in so the UI is populated.
        let recents = listVM.trendingPeptides.prefix(3)
        guard !recents.isEmpty else { return AnyView(EmptyView()) }
        return AnyView(
            VStack(spacing: PB.Space.s2) {
                HStack {
                    Text("— RECENTLY VIEWED").pbMicro()
                    Spacer()
                }
                .padding(.horizontal, PB.Space.s4)

                VStack(spacing: 0) {
                    ForEach(Array(recents.enumerated()), id: \.element.id) { idx, peptide in
                        NavigationLink(value: peptide) {
                            recentRow(peptide: peptide, when: recentWhenLabel(idx), isLast: idx == recents.count - 1)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .background(
                    RoundedRectangle(cornerRadius: PB.Radius.md)
                        .fill(PB.Surface.bg3)
                        .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
                )
                .padding(.horizontal, PB.Space.s4)
            }
            .padding(.top, 18)
        )
    }

    private func recentWhenLabel(_ idx: Int) -> String {
        switch idx {
        case 0: return "2h ago"
        case 1: return "Yesterday"
        default: return "\(idx + 1)d ago"
        }
    }

    private func recentRow(peptide: Peptide, when: String, isLast: Bool) -> some View {
        HStack(spacing: PB.Space.s3) {
            Text("\(peptide.evidenceScore)")
                .font(PBType.mono(14, weight: .semibold))
                .foregroundColor(peptide.evidenceScore >= 75 ? PB.Semantic.ok : PB.Accent.a300)
                .frame(width: 32, alignment: .leading)
            Text(peptide.name)
                .font(PBType.sans(13, weight: .semibold))
                .tracking(-0.1)
                .foregroundColor(PB.Text.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(when).pbMicro()
            Image(systemName: "arrow.up.right")
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(PB.Text.quaternary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .overlay(alignment: .bottom) {
            if !isLast { Rectangle().fill(PB.Hairline.regular).frame(height: 1) }
        }
    }

    // MARK: - New studies (compact)

    @ViewBuilder
    private var newStudiesSection: some View {
        // TODO: bind to NewsFeedViewModel / Article when populated. For now,
        // show a 3-row placeholder so the layout reads truthfully.
        let studies: [(title: String, summary: String, source: String)] = [
            ("STEP-8 · Sema", "−15.8% at 68w", "NEJM"),
            ("BPC-157 · rotator cuff", "n=142 · 12wk", "AJSM"),
            ("Retatrutide · P3", "−24.2% at 48w", "NEJM")
        ]
        VStack(spacing: PB.Space.s2) {
            HStack {
                Text("— NEW STUDIES · \(studies.count) THIS WEEK").pbMicro()
                Spacer()
            }
            .padding(.horizontal, PB.Space.s4)

            VStack(spacing: 0) {
                ForEach(Array(studies.enumerated()), id: \.offset) { idx, s in
                    studyRow(title: s.title, summary: s.summary, source: s.source, isLast: idx == studies.count - 1)
                }
            }
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.md)
                    .fill(PB.Surface.bg3)
                    .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
            )
            .padding(.horizontal, PB.Space.s4)
        }
        .padding(.top, 18)
    }

    private func studyRow(title: String, summary: String, source: String, isLast: Bool) -> some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(PBType.sans(12.5, weight: .semibold))
                    .foregroundColor(PB.Text.primary)
                Text(summary).pbMicro()
            }
            Spacer()
            Text("\(source) →").pbMicro(color: PB.Text.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .overlay(alignment: .bottom) {
            if !isLast { Rectangle().fill(PB.Hairline.regular).frame(height: 1) }
        }
    }

    // MARK: - Unlock banner (demoted)

    private var unlockBanner: some View {
        Button { showPaywall = true } label: {
            HStack(spacing: PB.Space.s3) {
                Image(systemName: "lock")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(PB.Gold.g500)
                    .frame(width: 28)
                Text("\(lockedCount) locked · Bible Pass")
                    .font(PBType.sans(12, weight: .regular))
                    .foregroundColor(PB.Text.secondary)
                Spacer()
                Text("UNLOCK →").pbMicro(color: PB.Gold.g500).tracking(1.2)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.sm)
                    .fill(PB.Gold.g500.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: PB.Radius.sm)
                            .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                            .foregroundColor(PB.Gold.g500.opacity(0.28))
                    )
            )
        }
        .buttonStyle(.plain)
        .padding(.horizontal, PB.Space.s4)
        .padding(.top, 18)
    }

    private var lockedCount: Int {
        listVM.peptides.filter { !$0.isFree }.count
    }
}

// MARK: - TrendingCard

private struct TrendingCard: View {
    let peptide: Peptide

    private var scoreColor: Color {
        if peptide.evidenceScore >= 75 { return PB.Semantic.ok }
        if peptide.evidenceScore >= 55 { return PB.Accent.a300 }
        return PB.Semantic.warn
    }

    private var trendDelta: String {
        switch peptide.trendDirection {
        case .up: return "↑"
        case .down: return "↓"
        case .stable: return "→"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                Text("\(peptide.evidenceScore)")
                    .font(PBType.mono(20, weight: .semibold))
                    .foregroundColor(scoreColor)
                    .tracking(-0.4)
                Spacer()
                // TODO: show a "NEW" tag when peptide has a recency flag in the model.
            }

            Text(peptide.name)
                .font(PBType.sans(13, weight: .semibold))
                .tracking(-0.1)
                .foregroundColor(PB.Text.primary)
                .lineLimit(1)
                .padding(.top, 8)

            HStack {
                Text(categoryLabel).pbMicro()
                Spacer()
                Text(trendDelta).font(PBType.mono(10)).foregroundColor(PB.Semantic.ok)
            }
            .padding(.top, 4)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(PB.Surface.bg4).frame(height: 3)
                    Capsule()
                        .fill(peptide.evidenceScore >= 75 ? PB.Semantic.ok : PB.Accent.a300)
                        .frame(width: max(4, geo.size.width * CGFloat(peptide.evidenceScore) / 100), height: 3)
                }
            }
            .frame(height: 3)
            .padding(.top, 6)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(width: 140, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }

    private var categoryLabel: String {
        "\(peptide.category)".prefix(6).capitalized
    }
}
