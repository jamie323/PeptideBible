import SwiftUI

// MARK: - DeepDivePreviewView (redesign v1, step 06)
// Implements `S06DeepDive` — seven-section preview list, first row highlighted.

struct DeepDivePreviewView: View {
    var onNext: () -> Void = {}
    var onBack: () -> Void = {}

    private struct Section: Identifiable {
        let id = UUID()
        let name: String
        let sub: String
        let icon: String
    }

    private var sections: [Section] { [
        Section(name: "Evidence Score", sub: "Numeric score + band", icon: "chart.line.uptrend.xyaxis"),
        Section(name: "Dosing Protocol", sub: "Titration, route, cadence", icon: "syringe"),
        Section(name: "Mechanism & Effects", sub: "How it works, what it does", icon: "waveform"),
        Section(name: "Category Momentum", sub: "Tracking, saves, ranking", icon: "person.2"),
        Section(name: "Background", sub: "Timeline and research history", icon: "doc.text.magnifyingglass"),
        Section(name: "Considerations", sub: "Reported side-effects by frequency", icon: "shield"),
        Section(name: "Related Compounds", sub: "What to compare next", icon: "square.stack.3d.up")
    ] }

    var body: some View {
        VStack(spacing: 0) {
            PBOnboardingChrome(step: 6, total: 11, label: "Profile", onBack: onBack, onSkip: onNext)
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Each profile goes\nseven layers deep.")
                        .font(PBType.sans(30, weight: .semibold))
                        .tracking(-0.6)
                        .foregroundColor(PB.Text.primary)
                        .lineSpacing(1)
                    Text("Research, history, related compounds, and practical notes — one place, one scroll.")
                        .font(PBType.sans(14.5))
                        .foregroundColor(PB.Text.secondary)
                        .lineSpacing(2)

                    VStack(spacing: 6) {
                        ForEach(Array(sections.enumerated()), id: \.element.id) { idx, s in
                            row(section: s, isFirst: idx == 0, index: idx)
                        }
                    }
                    .padding(.top, 20)
                }
                .padding(.horizontal, 20)
                .padding(.top, 28)
                .padding(.bottom, 120)
            }
            .scrollIndicators(.hidden)
            PBOnboardingCTABar(primary: "Continue", onPrimary: onNext)
        }
    }

    private func row(section: Section, isFirst: Bool, index: Int) -> some View {
        HStack(spacing: 14) {
            Image(systemName: section.icon)
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(isFirst ? PB.Accent.a300 : PB.Text.tertiary)
                .frame(width: 36, alignment: .center)
            VStack(alignment: .leading, spacing: 1) {
                Text(section.name)
                    .font(PBType.sans(14, weight: .semibold))
                    .foregroundColor(PB.Text.primary)
                Text(section.sub)
                    .font(PBType.sans(11.5))
                    .foregroundColor(PB.Text.tertiary)
            }
            Spacer()
            Text(String(format: "%02d", index + 1))
                .font(PBType.mono(9))
                .tracking(1.2)
                .foregroundColor(PB.Text.quaternary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isFirst ? PB.Accent.bg : Color.clear)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isFirst ? PB.Accent.a500.opacity(0.30) : PB.Hairline.regular, lineWidth: 1)
                )
        )
    }
}

#Preview {
    DeepDivePreviewView()
        .background(PB.Surface.bg1)
        .preferredColorScheme(.dark)
}
