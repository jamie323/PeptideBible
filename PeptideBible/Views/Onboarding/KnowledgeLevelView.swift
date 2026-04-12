import SwiftUI

struct KnowledgeLevelView: View {
    @Binding var selected: String

    private let levels = [
        ("Beginner", "Just getting started", "leaf.fill", PBColors.bioGreen),
        ("Intermediate", "I know the basics", "flame.fill", PBColors.electricBlue),
        ("Expert", "Deep knowledge", "brain.head.profile.fill", PBColors.moltenGold),
    ]

    var body: some View {
        VStack(spacing: PBSpacing.xl) {
            Spacer()

            VStack(spacing: PBSpacing.sm) {
                Text("How familiar are you\nwith peptides?")
                    .font(PBFont.screenTitle)
                    .foregroundStyle(PBColors.textPrimary)
                    .multilineTextAlignment(.center)

                Text("This helps us personalise your experience")
                    .font(PBFont.bodyMedium)
                    .foregroundStyle(PBColors.textSecondary)
            }

            VStack(spacing: PBSpacing.md) {
                ForEach(levels, id: \.0) { level in
                    Button {
                        withAnimation(.spring(response: 0.3)) { selected = level.0 }
                    } label: {
                        HStack(spacing: PBSpacing.md) {
                            Image(systemName: level.2)
                                .font(.title2)
                                .foregroundStyle(level.3)
                                .frame(width: 40)

                            VStack(alignment: .leading) {
                                Text(level.0)
                                    .font(PBFont.labelLarge)
                                    .foregroundStyle(PBColors.textPrimary)
                                Text(level.1)
                                    .font(PBFont.bodySmall)
                                    .foregroundStyle(PBColors.textSecondary)
                            }

                            Spacer()

                            Image(systemName: selected == level.0 ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(selected == level.0 ? PBColors.electricBlue : PBColors.textMuted)
                        }
                        .pbCard()
                    }
                }
            }
            .padding(.horizontal)

            Spacer()
            Spacer()
        }
    }
}
