import SwiftUI

struct OnboardingContainerView: View {
    let onComplete: () -> Void

    @State private var currentPage = 0
    @State private var knowledgeLevel = ""
    @State private var currentPeptides: Set<String> = []
    @State private var selectedGoals: Set<String> = []
    @State private var interestedInSecret = false

    private let totalPages = 9

    var body: some View {
        ZStack {
            PBColors.deepSpaceNavy.ignoresSafeArea()

            VStack(spacing: 0) {
                // Progress indicator
                HStack(spacing: 4) {
                    ForEach(0..<totalPages, id: \.self) { page in
                        Capsule()
                            .fill(page <= currentPage ? PBColors.electricBlue : PBColors.cardDarkElevated)
                            .frame(height: 4)
                    }
                }
                .padding(.horizontal)
                .padding(.top, PBSpacing.md)

                // Pages
                TabView(selection: $currentPage) {
                    WelcomeView()
                        .tag(0)

                    KnowledgeLevelView(selected: $knowledgeLevel)
                        .tag(1)

                    CurrentUsageView(selectedPeptides: $currentPeptides)
                        .tag(2)

                    GoalsSelectionView(selectedGoals: $selectedGoals)
                        .tag(3)

                    EvidencePreviewView()
                        .tag(4)

                    DeepDivePreviewView()
                        .tag(5)

                    SecretLabTeaser(interested: $interestedInSecret)
                        .tag(6)

                    NotificationPermissionView()
                        .tag(7)

                    GetStartedView(onComplete: onComplete)
                        .tag(8)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.spring(response: 0.5), value: currentPage)

                // Navigation buttons
                if currentPage < totalPages - 1 {
                    HStack {
                        if currentPage > 0 {
                            Button("Back") {
                                withAnimation { currentPage -= 1 }
                            }
                            .foregroundStyle(PBColors.textSecondary)
                        }

                        Spacer()

                        Button {
                            withAnimation { currentPage += 1 }
                        } label: {
                            HStack(spacing: PBSpacing.xs) {
                                Text("Continue")
                                Image(systemName: "arrow.right")
                            }
                        }
                        .buttonStyle(PBPrimaryButtonStyle())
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
