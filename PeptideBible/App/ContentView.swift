import SwiftUI

struct ContentView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var selectedTab: AppTab = .home

    var body: some View {
        if hasCompletedOnboarding {
            MainTabView(selectedTab: $selectedTab)
        } else {
            OnboardingContainerView {
                hasCompletedOnboarding = true
            }
        }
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
        case .journey: "My Journey"
        case .secretLab: "Secret Lab"
        case .goalSearch: "Search"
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
            HomeView()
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
    }
}

#Preview {
    ContentView()
}
