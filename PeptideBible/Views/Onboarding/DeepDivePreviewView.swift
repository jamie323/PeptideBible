import SwiftUI

struct DeepDivePreviewView: View {
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: PBSpacing.xl) {
                VStack(spacing: PBSpacing.sm) {
                    Text("Go deeper when you want")
                        .font(PBFont.sectionTitle)
                        .foregroundStyle(PBColors.textPrimary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, PBSpacing.lg)
                        .fixedSize(horizontal: false, vertical: true)

                    Text("One screen. The essentials.")
                        .font(PBFont.bodyMedium)
                        .foregroundStyle(PBColors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, PBSpacing.lg)
                }
                .padding(.top, PBSpacing.xxl)

                VStack(spacing: PBSpacing.sm) {
                    PreviewSection(icon: "chart.bar.fill", title: "Evidence", detail: "How strong the signal looks")
                    PreviewSection(icon: "syringe.fill", title: "Usage", detail: "Route and timing notes")
                    PreviewSection(icon: "clock.fill", title: "Background", detail: "Why it matters")
                    PreviewSection(icon: "square.stack.3d.up.fill", title: "Related", detail: "What to compare next")
                }
                .padding(.horizontal)
                .padding(.bottom, PBSpacing.xxl)
            }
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
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
        }
        .padding(PBSpacing.md)
        .background(PBColors.cardDark)
        .clipShape(RoundedRectangle(cornerRadius: PBRadius.md))
    }
}
