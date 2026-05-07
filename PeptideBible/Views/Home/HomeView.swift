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
    @Query(sort: \UserProfile.createdAt, order: .reverse) private var profiles: [UserProfile]
    @State private var listVM = PeptideListViewModel()
    @State private var journeyVM = JourneyViewModel()
    @State private var showPaywall = false
    @State private var showSettings = false
    var onSelectTab: (AppTab) -> Void = { _ in }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                PB.Surface.bg1.ignoresSafeArea()
                ambientGlow
                scrollContent
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Peptide.self) { PeptideDetailView(peptide: $0) }
        }
        .task {
            await listVM.loadPeptides()
            journeyVM.loadTodaysData(modelContext: modelContext)
        }
        .sheet(isPresented: $showPaywall) { PaywallView() }
        .sheet(isPresented: $showSettings) { SettingsView() }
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
                discoveryHero
                primaryActionGrid
                trendingSection
                newStudiesSection
                unlockBanner
                Color.clear.frame(height: 150)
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
                    .font(PBType.title2)
                    .tracking(-0.5)
                    .foregroundColor(PB.Text.primary)
            }
            Spacer()
            HStack(spacing: 6) {
                topIconButton("magnifyingglass") { onSelectTab(.encyclopedia) }
                topIconButton("gearshape") { showSettings = true }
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

    private func topIconButton(_ systemName: String, action: @escaping () -> Void) -> some View {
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

    private var discoveryHero: some View {
        VStack(alignment: .leading, spacing: PB.Space.s3) {
            HStack {
                Text("— PEPTIDEX · INTELLIGENCE MAP").pbMicro(color: PB.Gold.g500)
                Spacer()
                Text("\(catalogCount) CARDS").pbMicro(color: PB.Text.secondary)
            }

            Text(homeHeroTitle)
                .font(PBType.display)
                .tracking(-1.1)
                .foregroundColor(PB.Text.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.82)

            Text("Search fast. Check evidence. Find the rare signals.")
                .font(PBType.body)
                .foregroundColor(PB.Text.secondary)
                .lineLimit(2)

            HStack(spacing: 6) {
                miniTier("LEG", color: PB.Gold.g500)
                miniTier("RARE", color: PB.Accent.a300)
                miniTier("WATCH", color: PB.Semantic.warn)
                Spacer()
            }

            HStack(spacing: PB.Space.s2) {
                Button { onSelectTab(.encyclopedia) } label: { Text("Search") }
                .buttonStyle(PBSolidButtonStyle(tone: .accent))

                Button { onSelectTab(.secretLab) } label: { Text("Open Lab") }
                .buttonStyle(PBOutlineButtonStyle())
            }
        }
        .padding(PB.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.xl)
                .fill(
                    LinearGradient(
                        colors: [PB.Accent.a500.opacity(0.20), PB.Gold.g500.opacity(0.08), PB.Surface.bg3],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.xl).stroke(PB.Accent.a500.opacity(0.30), lineWidth: 1))
                .shadow(color: PB.Accent.a500.opacity(0.16), radius: 28, y: 12)
        )
        .padding(.horizontal, PB.Space.s4)
        .padding(.top, PB.Space.s2)
    }

    private func miniTier(_ label: String, color: Color) -> some View {
        Text(label)
            .font(PBType.mono(9, weight: .heavy))
            .tracking(0.9)
            .foregroundColor(color)
            .padding(.horizontal, 8)
            .frame(height: 24)
            .background(
                Capsule()
                    .fill(color.opacity(0.12))
                    .overlay(Capsule().stroke(color.opacity(0.34), lineWidth: 1))
            )
    }

    private var homeHeroTitle: String {
        if let goal = profiles.first?.selectedGoals.first, !goal.isEmpty {
            return "\(goal) radar is ready."
        }
        return "Find the peptide everyone is whispering about."
    }

    private var catalogCount: Int {
        listVM.peptides.isEmpty ? PeptideCatalog.shippedCount : listVM.peptides.count
    }

    private var primaryActionGrid: some View {
        VStack(spacing: PB.Space.s3) {
            PrimaryActionCard(
                title: "Choose Quest",
                subtitle: "Browse by goal",
                icon: "sparkle.magnifyingglass",
                accent: PB.Gold.g500,
                action: { onSelectTab(.goalSearch) }
            )
            PrimaryActionCard(
                title: "Open Peptidex",
                subtitle: "\(catalogCount)-card lookup",
                icon: "book.fill",
                accent: PB.Accent.a300,
                action: { onSelectTab(.encyclopedia) }
            )
            PrimaryActionCard(
                title: "Frontier Radar",
                subtitle: "Before it goes mainstream",
                icon: "scope",
                accent: PB.Gold.g500,
                action: { onSelectTab(.secretLab) }
            )
        }
        .padding(.horizontal, PB.Space.s4)
        .padding(.top, PB.Space.s4)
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
        Button { onSelectTab(.journey) } label: {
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
                    Text("Add peptide").pbMicro(color: PB.Accent.a300).padding(.top, 1)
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
        .buttonStyle(.plain)
    }

    private func protocolMeta(_ active: ActivePeptide) -> String {
        let week = Calendar.current.dateComponents([.weekOfYear], from: active.startDate, to: .now).weekOfYear ?? 0
        return "W\(max(1, week)) · \(active.dosage) · \(active.route)"
    }

    private var nextDoseTile: some View {
        Button { onSelectTab(.journey) } label: {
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
        .buttonStyle(.plain)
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
                Text("Trending Cards")
                    .font(PBType.title2)
                    .foregroundColor(PB.Text.primary)
                Spacer()
                Button { onSelectTab(.encyclopedia) } label: {
                    Text("See all")
                        .font(PBType.label)
                        .foregroundColor(PB.Accent.a300)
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
    }

    // MARK: - Starter picks

    private var recentlyViewedSection: some View {
        let recents = listVM.trendingPeptides.prefix(3)
        guard !recents.isEmpty else { return AnyView(EmptyView()) }
        return AnyView(
            VStack(spacing: PB.Space.s2) {
                HStack {
                    Text("— STARTER PICKS").pbMicro()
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
        case 0: return "Top pick"
        case 1: return "Popular"
        default: return "Rising"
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
        let studies = Array(
            ArticleCatalog.build()
                .filter { $0.category == .research || $0.category == .secretLab || $0.category == .news }
                .sorted { $0.publishedAt > $1.publishedAt }
                .prefix(3)
        )
        VStack(spacing: PB.Space.s2) {
            HStack {
                Text("— NEW INTEL · \(studies.count)").pbMicro()
                Spacer()
                Button { onSelectTab(.secretLab) } label: {
                    Text("Open Lab →").pbMicro(color: PB.Accent.a300)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, PB.Space.s4)

            VStack(spacing: 0) {
                ForEach(Array(studies.enumerated()), id: \.element.id) { idx, article in
                    Button { onSelectTab(.secretLab) } label: {
                        studyRow(article: article, isLast: idx == studies.count - 1)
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
    }

    private func studyRow(article: Article, isLast: Bool) -> some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 1) {
                Text(article.title)
                    .font(PBType.sans(12.5, weight: .semibold))
                    .foregroundColor(PB.Text.primary)
                    .lineLimit(1)
                Text(article.category.rawValue).pbMicro()
            }
            Spacer()
            Text("Open →").pbMicro(color: PB.Text.secondary)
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

// MARK: - Settings

private struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var subscriptionService = SubscriptionService.shared
    @State private var isRestoring = false
    @State private var legalDocument: LegalDocument?
    @AppStorage("notifyEvidenceUpdates") private var notifyEvidenceUpdates = true
    @AppStorage("notifyRankingChanges") private var notifyRankingChanges = true
    @AppStorage("notifyPipelineAlerts") private var notifyPipelineAlerts = true
    @AppStorage("notifyDoseReminders") private var notifyDoseReminders = false

    private var testerPremiumBinding: Binding<Bool> {
        Binding(
            get: { subscriptionService.testerPremiumOverrideEnabled },
            set: { subscriptionService.setTesterPremiumOverride($0) }
        )
    }

    var body: some View {
        NavigationStack {
            ZStack {
                PB.Surface.bg1.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: PB.Space.s3) {
                        statusCard
                        subscriptionCard
                        notificationCard
                        supportCard

                        if subscriptionService.isTesterOverrideAvailable {
                            testerPremiumCard
                        }

                        Text(versionText)
                            .font(PBType.micro)
                            .foregroundColor(PB.Text.quaternary)
                            .frame(maxWidth: .infinity)
                            .padding(.top, PB.Space.s2)
                    }
                    .padding(PB.Space.s4)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(PB.Accent.a300)
                }
            }
            .sheet(item: $legalDocument) { document in
                LegalDocumentView(document: document)
            }
        }
    }

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: PB.Space.s2) {
            Text("ACCESS").pbMicro(color: PB.Accent.a300)
            Text(accessTitle)
                .font(PBType.sans(22, weight: .semibold))
                .foregroundColor(PB.Text.primary)
                .tracking(-0.3)
            Text(accessSubtitle)
                .font(PBType.bodySmall)
                .foregroundColor(PB.Text.secondary)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(PB.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.lg)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }

    private var subscriptionCard: some View {
        settingsCard(title: "SUBSCRIPTION") {
            Button { Task { await restorePurchases() } } label: {
                settingsRow(
                    icon: isRestoring ? "arrow.triangle.2.circlepath" : "arrow.clockwise",
                    title: isRestoring ? "Restoring Purchases..." : "Restore Purchases",
                    subtitle: "Recover an existing Bible Pass."
                )
            }
            .buttonStyle(.plain)
            .disabled(isRestoring)

            Button {
                openURL(URL(string: "https://apps.apple.com/account/subscriptions")!)
            } label: {
                settingsRow(
                    icon: "creditcard.fill",
                    title: "Manage Subscription",
                    subtitle: "Open Apple subscription settings."
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var notificationCard: some View {
        settingsCard(title: "NOTIFICATIONS") {
            Toggle(isOn: $notifyEvidenceUpdates) {
                settingsToggleLabel("Evidence updates", subtitle: "Source and score changes.")
            }
            Toggle(isOn: $notifyRankingChanges) {
                settingsToggleLabel("Ranking changes", subtitle: "Popularity and rarity moves.")
            }
            Toggle(isOn: $notifyPipelineAlerts) {
                settingsToggleLabel("Pipeline alerts", subtitle: "Frontier Radar watchlist.")
            }
            Toggle(isOn: $notifyDoseReminders) {
                settingsToggleLabel("Dose reminders", subtitle: "Tracker prompts.")
            }

            Button {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    openURL(url)
                }
            } label: {
                settingsRow(
                    icon: "bell.badge.fill",
                    title: "System Notification Settings",
                    subtitle: "Change Apple permission anytime."
                )
            }
            .buttonStyle(.plain)
        }
        .toggleStyle(.switch)
        .tint(PB.Accent.a300)
    }

    private var supportCard: some View {
        settingsCard(title: "SUPPORT") {
            Button {
                legalDocument = .privacy
            } label: {
                settingsRow(icon: "hand.raised.fill", title: "Privacy Policy", subtitle: "How app data is handled.")
            }
            .buttonStyle(.plain)

            Button {
                legalDocument = .terms
            } label: {
                settingsRow(icon: "doc.text.fill", title: "Terms of Use", subtitle: "Subscriptions and disclaimers.")
            }
            .buttonStyle(.plain)

            Button {
                ReviewService.shared.requestReviewNow()
            } label: {
                settingsRow(icon: "star.fill", title: "Rate Peptide Bible", subtitle: "Leave an App Store rating.")
            }
            .buttonStyle(.plain)

            ShareLink(item: URL(string: "https://peptidebible-support.vercel.app")!) {
                settingsRow(icon: "square.and.arrow.up.fill", title: "Share Peptide Bible", subtitle: "Send the app link.")
            }
            .buttonStyle(.plain)

            Button {
                openURL(URL(string: "mailto:jamie@vulcanforged.com?subject=Peptide%20Bible%20Support")!)
            } label: {
                settingsRow(icon: "envelope.fill", title: "Contact Support", subtitle: "jamie@vulcanforged.com")
            }
            .buttonStyle(.plain)
        }
    }

    private var testerPremiumCard: some View {
        VStack(alignment: .leading, spacing: PB.Space.s3) {
            Toggle(isOn: testerPremiumBinding) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Tester Premium Unlock")
                        .font(PBType.sans(16, weight: .semibold))
                        .foregroundColor(PB.Text.primary)
                    Text("Use this to test locked Bible, Lab, and Journey flows.")
                        .font(PBType.bodySmall)
                        .foregroundColor(PB.Text.secondary)
                }
            }
            .toggleStyle(.switch)
            .tint(PB.Accent.a300)

            Text(subscriptionService.testerPremiumOverrideEnabled ? "Premium test access is on." : "Premium test access is off.")
                .font(PBType.bodySmall)
                .foregroundColor(subscriptionService.testerPremiumOverrideEnabled ? PB.Semantic.ok : PB.Text.secondary)
        }
        .padding(PB.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.lg)
                .fill(PB.Accent.bg)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(PB.Accent.a500.opacity(0.28), lineWidth: 1))
        )
        .accessibilityIdentifier("testerPremiumUnlockCard")
    }

    private var accessTitle: String {
        if subscriptionService.testerPremiumOverrideEnabled && subscriptionService.isTesterOverrideAvailable {
            return "Premium Test Mode"
        }

        return subscriptionService.hasPremiumAccess ? "Bible Pass Active" : "Free Mode"
    }

    private var accessSubtitle: String {
        if subscriptionService.testerPremiumOverrideEnabled && subscriptionService.isTesterOverrideAvailable {
            return "Tester unlock is active for this TestFlight/debug build."
        }

        return subscriptionService.hasPremiumAccess ? "Premium features are unlocked." : "Locked areas will show the paywall."
    }

    private func restorePurchases() async {
        isRestoring = true
        defer { isRestoring = false }
        await subscriptionService.restorePurchases()
    }

    private func settingsCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: PB.Space.s3) {
            Text(title).pbMicro(color: PB.Accent.a300)
            content()
        }
        .padding(PB.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.lg)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }

    private func settingsRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(spacing: PB.Space.s3) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(PB.Accent.a300)
                .frame(width: 38, height: 38)
                .background(Circle().fill(PB.Accent.bg))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(PBType.sans(16, weight: .semibold))
                    .foregroundColor(PB.Text.primary)
                Text(subtitle)
                    .font(PBType.bodySmall)
                    .foregroundColor(PB.Text.secondary)
                    .lineLimit(1)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(PB.Text.quaternary)
        }
        .contentShape(Rectangle())
    }

    private func settingsToggleLabel(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(PBType.sans(16, weight: .semibold))
                .foregroundColor(PB.Text.primary)
            Text(subtitle)
                .font(PBType.bodySmall)
                .foregroundColor(PB.Text.secondary)
                .lineLimit(1)
        }
    }

    private var versionText: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "0"
        return "Peptide Bible \(version) (\(build))"
    }
}

// MARK: - TrendingCard

private struct TrendingCard: View {
    let peptide: Peptide

    private var trendDelta: String {
        switch peptide.trendDirection {
        case .up: return "↑"
        case .down: return "↓"
        case .stable: return "→"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: PB.Space.s2) {
            HStack {
                PBRarityBadge(rarity: peptide.pbRarity)
                Spacer()
                Text(trendDelta)
                    .font(PBType.mono(13, weight: .heavy))
                    .foregroundColor(peptide.trendDirection == .down ? PB.Semantic.err : PB.Semantic.ok)
            }
            PeptideOrb(peptide: peptide, size: 72)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 2)
            Text(peptide.name)
                .font(PBType.title3)
                .foregroundColor(PB.Text.primary)
                .lineLimit(1)
            Text("\(peptide.category.rawValue) · \(peptide.pbDexNumber)")
                .font(PBType.bodySmall)
                .foregroundColor(PB.Text.secondary)
                .lineLimit(1)
            HStack(spacing: 6) {
                stat("EV", "\(peptide.evidenceScore)")
                stat("HY", "\(peptide.pbHypeScore)")
            }
        }
        .padding(PB.Space.s3)
        .frame(width: 178, alignment: .topLeading)
        .frame(minHeight: 206, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [peptide.pbRarity.color.opacity(0.18), PB.Surface.bg3, PB.Surface.bg0.opacity(0.55)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                        .stroke(peptide.pbRarity.color.opacity(0.38), lineWidth: 1.2)
                )
                .shadow(color: peptide.pbRarity.color.opacity(0.18), radius: 14)
        )
    }

    private func stat(_ label: String, _ value: String) -> some View {
        HStack(spacing: 4) {
            Text(label)
                .font(PBType.mono(8, weight: .heavy))
                .foregroundColor(PB.Text.tertiary)
            Text(value)
                .font(PBType.mono(12, weight: .semibold))
                .foregroundColor(PB.Text.primary)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 26)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.xs)
                .fill(Color.white.opacity(0.055))
        )
    }
}
