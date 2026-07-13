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
        Section(name: "Label & Safety Context", icon: "doc.text.magnifyingglass"),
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
                    profilePreview
                    ForEach(sections) { section in
                        infoCard(section)
                    }
                }
            }
            PBOnboardingCTABar(primary: "Continue", onPrimary: onNext)
        }
    }

    private var profilePreview: some View {
        VStack(alignment: .leading, spacing: PB.Space.s3) {
            HStack(spacing: PB.Space.s3) {
                PeptideOrb(peptide: PeptideCatalog.build().first { $0.slug == "retatrutide" } ?? PeptideCatalog.build()[0], size: 70)
                VStack(alignment: .leading, spacing: 4) {
                    Text("RETATRUTIDE")
                        .font(PBType.mono(12, weight: .heavy))
                        .tracking(1.8)
                        .foregroundColor(PB.Gold.g500)
                    Text("What it does first.")
                        .font(PBType.title2)
                        .foregroundColor(.white)
                    Text("Then evidence, safety, source context.")
                        .font(PBType.bodySmall)
                        .foregroundColor(PB.Text.primary)
                }
            }
            HStack(spacing: PB.Space.s2) {
                previewChip("Evidence", PB.Semantic.ok)
                previewChip("Sources", PB.Accent.a300)
                previewChip("Safety", PB.Semantic.warn)
            }
        }
        .padding(PB.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.xl)
                .fill(
                    LinearGradient(
                        colors: [PB.Gold.g500.opacity(0.17), PB.Accent.a700.opacity(0.15), PB.Surface.bg3],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.xl).stroke(PB.Gold.g500.opacity(0.32), lineWidth: 1))
        )
    }

    private func previewChip(_ title: String, _ color: Color) -> some View {
        Text(title)
            .font(PBType.sans(12, weight: .heavy))
            .foregroundColor(color)
            .frame(maxWidth: .infinity)
            .frame(height: 34)
            .background(Capsule().fill(color.opacity(0.14)))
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
                .foregroundColor(.white)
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
