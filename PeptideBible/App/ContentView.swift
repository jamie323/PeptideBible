import SwiftUI

struct ContentView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var selectedTab: AppTab = .home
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
                .background(PBColors.deepSpaceNavy)
        case .onboardingKnowledge:
            KnowledgeLevelView(selected: .constant("Intermediate"))
                .background(PBColors.deepSpaceNavy)
        case .onboardingUsage:
            CurrentUsageView(selectedPeptides: .constant(["Semaglutide", "BPC-157"]))
                .background(PBColors.deepSpaceNavy)
        case .onboardingGoals:
            GoalsSelectionView(selectedGoals: .constant(["Weight Loss", "Recovery & Healing"]))
                .background(PBColors.deepSpaceNavy)
        case .onboardingEvidence:
            EvidencePreviewView()
                .background(PBColors.deepSpaceNavy)
        case .onboardingDeepDive:
            DeepDivePreviewView()
                .background(PBColors.deepSpaceNavy)
        case .onboardingJourney:
            JourneyPreviewView()
                .background(PBColors.deepSpaceNavy)
        case .onboardingSecret:
            SecretLabTeaser(interested: .constant(true))
                .background(PBColors.deepSpaceNavy)
        case .onboardingRetatrutide:
            RetatrutideTeaser()
                .background(PBColors.deepSpaceNavy)
        case .onboardingNotifications:
            NotificationPermissionView(onComplete: {})
                .background(PBColors.deepSpaceNavy)
        case .onboardingGetStarted:
            GetStartedView(onComplete: {})
                .background(PBColors.deepSpaceNavy)
        case .home, .encyclopedia, .journey, .secretLab, .goalSearch:
            MainTabView(selectedTab: $selectedTab)
        }
    }

    private var screenshotPeptide: Peptide {
        let catalog = PeptideCatalog.build()
        return catalog.first(where: { $0.slug == "semaglutide" }) ?? catalog[0]
    }
}

// MARK: - Tab Definition

enum AppTab: String, CaseIterable {
    case home
    case encyclopedia
    case journey
    case secretLab
    case goalSearch

    var title: String {
        switch self {
        case .home: "Home"
        case .encyclopedia: "Bible"
        case .journey: "Track"
        case .secretLab: "Lab"
        case .goalSearch: "Goals"
        }
    }

    var icon: String {
        switch self {
        case .home: "house.fill"
        case .encyclopedia: "book.fill"
        case .journey: "heart.text.clipboard.fill"
        case .secretLab: "flask.fill"
        case .goalSearch: "magnifyingglass"
        }
    }
}

// MARK: - Main Tab View

struct MainTabView: View {
    @Binding var selectedTab: AppTab

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView { selectedTab = $0 }
                .tabItem {
                    Label(AppTab.home.title, systemImage: AppTab.home.icon)
                }
                .tag(AppTab.home)

            PeptideListView()
                .tabItem {
                    Label(AppTab.encyclopedia.title, systemImage: AppTab.encyclopedia.icon)
                }
                .tag(AppTab.encyclopedia)

            JourneyHomeView()
                .tabItem {
                    Label(AppTab.journey.title, systemImage: AppTab.journey.icon)
                }
                .tag(AppTab.journey)

            SecretLabView()
                .tabItem {
                    Label(AppTab.secretLab.title, systemImage: AppTab.secretLab.icon)
                }
                .tag(AppTab.secretLab)

            GoalSearchView()
                .tabItem {
                    Label(AppTab.goalSearch.title, systemImage: AppTab.goalSearch.icon)
                }
                .tag(AppTab.goalSearch)
        }
        .tint(PBColors.electricBlue)
        .toolbarBackground(PBColors.deepSpaceNavy.opacity(0.98), for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .toolbarColorScheme(.dark, for: .tabBar)
    }
}

#Preview {
    ContentView()
}
