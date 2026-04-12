import SwiftUI

struct GoalSearchView: View {
    @State private var selectedGoals: Set<String> = []

    private let goals: [(name: String, icon: String, color: Color)] = [
        ("Anti-Aging", "sparkles", PBColors.neonCyan),
        ("Weight Loss", "flame.fill", .orange),
        ("Muscle Growth", "figure.strengthtraining.traditional", PBColors.bioGreen),
        ("Cognitive", "brain.head.profile.fill", .purple),
        ("Recovery", "bandage.fill", PBColors.electricBlue),
        ("Sleep", "moon.fill", .indigo),
        ("Sexual Health", "heart.fill", .pink),
        ("Skin & Hair", "face.smiling.fill", PBColors.neonCyan),
        ("Longevity", "hourglass", PBColors.moltenGold),
        ("Mood & Anxiety", "sun.max.fill", .yellow),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: PBSpacing.lg) {
                    // Header
                    VStack(spacing: PBSpacing.sm) {
                        Text("I want to...")
                            .font(PBFont.heroTitle)
                            .foregroundStyle(PBColors.textPrimary)
                        Text("Select your goals and we'll find the right peptides")
                            .font(PBFont.bodyMedium)
                            .foregroundStyle(PBColors.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, PBSpacing.lg)

                    // Goal Grid
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: PBSpacing.md) {
                        ForEach(goals, id: \.name) { goal in
                            GoalCard(
                                name: goal.name,
                                icon: goal.icon,
                                color: goal.color,
                                isSelected: selectedGoals.contains(goal.name)
                            ) {
                                if selectedGoals.contains(goal.name) {
                                    selectedGoals.remove(goal.name)
                                } else {
                                    selectedGoals.insert(goal.name)
                                }
                            }
                        }
                    }
                    .padding(.horizontal)

                    // Search Button
                    if !selectedGoals.isEmpty {
                        Button {
                            // Navigate to results
                        } label: {
                            HStack {
                                Image(systemName: "magnifyingglass")
                                Text("Find Peptides (\(selectedGoals.count) goals)")
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(PBPrimaryButtonStyle())
                        .padding(.horizontal)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .animation(.spring(response: 0.4), value: selectedGoals.isEmpty)
                    }

                    Spacer(minLength: PBSpacing.xxl)
                }
            }
            .background(PBColors.deepSpaceNavy)
            .navigationTitle("Goal Search")
        }
    }
}

// MARK: - Goal Card

struct GoalCard: View {
    let name: String
    let icon: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: PBSpacing.md) {
                Image(systemName: icon)
                    .font(.title)
                    .foregroundStyle(isSelected ? .white : color)

                Text(name)
                    .font(PBFont.labelMedium)
                    .foregroundStyle(isSelected ? .white : PBColors.textPrimary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, PBSpacing.lg)
            .background(isSelected ? color.opacity(0.8) : PBColors.cardDark)
            .clipShape(RoundedRectangle(cornerRadius: PBRadius.lg))
            .overlay(
                RoundedRectangle(cornerRadius: PBRadius.lg)
                    .stroke(isSelected ? color : .clear, lineWidth: 2)
            )
            .scaleEffect(isSelected ? 1.02 : 1)
            .animation(.spring(response: 0.3), value: isSelected)
        }
    }
}

#Preview {
    GoalSearchView()
        .preferredColorScheme(.dark)
}
