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
        let sub: String
        let icon: String
        let color: Color
    }

    private var options: [Option] { [
        Option(id: "Beginner", name: "Beginner", sub: "New to peptides — start with the basics", icon: "leaf", color: PB.Semantic.ok),
        Option(id: "Intermediate", name: "Intermediate", sub: "Familiar with a few compounds", icon: "drop", color: PB.Accent.a300),
        Option(id: "Expert", name: "Expert", sub: "Deep knowledge — give me the data", icon: "brain", color: PB.Gold.g500)
    ] }

    var body: some View {
        VStack(spacing: 0) {
            PBOnboardingChrome(step: 2, total: 11, label: "Knowledge", onBack: onBack, onSkip: onNext)
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text("How familiar are you\nwith peptides?")
                        .font(PBType.sans(30, weight: .semibold))
                        .tracking(-0.6)
                        .foregroundColor(PB.Text.primary)
                        .lineSpacing(1)
                    Text("This tunes the depth of context on every profile.")
                        .font(PBType.sans(14.5))
                        .foregroundColor(PB.Text.secondary)
                        .lineSpacing(2)

                    VStack(spacing: 10) {
                        ForEach(options) { option in
                            optionRow(option)
                        }
                    }
                    .padding(.top, 18)
                }
                .padding(.horizontal, 20)
                .padding(.top, 28)
                .padding(.bottom, 120)
            }
            .scrollIndicators(.hidden)
            PBOnboardingCTABar(primary: "Continue", onPrimary: onNext)
        }
    }

    private func optionRow(_ option: Option) -> some View {
        let isOn = selected == option.id
        return Button { selected = option.id } label: {
            HStack(spacing: 14) {
                Image(systemName: option.icon)
                    .font(.system(size: 18, weight: .regular))
                    .foregroundColor(option.color)
                    .frame(width: 40, height: 40)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(option.color.opacity(0.14))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(option.color.opacity(0.25), lineWidth: 1)
                            )
                    )
                VStack(alignment: .leading, spacing: 2) {
                    Text(option.name)
                        .font(PBType.sans(16, weight: .semibold))
                        .foregroundColor(PB.Text.primary)
                    Text(option.sub)
                        .font(PBType.sans(12.5))
                        .foregroundColor(PB.Text.secondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
                ZStack {
                    Circle()
                        .stroke(isOn ? PB.Accent.a300 : PB.Hairline.stronger, lineWidth: 1.5)
                        .frame(width: 22, height: 22)
                    if isOn {
                        Circle().fill(PB.Accent.a500).frame(width: 22, height: 22)
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundColor(PB.Surface.bg0)
                    }
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.lg)
                    .fill(isOn ? PB.Accent.bg : PB.Surface.bg3)
                    .overlay(
                        RoundedRectangle(cornerRadius: PB.Radius.lg)
                            .stroke(isOn ? PB.Accent.a500.opacity(0.45) : PB.Hairline.regular, lineWidth: 1)
                    )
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
