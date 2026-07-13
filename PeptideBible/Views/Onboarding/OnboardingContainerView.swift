import SwiftUI
import SwiftData

// MARK: - OnboardingContainerView (redesign v1)
// Routes the compact launch onboarding flow. Each step renders its own PBOnboardingChrome
// (progress + back + skip) and PBOnboardingCTABar (primary / secondary /
// tertiary actions) so the container is intentionally minimal — no
// external chrome, no nav buttons.
//
// Launch onboarding flow.

struct OnboardingContainerView: View {
    let onComplete: () -> Void
    @Environment(\.modelContext) private var modelContext
    @State private var vm = OnboardingViewModel()

    var body: some View {
        ZStack {
            PB.Surface.bg1.ignoresSafeArea()
            ambientGlow
            page
                .id(vm.currentPage) // force fresh identity on step change
                .transition(.opacity)
                .animation(.easeOut(duration: 0.22), value: vm.currentPage)
        }
    }

    private var ambientGlow: some View {
        LinearGradient(
            colors: [PB.Accent.a700.opacity(0.14), .clear],
            startPoint: .top,
            endPoint: .center
        )
        .frame(height: 220)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private var page: some View {
        switch vm.currentPage {
        case 0:
            WelcomeView(onNext: advance)
        case 1:
            KnowledgeLevelView(selected: $vm.knowledgeLevel, onNext: advance, onBack: back)
        case 2:
            GoalsSelectionView(selectedGoals: $vm.selectedGoals, onNext: advance, onBack: back)
        case 3:
            CurrentUsageView(selectedPeptides: $vm.currentPeptides, onNext: advance, onBack: back)
        case 4:
            NotificationPermissionView(onNext: advance, onBack: back)
        case 5:
            GetStartedView(
                knowledgeLevel: vm.knowledgeLevel,
                selectedGoals: Array(vm.selectedGoals),
                currentPeptides: Array(vm.currentPeptides),
                interestedInSecret: vm.interestedInSecret,
                onNext: {
                vm.saveProfile(modelContext: modelContext)
                onComplete()
            }, onBack: back)
        default:
            WelcomeView(onNext: advance)
        }
    }

    private func advance() {
        vm.advance()
    }

    private func back() {
        vm.goBack()
    }
}

#Preview {
    OnboardingContainerView(onComplete: {})
        .preferredColorScheme(.dark)
}
