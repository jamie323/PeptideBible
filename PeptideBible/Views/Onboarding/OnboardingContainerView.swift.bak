import SwiftUI
import SwiftData

struct OnboardingContainerView: View {
    let onComplete: () -> Void
    @Environment(\.modelContext) private var modelContext

    @State private var vm = OnboardingViewModel()

    private let totalPages = 11

    var body: some View {
        ZStack {
            PBColors.deepSpaceNavy.ignoresSafeArea()

            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: PBSpacing.xs) {
                    HStack {
                        Text("Step \(vm.currentPage + 1) of \(totalPages)")
                            .font(PBFont.labelMicro)
                            .foregroundStyle(PBColors.textMuted)
                            .textCase(.uppercase)

                        Spacer()

                        Text(vm.progressTitle)
                            .font(PBFont.labelSmall)
                            .foregroundStyle(PBColors.textPrimary)
                    }

                    HStack(spacing: 3) {
                        ForEach(0..<totalPages, id: \.self) { page in
                            Capsule()
                                .fill(page <= vm.currentPage ? PBColors.electricBlue : PBColors.cardDarkElevated)
                                .frame(height: 5)
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.top, PBSpacing.md)
                .zIndex(10)

                // Pages
                TabView(selection: $vm.currentPage) {
                    WelcomeView()
                        .tag(0)

                    KnowledgeLevelView(selected: $vm.knowledgeLevel)
                        .tag(1)

                    CurrentUsageView(selectedPeptides: $vm.currentPeptides)
                        .tag(2)

                    GoalsSelectionView(selectedGoals: $vm.selectedGoals)
                        .tag(3)

                    EvidencePreviewView()
                        .tag(4)

                    DeepDivePreviewView()
                        .tag(5)

                    JourneyPreviewView()
                        .tag(6)

                    SecretLabTeaser(interested: $vm.interestedInSecret)
                        .tag(7)

                    RetatrutideTeaser()
                        .tag(8)

                    NotificationPermissionView {
                        withAnimation { vm.advance() }
                    }
                    .tag(9)

                    GetStartedView {
                        vm.saveProfile(modelContext: modelContext)
                        onComplete()
                    }
                    .tag(10)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.spring(response: 0.5), value: vm.currentPage)

                // Navigation buttons
                if vm.currentPage < totalPages - 1 && vm.currentPage != 9 {
                    HStack {
                        if vm.currentPage > 0 {
                            Button("Back") {
                                withAnimation { vm.goBack() }
                            }
                            .foregroundStyle(PBColors.textSecondary)
                        }

                        Spacer()

                        Button {
                            withAnimation { vm.advance() }
                        } label: {
                            HStack(spacing: PBSpacing.xs) {
                                Text(vm.continueLabel)
                                Image(systemName: "arrow.right")
                            }
                        }
                        .buttonStyle(PBPrimaryButtonStyle())
                        .disabled(!vm.canAdvance)
                        .opacity(vm.canAdvance ? 1 : 0.55)
                    }
                    .padding()
                }
            }
        }
    }
}

#Preview {
    OnboardingContainerView(onComplete: {})
}
