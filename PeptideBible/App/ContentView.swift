import SwiftUI
import SwiftData

struct ContentView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var selectedTab: AppTab = .peptideDex
    @State private var subscriptionService = SubscriptionService.shared
    @State private var didRefreshEntitlements = false
    private let launchRoute = AppLaunchRoute.current()


    var body: some View {
        ZStack {
            if let launchRoute {
                screenshotContent(for: launchRoute)
            } else if hasCompletedOnboarding {
                MainTabView(selectedTab: $selectedTab)
            } else {
                OnboardingContainerView {
                    hasCompletedOnboarding = true
                    CelebrationManager.shared.trigger(.onboardingComplete)
                }
            }
            // Global celebration overlay — any view can trigger via CelebrationManager.shared.trigger(.xxx)
            CelebrationRootOverlay()
        }
        .onAppear {
            if let launchRoute, let tab = launchRoute.tab {
                selectedTab = tab
            }
        }
        .task {
            await refreshEntitlementsAtLaunchIfNeeded()
        }
    }

    private func refreshEntitlementsAtLaunchIfNeeded() async {
        guard AppStartupPolicy.shouldRefreshEntitlementsOnLaunch(for: launchRoute) else { return }
        guard !didRefreshEntitlements else { return }
        didRefreshEntitlements = true
        await RevenueCatConfiguration.performInitialMigrationSyncIfNeeded()
        await subscriptionService.updateSubscriptionStatus()
    }

    @ViewBuilder
    private func screenshotContent(for route: AppLaunchRoute) -> some View {
        switch route {
        case .detail:
            NavigationStack {
                PeptideDetailView(peptide: screenshotPeptide)
            }
        case .myStack:
            NavigationStack {
                MyStackView()
            }
        case .paywall:
            PaywallView()
        case .news:
            NavigationStack {
                NewsFeedView()
            }
        case .onboardingWelcome:
            WelcomeView()
                .background(PB.Section.deepSpaceNavy)
        case .onboardingKnowledge:
            KnowledgeLevelView(selected: .constant("Intermediate"))
                .background(PB.Section.deepSpaceNavy)
        case .onboardingUsage:
            CurrentUsageView(selectedPeptides: .constant(["Semaglutide", "BPC-157"]))
                .background(PB.Section.deepSpaceNavy)
        case .onboardingGoals:
            GoalsSelectionView(selectedGoals: .constant(["Weight Loss", "Recovery & Healing"]))
                .background(PB.Section.deepSpaceNavy)
        case .onboardingEvidence:
            EvidencePreviewView()
                .background(PB.Section.deepSpaceNavy)
        case .onboardingDeepDive:
            DeepDivePreviewView()
                .background(PB.Section.deepSpaceNavy)
        case .onboardingJourney:
            JourneyPreviewView()
                .background(PB.Section.deepSpaceNavy)
        case .onboardingSecret:
            SecretLabTeaser(interested: .constant(true))
                .background(PB.Section.deepSpaceNavy)
        case .onboardingRetatrutide:
            RetatrutideTeaser()
                .background(PB.Section.deepSpaceNavy)
        case .onboardingNotifications:
            NotificationPermissionView()
                .background(PB.Section.deepSpaceNavy)
        case .onboardingGetStarted:
            GetStartedView()
                .background(PB.Section.deepSpaceNavy)
        case .home, .encyclopedia, .learn, .goals, .journey, .secretLab, .goalSearch:
            MainTabView(selectedTab: $selectedTab)
        }
    }

    private var screenshotPeptide: Peptide {
        let catalog = PeptideCatalog.build()
        let slug = ProcessInfo.processInfo.arguments.screenshotPeptideSlug
        return catalog.first(where: { $0.slug == slug }) ??
            catalog.first(where: { $0.slug == "semaglutide" }) ??
            catalog[0]
    }
}

private extension [String] {
    var screenshotPeptideSlug: String? {
        guard let index = firstIndex(of: "--screenshot-peptide"),
              indices.contains(index + 1) else {
            return nil
        }
        return self[index + 1]
    }
}

// MARK: - Tab Definition

enum AppTab: String, CaseIterable {
    case peptideDex
    case learn
    case secretLab
    case stack
    // Legacy launch-route targets kept so old screenshot/test arguments do not crash.
    case home
    case encyclopedia
    case goalSearch
    case journey

    static var allCases: [AppTab] {
        [.peptideDex, .learn, .secretLab, .stack]
    }

    var title: String {
        switch self {
        case .peptideDex, .home, .encyclopedia, .goalSearch: "Dex"
        case .learn: "Learn"
        case .secretLab: "Lab"
        case .stack, .journey: "Tracker"
        }
    }

    var icon: String {
        switch self {
        case .peptideDex, .home, .encyclopedia, .goalSearch: "square.grid.2x2.fill"
        case .learn: "book.closed.fill"
        case .secretLab: "flask.fill"
        case .stack, .journey: "heart.text.clipboard.fill"
        }
    }
}

// MARK: - Main Tab View

struct MainTabView: View {
    @Binding var selectedTab: AppTab
    @State private var dexNavigation = DexNavigationCoordinator.shared

    var body: some View {
        TabView(selection: $selectedTab) {
            PeptideListView()
                .tabItem {
                    Label(AppTab.peptideDex.title, systemImage: AppTab.peptideDex.icon)
                }
                .tag(AppTab.peptideDex)

            LearnView { request in
                selectedTab = .peptideDex
                DispatchQueue.main.async {
                    dexNavigation.open(request)
                }
            }
                .tabItem {
                    Label(AppTab.learn.title, systemImage: AppTab.learn.icon)
                }
                .tag(AppTab.learn)

            SecretLabView()
                .tabItem {
                    Label(AppTab.secretLab.title, systemImage: AppTab.secretLab.icon)
                }
                .tag(AppTab.secretLab)

            JourneyHomeView()
                .tabItem {
                    Label(AppTab.stack.title, systemImage: AppTab.stack.icon)
                }
                .tag(AppTab.stack)
        }
        .tint(PB.Section.electricBlue)
        .toolbarBackground(PB.Section.deepSpaceNavy.opacity(0.98), for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .toolbarColorScheme(.dark, for: .tabBar)
        .onChange(of: dexNavigation.navigationTick) {
            if dexNavigation.pendingRequest != nil {
                selectedTab = .peptideDex
            }
        }
    }
}

// MARK: - Learn

struct LearnView: View {
    let onOpenDex: (DexNavigationRequest) -> Void

    @State private var selectedTopic: LearnTopic = .basics
    private let topicGridColumns = [
        GridItem(.flexible(minimum: 118), spacing: 8, alignment: .top),
        GridItem(.flexible(minimum: 118), spacing: 8, alignment: .top)
    ]

    init(onOpenDex: @escaping (DexNavigationRequest) -> Void = { DexNavigationCoordinator.shared.open($0) }) {
        self.onOpenDex = onOpenDex
    }

    var body: some View {
        NavigationStack {
            ZStack {
                PB.Surface.bg1.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: PB.Space.s5) {
                        header
                        topicPicker
                        topicBody
                        Color.clear.frame(height: 120)
                    }
                    .padding(.horizontal, PB.Space.s4)
                    .safeAreaPadding(.top, PB.Space.s2)
                    .padding(.top, PB.Space.s4)
                }
                .scrollIndicators(.hidden)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .dynamicTypeSize(...DynamicTypeSize.large)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: PB.Space.s3) {
            Text("— PEPTIDE BASICS").pbMicro(color: PB.Gold.g500)
            Text("Learn before you compare.")
                .font(PBType.sans(26, weight: .heavy, relativeTo: .title2))
                .foregroundColor(.white)
                .lineLimit(2)
                .minimumScaleFactor(0.72)
                .allowsTightening(true)
            Text("Plain-English context on peptides, hype, evidence, and tracking.")
                .font(PBType.sans(15.5, weight: .medium, relativeTo: .body))
                .foregroundColor(PB.Text.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(PB.Space.s5)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.xl)
                .fill(LinearGradient(colors: [PB.Gold.g500.opacity(0.18), PB.Surface.bg3], startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.xl).stroke(PB.Gold.g500.opacity(0.30), lineWidth: 1))
        )
    }

    private var topicPicker: some View {
        LazyVGrid(columns: topicGridColumns, alignment: .leading, spacing: 8) {
            ForEach(LearnTopic.allCases, id: \.self) { topic in
                Button { selectedTopic = topic } label: {
                    HStack(spacing: 7) {
                        Image(systemName: topic.icon)
                            .font(.system(size: 12, weight: .heavy))
                            .frame(width: 16)
                        Text(topic.title)
                            .font(PBType.sans(12.5, weight: .semibold, relativeTo: .footnote))
                            .lineLimit(1)
                            .minimumScaleFactor(0.78)
                            .layoutPriority(1)
                    }
                    .foregroundColor(selectedTopic == topic ? PB.Surface.bg0 : PB.Text.secondary)
                    .padding(.horizontal, 10)
                    .frame(maxWidth: .infinity, minHeight: 44, maxHeight: 48, alignment: .center)
                    .contentShape(Capsule())
                    .background(
                        Capsule()
                            .fill(selectedTopic == topic ? PB.Gold.g500 : PB.Surface.bg3)
                            .overlay(Capsule().stroke(selectedTopic == topic ? Color.clear : PB.Hairline.regular, lineWidth: 1))
                    )
                }
                .buttonStyle(.plain)
                .dynamicTypeSize(...DynamicTypeSize.large)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.large)
    }

    private var topicBody: some View {
        VStack(alignment: .leading, spacing: PB.Space.s3) {
            Text(selectedTopic.headline)
                .font(PBType.sans(24, weight: .heavy, relativeTo: .title2))
                .foregroundColor(PB.Text.primary)
                .fixedSize(horizontal: false, vertical: true)
            Text(selectedTopic.summary)
                .font(PBType.sans(15.5, weight: .medium, relativeTo: .body))
                .foregroundColor(PB.Text.secondary)
                .fixedSize(horizontal: false, vertical: true)

            ForEach(selectedTopic.cards, id: \.title) { card in
                VStack(alignment: .leading, spacing: PB.Space.s2) {
                    HStack(spacing: 8) {
                        Image(systemName: card.icon)
                            .font(.system(size: 14, weight: .heavy))
                            .foregroundColor(PB.Accent.a300)
                        Text(card.title)
                            .font(PBType.sans(17, weight: .heavy, relativeTo: .headline))
                            .foregroundColor(PB.Text.primary)
                    }
                    ForEach(card.bullets, id: \.self) { bullet in
                        Text("• \(bullet)")
                            .font(PBType.sans(14.5, weight: .medium, relativeTo: .subheadline))
                            .foregroundColor(PB.Text.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(PB.Space.s4)
                .background(
                    RoundedRectangle(cornerRadius: PB.Radius.lg)
                        .fill(PB.Surface.bg3)
                        .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(PB.Hairline.regular, lineWidth: 1))
                )
            }

            if let dexRequest = selectedTopic.dexRequest {
                Button {
                    onOpenDex(dexRequest)
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "square.grid.2x2.fill")
                            .font(.system(size: 14, weight: .heavy))
                        Text("Open matching Dex cards")
                            .font(PBType.sans(14, weight: .heavy, relativeTo: .subheadline))
                        Spacer()
                        Image(systemName: "arrow.right")
                            .font(.system(size: 12, weight: .heavy))
                    }
                    .foregroundColor(PB.Surface.bg0)
                    .padding(.horizontal, PB.Space.s4)
                    .frame(minHeight: 48)
                    .background(RoundedRectangle(cornerRadius: PB.Radius.md).fill(PB.Gold.g500))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open matching Dex cards for \(selectedTopic.title)")
            }
        }
    }
}

enum LearnTopic: String, CaseIterable {
    struct Card {
        let icon: String
        let title: String
        let bullets: [String]
    }

    case basics
    case safety
    case doctors
    case weightLoss
    case recovery
    case mood
    case sleep
    case skinHair

    var title: String {
        switch self {
        case .basics: "Basics"
        case .safety: "Safety"
        case .doctors: "Doctors"
        case .weightLoss: "Weight Loss"
        case .recovery: "Recovery"
        case .mood: "Mood"
        case .sleep: "Sleep"
        case .skinHair: "Skin & Hair"
        }
    }

    var icon: String {
        switch self {
        case .basics: "sparkle.magnifyingglass"
        case .safety: "shield.checkered"
        case .doctors: "stethoscope"
        case .weightLoss: "flame.fill"
        case .recovery: "cross.case.fill"
        case .mood: "brain.head.profile"
        case .sleep: "moon.zzz.fill"
        case .skinHair: "drop.fill"
        }
    }

    var headline: String {
        switch self {
        case .basics: "What peptides are"
        case .safety: "How to think about risk"
        case .doctors: "When care is clinician-led"
        case .weightLoss: "Why metabolic peptides took off"
        case .recovery: "Recovery claims need sharper reading"
        case .mood: "Mood and anxiety research is mixed"
        case .sleep: "Sleep context starts with tracking"
        case .skinHair: "Skin and hair claims range widely"
        }
    }

    var summary: String {
        switch self {
        case .basics:
            "Peptides are short chains of amino acids. Some are medicines, some are research tools, and many are simply internet-famous names with uneven evidence."
        case .safety:
            "Risk depends on the molecule, source, dose, route, health status, medications, and whether human data exists. A high-hype peptide is not automatically a high-evidence peptide."
        case .doctors:
            "Some peptide-based medicines are prescribed for specific conditions. Others are not approved medicines and should be treated as research context, not self-directed protocols."
        case .weightLoss:
            "GLP-1 and related incretin drugs made peptides mainstream because they have real clinical-trial evidence and visible outcomes. The rest of the category is much more uneven."
        case .recovery:
            "Recovery peptides often have strong anecdotes and weaker human evidence. Look for human trials, route clarity, safety data, and whether the claim matches the actual study."
        case .mood:
            "Brain, stress, and anxiety peptides are interesting but easy to overstate. Mechanism alone is not proof that a real person will feel a predictable effect."
        case .sleep:
            "Sleep-related use cases need diary context: timing, caffeine, training, stress, and side effects can explain more than the compound itself."
        case .skinHair:
            "Dermatology-focused peptides can range from topical cosmetic ingredients to experimental regeneration claims. Evidence and route matter enormously."
        }
    }

    var cards: [Card] {
        switch self {
        case .basics:
            [
                Card(icon: "atom", title: "Why they exist", bullets: [
                    "The body uses peptide signals for hormones, metabolism, appetite, repair, and immune communication.",
                    "Medicine uses some peptide-like drugs because they can target specific pathways with measurable effects.",
                    "The PeptideDex separates approved/human-use cards from frontier or draft research cards."
                ]),
                Card(icon: "chart.bar.doc.horizontal", title: "How to read a card", bullets: [
                    "Start with evidence score, development stage, source count, and verification status.",
                    "Then read route, safety, and mechanism. Skip any claim that cannot be traced to a source.",
                    "Use the diary to track observations, not to replace medical advice."
                ])
            ]
        case .safety:
            [
                Card(icon: "exclamationmark.triangle.fill", title: "Red flags", bullets: [
                    "No human evidence, no source trail, vague dosing claims, or content that sounds like a guaranteed protocol.",
                    "Side effects, interactions, pregnancy, endocrine conditions, and compounding quality can all change the risk profile.",
                    "Blocked cards are intentionally restricted when the app should not surface practical-use details."
                ]),
                Card(icon: "checkmark.seal.fill", title: "Safer reading habit", bullets: [
                    "Prefer approved or human-trial evidence when the goal involves real health decisions.",
                    "Treat frontier cards as curiosity and research literacy, not instructions.",
                    "Bring notes, questions, and source links to a clinician when decisions matter."
                ])
            ]
        case .doctors:
            [
                Card(icon: "person.text.rectangle.fill", title: "What clinicians can do", bullets: [
                    "Check whether a peptide-based medicine is actually appropriate for a diagnosis and health history.",
                    "Monitor labs, side effects, contraindications, dose changes, and medication interactions.",
                    "Help separate marketing claims from evidence-backed treatment options."
                ]),
                Card(icon: "list.clipboard.fill", title: "What to bring", bullets: [
                    "Current medications and supplements, health conditions, goals, previous attempts, and side-effect concerns.",
                    "Your Tracker diary with timing, amount, route, notes, weight, mood, sleep, appetite, and training context.",
                    "Source links from the card when discussing a specific compound."
                ])
            ]
        case .weightLoss:
            [
                Card(icon: "chart.line.uptrend.xyaxis", title: "How they may help this area", bullets: [
                    "The strongest weight-loss evidence is around incretin medicines such as GLP-1, GIP, glucagon, and amylin-pathway drugs.",
                    "These compounds are studied for appetite, gastric emptying, glucose control, and energy-balance signals.",
                    "Separate approved medicines from frontier names; popularity alone does not prove a metabolic benefit."
                ]),
                Card(icon: "square.and.pencil", title: "What to track", bullets: [
                    "Weight trend, appetite, nausea or GI symptoms, hydration, food intake, dose timing, and skipped doses.",
                    "Clinician-directed markers can matter when relevant: glucose, HbA1c, lipids, blood pressure, and medication changes.",
                    "Compare weekly trends rather than one dramatic day."
                ])
            ]
        case .recovery:
            [
                Card(icon: "figure.run", title: "How they may help this area", bullets: [
                    "Recovery claims usually focus on tissue repair, inflammation signaling, collagen turnover, or growth-factor pathways.",
                    "Human evidence is thinner than the marketing often suggests, so route, formulation, and study type matter a lot.",
                    "Anecdotes can point to what people are curious about, but source-backed human data should carry more weight."
                ]),
                Card(icon: "square.and.pencil", title: "What to track", bullets: [
                    "Pain score, range of motion, training load, sleep, flare-ups, injury timeline, and whether activity changed.",
                    "Note any injections, site reactions, swelling, or unexpected symptoms if a clinician-approved plan involves injections.",
                    "Keep photos or measurements only as context; the app is a log, not a diagnosis tool."
                ])
            ]
        case .mood:
            [
                Card(icon: "brain.head.profile", title: "How they may help this area", bullets: [
                    "Mood-related peptide discussion often centers on stress response, reward pathways, neuroinflammation, or anxiolytic mechanisms.",
                    "Mechanism is not the same as proof; many mood claims rely on early, animal, or regional-use data.",
                    "Because mood is sensitive to sleep, stimulants, alcohol, stress, and medication changes, context matters more here."
                ]),
                Card(icon: "square.and.pencil", title: "What to track", bullets: [
                    "Mood, anxiety, focus, sleep quality, stimulant use, alcohol, major stressors, and medication or supplement changes.",
                    "Use simple daily scores plus a short note so patterns are visible over weeks.",
                    "For depression, panic, severe anxiety, or medication decisions, bring the data to a qualified clinician."
                ])
            ]
        case .sleep:
            [
                Card(icon: "moon.zzz.fill", title: "How they may help this area", bullets: [
                    "Sleep peptide interest usually involves circadian timing, stress biology, recovery signaling, or older compounds with limited modern evidence.",
                    "Sleep quality is easily affected by caffeine, light exposure, training, alcohol, pain, and late meals.",
                    "A peptide card should be read as context unless it has clear human sleep data and source-backed safety information."
                ]),
                Card(icon: "square.and.pencil", title: "What to track", bullets: [
                    "Bedtime, wake time, sleep quality, night waking, caffeine timing, training intensity, stress, and next-day alertness.",
                    "Track side effects such as vivid dreams, grogginess, headache, or changes in appetite.",
                    "Look for repeated patterns across several nights instead of judging one isolated sleep score."
                ])
            ]
        case .skinHair:
            [
                Card(icon: "drop.fill", title: "How they may help this area", bullets: [
                    "Skin and hair claims range from topical cosmetic peptides to regeneration, wound-healing, pigmentation, or follicle-cycle research.",
                    "Topical cosmetic evidence does not automatically translate to injectable or systemic use.",
                    "For hair and dermatology claims, look for human studies, route clarity, duration, and measured endpoints."
                ]),
                Card(icon: "square.and.pencil", title: "What to track", bullets: [
                    "Baseline photos, skin irritation, shedding, hair density notes, topical use, other products, and timeline.",
                    "Track changes monthly; skin and hair signals can be slow and easy to misread.",
                    "Stop treating a card as useful if its sources do not support the specific route or claim you care about."
                ])
            ]
        }
    }

    var dexRequest: DexNavigationRequest? {
        switch self {
        case .basics:
            .ranking(.overall)
        case .safety:
            DexNavigationRequest(mode: .evidence, sortMode: .strongestEvidence, displayLabel: "Evidence")
        case .doctors:
            DexNavigationRequest(mode: .all, sortMode: .approved, displayLabel: "Approved")
        case .weightLoss:
            .weightLossRank()
        case .recovery:
            .category(.recovery)
        case .mood:
            .category(.moodAnxiety)
        case .sleep:
            .category(.sleep)
        case .skinHair:
            .category(.skinHair)
        }
    }
}

private extension String {
    var displayLabel: String {
        replacingOccurrences(of: "([a-z])([A-Z])", with: "$1 $2", options: .regularExpression)
            .capitalized
    }
}

#Preview {
    ContentView()
}
