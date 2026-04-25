import SwiftUI

struct JourneyPreviewView: View {
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: PBSpacing.xl) {
                VStack(spacing: PBSpacing.sm) {
                    Image(systemName: "heart.text.clipboard.fill")
                        .font(.system(size: 50))
                        .foregroundStyle(PBColors.journeyEmerald)

                    Text("Track what you try")
                        .font(PBFont.sectionTitle)
                        .foregroundStyle(PBColors.textPrimary)
                        .multilineTextAlignment(.center)

                    Text("Keep doses, reminders, and check-ins in one place.")
                        .font(PBFont.bodyMedium)
                        .foregroundStyle(PBColors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, PBSpacing.lg)
                }
                .padding(.top, PBSpacing.xxl)

                VStack(spacing: PBSpacing.sm) {
                    JourneyFeatureRow(icon: "syringe.fill", title: "Dose Diary", subtitle: "Log each dose", delay: 0.1)
                    JourneyFeatureRow(icon: "bell.badge.fill", title: "Reminders", subtitle: "Stay on schedule", delay: 0.2)
                    JourneyFeatureRow(icon: "chart.line.uptrend.xyaxis", title: "Check-ins", subtitle: "Track daily signals", delay: 0.3)
                }
                .padding(.horizontal)
                .padding(.bottom, PBSpacing.xxl)
            }
        }
    }
}

struct JourneyFeatureRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let delay: TimeInterval
    @State private var appeared = false

    var body: some View {
        HStack(spacing: PBSpacing.md) {
            Image(systemName: icon)
                .foregroundStyle(PBColors.neonCyan)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(PBFont.labelSmall)
                    .foregroundStyle(PBColors.textPrimary)
                Text(subtitle)
                    .font(PBFont.bodySmall)
                    .foregroundStyle(PBColors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()
        }
        .padding(PBSpacing.sm)
        .background(PBColors.cardDark)
        .clipShape(RoundedRectangle(cornerRadius: PBRadius.md))
        .opacity(appeared ? 1 : 0)
        .offset(x: appeared ? 0 : -15)
        .onAppear {
            withAnimation(.spring(response: 0.5).delay(delay)) {
                appeared = true
            }
        }
    }
}

#Preview {
    JourneyPreviewView()
        .background(PBColors.deepSpaceNavy)
}
