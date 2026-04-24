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
                Text("How familiar are you?")
                    .font(PBFont.screenTitle)
                    .foregroundStyle(PBColors.textPrimary)
                    .multilineTextAlignment(.center)

                Text("We’ll tune the app to your level.")
                    .font(PBFont.bodySmall)
                    .foregroundStyle(PBColors.textSecondary)
            }

            VStack(spacing: PBSpacing.md) {
                ForEach(levels, id: \.0) { level in
                    Button {
                        withAnimation(.spring(response: 0.3)) { selected = level.0 }
                    } label: {
                        HStack(spacing: PBSpacing.md) {
                            Image(systemName: level.2)
                                .font(.system(size: 24, weight: .bold))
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
                                .foregroundStyle(selected == level.0 ? level.3 : PBColors.textMuted)
                        }
                        .padding(.vertical, PBSpacing.xs)
                        .background(selected == level.0 ? PBColors.cardDarkElevated : PBColors.cardDark)
                        .clipShape(RoundedRectangle(cornerRadius: PBRadius.xl))
                        .overlay(
                            RoundedRectangle(cornerRadius: PBRadius.xl)
                                .stroke(selected == level.0 ? level.3.opacity(0.8) : Color.white.opacity(0.08), lineWidth: 1.5)
                        )
                        .pbShadow(selected == level.0 ? .subtle : .medium)
                    }
                }
            }
            .padding(.horizontal)

            Spacer()
            Spacer()
        }
    }
}
