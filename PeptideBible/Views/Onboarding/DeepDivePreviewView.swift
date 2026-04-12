import SwiftUI

struct DeepDivePreviewView: View {
    @State private var showCards = false

    var body: some View {
        VStack(spacing: PBSpacing.xl) {
            Spacer()

            VStack(spacing: PBSpacing.sm) {
                Text("Deep Dive on Every Peptide")
                    .font(PBFont.screenTitle)
                    .foregroundStyle(PBColors.textPrimary)
                    .multilineTextAlignment(.center)

                Text("Dosage, evidence, history, side effects, stacking — everything in one place")
                    .font(PBFont.bodyMedium)
                    .foregroundStyle(PBColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            // Preview card sections
            ScrollView {
                VStack(spacing: PBSpacing.sm) {
                    PreviewSection(icon: "syringe.fill", title: "Dosage Guide", detail: "250-500mcg, SubQ, Daily")
                    PreviewSection(icon: "chart.bar.fill", title: "Evidence Score", detail: "87/100 — Strong Evidence")
                    PreviewSection(icon: "person.3.fill", title: "Popularity", detail: "#1 Most Used — Trending Up")
                    PreviewSection(icon: "clock.fill", title: "History", detail: "Discovered 1991 in gastric juice")
                    PreviewSection(icon: "exclamationmark.triangle.fill", title: "Side Effects", detail: "Generally well-tolerated")
                    PreviewSection(icon: "square.stack.3d.up.fill", title: "Stacking", detail: "Commonly paired with TB-500")
                }
                .padding(.horizontal)
            }
            .frame(maxHeight: 350)

            Spacer()
        }
    }
}

struct PreviewSection: View {
    let icon: String
    let title: String
    let detail: String

    var body: some View {
        HStack(spacing: PBSpacing.md) {
            Image(systemName: icon)
                .foregroundStyle(PBColors.electricBlue)
                .frame(width: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(PBFont.labelSmall)
                    .foregroundStyle(PBColors.textPrimary)
                Text(detail)
                    .font(PBFont.bodySmall)
                    .foregroundStyle(PBColors.textSecondary)
            }
            Spacer()
        }
        .padding(PBSpacing.md)
        .background(PBColors.cardDark)
        .clipShape(RoundedRectangle(cornerRadius: PBRadius.md))
    }
}
