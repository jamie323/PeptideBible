import SwiftUI

// MARK: - EvidencePreviewView (redesign v1, step 05)
// Implements `S05Evidence` — evidence bands teaching screen with 5 tiers.

struct EvidencePreviewView: View {
    var onNext: () -> Void = {}
    var onBack: () -> Void = {}

    private let badges: [(String, String, Color)] = [
        ("Proven", "checkmark.seal.fill", PB.Semantic.ok),
        ("Promising", "chart.line.uptrend.xyaxis", PB.Accent.a300),
        ("Experimental", "flask.fill", PB.Semantic.warn)
    ]

    var body: some View {
        VStack(spacing: 0) {
            OnboardingStep(
                step: 5,
                label: "Evidence",
                title: "Know what's proven vs experimental.",
                onBack: onBack,
                onSkip: onNext
            ) {
                VStack(spacing: PB.Space.s3) {
                    ForEach(badges, id: \.0) { title, icon, color in
                        EvidenceBadge(title: title, icon: icon, color: color)
                    }
                }
            }
            PBOnboardingCTABar(primary: "Got it", onPrimary: onNext)
        }
    }
}

#Preview {
    EvidencePreviewView()
        .background(PB.Surface.bg1)
        .preferredColorScheme(.dark)
}
