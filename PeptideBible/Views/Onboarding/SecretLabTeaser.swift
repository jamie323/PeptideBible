import SwiftUI

// MARK: - SecretLabTeaser (redesign v1, step 09)
// Implements `S09SecretLab` — gold-accented research watchlist preview with
// dashed privacy note, primary + secondary CTAs.

struct SecretLabTeaser: View {
    @Binding var interested: Bool
    var onNext: () -> Void = {}
    var onBack: () -> Void = {}

    private let items: [String] = [
        "Next-gen GLP-1 triple agonists",
        "Cognitive peptides beyond Semax",
        "Early-stage longevity research",
        "Weekly research-watch digest"
    ]

    var body: some View {
        VStack(spacing: 0) {
            PBOnboardingChrome(step: 9, total: 11, label: "Secret Lab", onBack: onBack, onSkip: onNext)
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Image(systemName: "flask")
                        .font(.system(size: 20))
                        .foregroundColor(PB.Gold.g500)
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(PB.Gold.bg)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(PB.Gold.g500.opacity(0.30), lineWidth: 1)
                                )
                        )
                        .padding(.bottom, 8)

                    HStack(spacing: 6) {
                        Circle().fill(PB.Gold.g500).frame(width: 5, height: 5)
                        Text("SECRET LAB · PREMIUM").pbMicro(color: PB.Gold.g500).tracking(1.2)
                    }
                    Text("Want the full\nresearch watchlist?")
                        .font(PBType.sans(30, weight: .semibold))
                        .tracking(-0.6)
                        .foregroundColor(PB.Text.primary)
                        .lineSpacing(1)
                        .padding(.top, 4)
                    Text("Emerging compounds, pipeline updates, and research themes — curated weekly. Part of Bible Pass.")
                        .font(PBType.sans(14.5))
                        .foregroundColor(PB.Text.secondary)
                        .lineSpacing(2)

                    VStack(spacing: 0) {
                        ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
                            itemRow(item, isLast: idx == items.count - 1)
                        }
                    }
                    .padding(.top, 18)

                    noteCallout.padding(.top, 16)
                }
                .padding(.horizontal, 20)
                .padding(.top, 28)
                .padding(.bottom, 120)
            }
            .scrollIndicators(.hidden)
            PBOnboardingCTABar(
                primary: "Keep me posted",
                secondary: "Not interested",
                onPrimary: { interested = true; onNext() },
                onSecondary: { interested = false; onNext() }
            )
        }
    }

    private func itemRow(_ text: String, isLast: Bool) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(PB.Gold.g500)
                .frame(width: 20)
            Text(text)
                .font(PBType.sans(13.5))
                .foregroundColor(PB.Text.secondary)
            Spacer()
        }
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) {
            if !isLast { Rectangle().fill(PB.Hairline.regular).frame(height: 1) }
        }
    }

    private var noteCallout: some View {
        Text("No purchase now — we'll remind you on the home screen.")
            .font(PBType.sans(12))
            .foregroundColor(PB.Text.tertiary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.md)
                    .fill(Color.white.opacity(0.02))
                    .overlay(
                        RoundedRectangle(cornerRadius: PB.Radius.md)
                            .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                            .foregroundColor(PB.Hairline.stronger)
                    )
            )
    }
}

#Preview {
    SecretLabTeaser(interested: .constant(false))
        .background(PB.Surface.bg1)
        .preferredColorScheme(.dark)
}
