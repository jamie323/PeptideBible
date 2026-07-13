import SwiftUI

// MARK: - EvidencePreviewView (redesign v1, step 05)
// Implements `S05Evidence` — evidence bands teaching screen with 5 tiers.

struct EvidencePreviewView: View {
    var onNext: () -> Void = {}
    var onBack: () -> Void = {}
    @State private var selected: Set<String> = ["Proven", "Promising"]

    private let badges: [(String, String, Color)] = [
        ("Proven", "checkmark.seal.fill", PB.Semantic.ok),
        ("Promising", "chart.line.uptrend.xyaxis", PB.Accent.a300),
        ("Experimental", "flask.fill", PB.Semantic.warn),
        ("None", "minus.circle.fill", PB.Text.tertiary)
    ]

    var body: some View {
        VStack(spacing: 0) {
            OnboardingStep(
                step: 5,
                label: "Evidence",
                title: "What evidence do you care about?",
                subtitle: "Pick none, one, or all.",
                onBack: onBack,
                onSkip: onNext
            ) {
                VStack(spacing: PB.Space.s3) {
                    ForEach(badges, id: \.0) { title, icon, color in
                        selectableEvidenceBadge(title: title, icon: icon, color: color)
                    }
                }
            }
            PBOnboardingCTABar(primary: "Got it", onPrimary: onNext)
        }
    }

    private func selectableEvidenceBadge(title: String, icon: String, color: Color) -> some View {
        let isOn = selected.contains(title)
        return Button {
            if title == "None" {
                selected = isOn ? [] : ["None"]
            } else {
                selected.remove("None")
                if isOn {
                    selected.remove(title)
                } else {
                    selected.insert(title)
                }
            }
        } label: {
            HStack(spacing: PB.Space.s3) {
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .heavy))
                    .foregroundColor(color)
                    .frame(width: 52, height: 52)
                    .background(Circle().fill(color.opacity(0.16)))
                Text(title)
                    .font(PBType.title2)
                    .foregroundColor(.white)
                Spacer()
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 23, weight: .heavy))
                    .foregroundColor(isOn ? color : PB.Text.primary)
            }
            .padding(PB.Space.s4)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.xl)
                    .fill(isOn ? color.opacity(0.16) : PB.Surface.bg3)
                    .overlay(
                        RoundedRectangle(cornerRadius: PB.Radius.xl)
                            .stroke(isOn ? color.opacity(0.62) : PB.Hairline.regular, lineWidth: isOn ? 2 : 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    EvidencePreviewView()
        .background(PB.Surface.bg1)
        .preferredColorScheme(.dark)
}
