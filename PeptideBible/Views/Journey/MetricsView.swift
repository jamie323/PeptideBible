import SwiftUI
import SwiftData

struct MetricsView: View {
    @Query(sort: \HealthMetric.date, order: .reverse) private var metrics: [HealthMetric]

    private let metricTypes = [
        ("Energy", "bolt.fill", PBColors.moltenGold),
        ("Mood", "face.smiling.fill", PBColors.bioGreen),
        ("Recovery", "bandage.fill", PBColors.electricBlue),
        ("Sleep", "moon.fill", Color.indigo),
        ("Skin", "sparkles", PBColors.neonCyan),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: PBSpacing.lg) {
                // Quick log today
                VStack(alignment: .leading, spacing: PBSpacing.md) {
                    Text("How are you feeling today?")
                        .font(PBFont.labelLarge)
                        .foregroundStyle(PBColors.textPrimary)

                    ForEach(metricTypes, id: \.0) { metric in
                        MetricSliderRow(
                            name: metric.0,
                            icon: metric.1,
                            color: metric.2
                        )
                    }

                    Button {
                        // Log metrics
                    } label: {
                        Text("Save Today's Metrics")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PBPrimaryButtonStyle())
                }
                .pbCard()
                .padding(.horizontal)

                // Correlation graph placeholder
                VStack(alignment: .leading, spacing: PBSpacing.md) {
                    Text("Trends")
                        .font(PBFont.sectionTitle)
                        .foregroundStyle(PBColors.textPrimary)

                    // Placeholder chart
                    ZStack {
                        RoundedRectangle(cornerRadius: PBRadius.md)
                            .fill(PBColors.cardDark)
                            .frame(height: 200)

                        VStack(spacing: PBSpacing.sm) {
                            Image(systemName: "chart.xyaxis.line")
                                .font(.system(size: 40))
                                .foregroundStyle(PBColors.textMuted)
                            Text("Log metrics for 3+ days to see trends")
                                .font(PBFont.bodySmall)
                                .foregroundStyle(PBColors.textMuted)
                        }
                    }
                }
                .padding(.horizontal)

                Spacer(minLength: PBSpacing.xxl)
            }
            .padding(.top)
        }
        .background(PBColors.deepSpaceNavy)
        .navigationTitle("Metrics")
    }
}

struct MetricSliderRow: View {
    let name: String
    let icon: String
    let color: Color
    @State private var value: Double = 3

    var body: some View {
        VStack(spacing: PBSpacing.xs) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(color)
                    .frame(width: 24)
                Text(name)
                    .font(PBFont.labelSmall)
                    .foregroundStyle(PBColors.textPrimary)
                Spacer()
                Text("\(Int(value))/5")
                    .font(PBFont.labelSmall)
                    .foregroundStyle(color)
            }
            Slider(value: $value, in: 1...5, step: 1)
                .tint(color)
        }
    }
}
