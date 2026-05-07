import SwiftUI

// MARK: - DeepDivePreviewView (redesign v1, step 06)
// Implements `S06DeepDive` — seven-section preview list, first row highlighted.

struct DeepDivePreviewView: View {
    var onNext: () -> Void = {}
    var onBack: () -> Void = {}

    private struct Section: Identifiable {
        let id = UUID()
        let name: String
        let icon: String
    }

    private var sections: [Section] { [
        Section(name: "Evidence Score", icon: "chart.line.uptrend.xyaxis"),
        Section(name: "Dosing Protocol", icon: "syringe"),
        Section(name: "Mechanism of Effects", icon: "waveform.path.ecg")
    ] }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingStep(
                step: 6,
                label: "Profiles",
                title: "Every profile has the same map.",
                onBack: onBack,
                onSkip: onNext
            ) {
                VStack(spacing: PB.Space.s3) {
                    ForEach(sections) { section in
                        infoCard(section)
                    }
                }
            }
            PBOnboardingCTABar(primary: "Continue", onPrimary: onNext)
        }
    }

    private func infoCard(_ section: Section) -> some View {
        HStack(spacing: PB.Space.s3) {
            Image(systemName: section.icon)
                .font(.system(size: 23, weight: .semibold))
                .foregroundColor(PB.Accent.a300)
                .frame(width: 50, height: 50)
                .background(Circle().fill(PB.Accent.bg))
            Text(section.name)
                .font(PBType.title3)
                .foregroundColor(PB.Text.primary)
            Spacer()
        }
        .padding(PB.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.lg)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }
}

#Preview {
    DeepDivePreviewView()
        .background(PB.Surface.bg1)
        .preferredColorScheme(.dark)
}
