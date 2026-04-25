import SwiftUI

// MARK: - EvidencePreviewView (redesign v1, step 05)
// Implements `S05Evidence` — evidence bands teaching screen with 5 tiers.

struct EvidencePreviewView: View {
    var onNext: () -> Void = {}
    var onBack: () -> Void = {}

    private struct Band: Identifiable {
        let id = UUID()
        let name: String
        let sub: String
        let pct: Int
        let color: Color
    }

    private var bands: [Band] { [
        Band(name: "Anecdotal", sub: "Forum reports, case series", pct: 22, color: PB.Text.tertiary),
        Band(name: "Limited", sub: "Small open-label studies", pct: 38, color: PB.Semantic.warn),
        Band(name: "Moderate", sub: "Peer-reviewed trials, mixed outcomes", pct: 62, color: PB.Accent.a300),
        Band(name: "Strong", sub: "Multiple RCTs, meta-analyses", pct: 88, color: PB.Semantic.ok),
        Band(name: "Clinical", sub: "FDA-approved indication", pct: 96, color: PB.Semantic.ok)
    ] }

    var body: some View {
        VStack(spacing: 0) {
            PBOnboardingChrome(step: 5, total: 11, label: "Evidence", onBack: onBack, onSkip: onNext)
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Image(systemName: "shield.checkered")
                        .font(.system(size: 22))
                        .foregroundColor(PB.Semantic.ok)
                        .padding(10)
                        .background(
                            Circle()
                                .fill(PB.Semantic.okBg)
                                .overlay(Circle().stroke(PB.Semantic.ok.opacity(0.30), lineWidth: 1))
                        )
                        .padding(.bottom, 10)

                    Text("Know what's solid,\nearly, or speculative.")
                        .font(PBType.sans(30, weight: .semibold))
                        .tracking(-0.6)
                        .foregroundColor(PB.Text.primary)
                        .lineSpacing(1)
                    Text("Every profile carries a numeric evidence score and a labelled band — so you can separate early signals from clinical support at a glance.")
                        .font(PBType.sans(14.5))
                        .foregroundColor(PB.Text.secondary)
                        .lineSpacing(2)

                    VStack(spacing: 14) {
                        ForEach(bands) { band in
                            bandRow(band)
                        }
                    }
                    .padding(.top, 20)
                }
                .padding(.horizontal, 20)
                .padding(.top, 28)
                .padding(.bottom, 120)
            }
            .scrollIndicators(.hidden)
            PBOnboardingCTABar(primary: "Got it", onPrimary: onNext)
        }
    }

    private func bandRow(_ band: Band) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(band.name.uppercased())
                    .font(PBType.mono(11, weight: .semibold))
                    .tracking(1.4)
                    .foregroundColor(band.color)
                Text(band.sub)
                    .font(PBType.sans(11.5))
                    .foregroundColor(PB.Text.tertiary)
                    .padding(.leading, 6)
                Spacer()
                Text("\(band.pct)")
                    .font(PBType.mono(11))
                    .foregroundColor(PB.Text.secondary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.05)).frame(height: 6)
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [band.color.opacity(0.4), band.color],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * CGFloat(band.pct) / 100, height: 6)
                }
            }
            .frame(height: 6)
        }
    }
}

#Preview {
    EvidencePreviewView()
        .background(PB.Surface.bg1)
        .preferredColorScheme(.dark)
}
