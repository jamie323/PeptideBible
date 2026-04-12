import SwiftUI

struct EvidencePreviewView: View {
    @State private var animateMeters = false

    var body: some View {
        VStack(spacing: PBSpacing.xl) {
            Spacer()

            VStack(spacing: PBSpacing.sm) {
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 50))
                    .foregroundStyle(PBColors.bioGreen)

                Text("Evidence-Based")
                    .font(PBFont.screenTitle)
                    .foregroundStyle(PBColors.textPrimary)

                Text("Every peptide is scored based on real scientific evidence — from anecdotal reports to clinical trials")
                    .font(PBFont.bodyMedium)
                    .foregroundStyle(PBColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            // Evidence scale demo
            VStack(spacing: PBSpacing.lg) {
                EvidenceDemo(label: "Anecdotal", score: 15, delay: 0.2)
                EvidenceDemo(label: "Emerging Research", score: 40, delay: 0.4)
                EvidenceDemo(label: "Peer-Reviewed", score: 65, delay: 0.6)
                EvidenceDemo(label: "Clinical Trials", score: 85, delay: 0.8)
                EvidenceDemo(label: "FDA Approved", score: 98, delay: 1.0)
            }
            .padding(.horizontal, PBSpacing.xl)

            Spacer()
            Spacer()
        }
    }
}

struct EvidenceDemo: View {
    let label: String
    let score: Int
    let delay: TimeInterval

    @State private var appeared = false

    var body: some View {
        VStack(alignment: .leading, spacing: PBSpacing.xs) {
            Text(label)
                .font(PBFont.labelSmall)
                .foregroundStyle(PBColors.textSecondary)
            EvidenceMeterView(score: appeared ? score : 0, showLabel: false)
        }
        .opacity(appeared ? 1 : 0)
        .offset(x: appeared ? 0 : -20)
        .onAppear {
            withAnimation(.spring(response: 0.6).delay(delay)) {
                appeared = true
            }
        }
    }
}

#Preview {
    EvidencePreviewView()
        .background(PBColors.deepSpaceNavy)
}
