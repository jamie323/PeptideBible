import SwiftUI

// MARK: - KnowledgeLevelView (redesign v1, step 02)
// Implements `S02Knowledge` from Onboarding.jsx.

struct KnowledgeLevelView: View {
    @Binding var selected: String
    var onNext: () -> Void = {}
    var onBack: () -> Void = {}

    private struct Option: Identifiable {
        let id: String
        let name: String
        let subtitle: String
        let icon: String
        let color: Color
    }

    private var options: [Option] { [
        Option(id: "Beginner", name: "Beginner", subtitle: "Plain-English cards", icon: "book.fill", color: PB.Semantic.ok),
        Option(id: "Intermediate", name: "Intermediate", subtitle: "Scores, sources, tradeoffs", icon: "chart.bar.xaxis", color: PB.Accent.a300),
        Option(id: "Advanced", name: "Advanced", subtitle: "Mechanisms and frontier intel", icon: "brain.head.profile.fill", color: PB.Gold.g500)
    ] }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingStep(
                step: 2,
                label: "Depth",
                title: "Choose your starter.",
                onBack: onBack,
                onSkip: onNext
            ) {
                VStack(spacing: PB.Space.s3) {
                    ForEach(options) { option in
                        optionRow(option)
                    }
                }
            }
            PBOnboardingCTABar(
                primary: selected.isEmpty ? "Choose one" : "Continue",
                primaryDisabled: selected.isEmpty,
                onPrimary: onNext
            )
        }
    }

    private func optionRow(_ option: Option) -> some View {
        let isOn = selected == option.id
        return Button {
            selected = option.id
        } label: {
            HStack(spacing: PB.Space.s4) {
                ZStack {
                    Circle()
                        .fill(option.color.opacity(isOn ? 0.95 : 0.24))
                        .frame(width: 70, height: 70)
                        .shadow(color: option.color.opacity(isOn ? 0.42 : 0.16), radius: 16)
                    Circle()
                        .stroke(Color.white.opacity(0.18), lineWidth: 1)
                        .frame(width: 70, height: 70)
                    Image(systemName: option.icon)
                        .font(.system(size: 31, weight: .heavy))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundColor(isOn ? PB.Surface.bg0 : option.color)
                }

                VStack(alignment: .leading, spacing: 5) {
                    Text(option.name)
                        .font(PBType.title2)
                        .tracking(-0.3)
                        .foregroundColor(PB.Text.primary)
                    Text(option.subtitle)
                        .font(PBType.body)
                        .foregroundColor(PB.Text.secondary)
                        .lineLimit(2)
                }

                Spacer(minLength: 8)

                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(isOn ? PB.Semantic.ok : PB.Text.quaternary)
            }
            .padding(PB.Space.s4)
            .frame(maxWidth: .infinity, minHeight: 116, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: isOn
                                ? [option.color.opacity(0.30), PB.Surface.bg4]
                                : [PB.Surface.bg3, option.color.opacity(0.07)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                            .stroke(isOn ? option.color.opacity(0.78) : option.color.opacity(0.22), lineWidth: isOn ? 2 : 1)
                    )
                    .shadow(color: isOn ? option.color.opacity(0.22) : .clear, radius: 16)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    KnowledgeLevelView(selected: .constant("Intermediate"))
        .background(PB.Surface.bg1)
        .preferredColorScheme(.dark)
}
