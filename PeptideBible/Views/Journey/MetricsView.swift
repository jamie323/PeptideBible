import SwiftUI
import SwiftData

struct MetricsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \HealthMetric.date, order: .reverse) private var metrics: [HealthMetric]

    @State private var energy: Double = 3
    @State private var mood: Double = 3
    @State private var recovery: Double = 3
    @State private var sleep: Double = 3
    @State private var skin: Double = 3
    @State private var justSaved = false

    var body: some View {
        ScrollView {
            VStack(spacing: PBSpacing.lg) {
                VStack(alignment: .leading, spacing: PBSpacing.md) {
                    Text("DAILY CHECK-IN")
                        .font(.system(size: 11, weight: .black, design: .monospaced))
                        .tracking(1.5)
                        .foregroundStyle(PBColors.journeyEmerald)

                    Text("How are you feeling today?")
                        .font(PBFont.labelLarge)
                        .foregroundStyle(PBColors.textPrimary)

                    Text("A quick score across energy, mood, recovery, sleep, and skin gives Journey a better daily picture.")
                        .font(PBFont.bodyMedium)
                        .foregroundStyle(PBColors.textSecondary)

                    MetricSliderRow(name: "Energy", icon: "bolt.fill", color: PBColors.moltenGold, value: $energy)
                    MetricSliderRow(name: "Mood", icon: "face.smiling.fill", color: PBColors.bioGreen, value: $mood)
                    MetricSliderRow(name: "Recovery", icon: "bandage.fill", color: PBColors.electricBlue, value: $recovery)
                    MetricSliderRow(name: "Sleep", icon: "moon.fill", color: .indigo, value: $sleep)
                    MetricSliderRow(name: "Skin", icon: "sparkles", color: PBColors.neonCyan, value: $skin)

                    Button {
                        saveMetrics()
                    } label: {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text(justSaved ? "Saved!" : "Save Today's Metrics")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PBPrimaryButtonStyle(gradient: PBColors.journeyGradient, glow: .emeraldGlow))
                }
                .pbCard(accent: PBColors.journeyEmerald)
                .padding(.horizontal)

                VStack(alignment: .leading, spacing: PBSpacing.md) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Recent Check-ins")
                            .font(PBFont.sectionTitle)
                            .foregroundStyle(PBColors.textPrimary)
                        Text("Your latest daily entries, kept lightweight and easy to scan.")
                            .font(PBFont.bodySmall)
                            .foregroundStyle(PBColors.textSecondary)
                    }

                    if metrics.isEmpty {
                        ZStack {
                            RoundedRectangle(cornerRadius: PBRadius.md)
                                .fill(PBColors.cardDark)
                                .frame(height: 200)

                            VStack(spacing: PBSpacing.sm) {
                                Image(systemName: "chart.xyaxis.line")
                                    .font(.system(size: 40))
                                    .foregroundStyle(PBColors.textMuted)
                                Text("Log metrics for a few days to build a trend line")
                                    .font(PBFont.bodySmall)
                                    .foregroundStyle(PBColors.textMuted)
                            }
                        }
                    } else {
                        VStack(spacing: PBSpacing.sm) {
                            ForEach(metrics.prefix(7)) { m in
                                HStack {
                                    Text(m.date.formatted(.dateTime.month(.abbreviated).day()))
                                        .font(PBFont.labelSmall)
                                        .foregroundStyle(PBColors.textSecondary)
                                        .frame(width: 64, alignment: .leading)
                                    MetricDot(label: "E", value: m.energy, color: PBColors.moltenGold)
                                    MetricDot(label: "M", value: m.mood, color: PBColors.bioGreen)
                                    MetricDot(label: "R", value: m.recovery, color: PBColors.electricBlue)
                                    MetricDot(label: "S", value: m.sleepQuality, color: .indigo)
                                    MetricDot(label: "Sk", value: m.skin, color: PBColors.neonCyan)
                                    Spacer()
                                }
                                .padding(.horizontal, PBSpacing.md)
                                .padding(.vertical, PBSpacing.sm)
                                .background(PBColors.cardDark)
                                .clipShape(RoundedRectangle(cornerRadius: PBRadius.md))
                            }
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
        .onAppear(perform: loadTodayMetric)
    }

    private func saveMetrics() {
        let countBefore = (try? modelContext.fetchCount(FetchDescriptor<HealthMetric>())) ?? 0

        JourneyStore.upsertMetric(
            energy: Int(energy),
            mood: Int(mood),
            recovery: Int(recovery),
            sleepQuality: Int(sleep),
            skin: Int(skin),
            modelContext: modelContext
        )

        withAnimation { justSaved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation { justSaved = false }
        }

        if countBefore == 0 {
            CelebrationManager.shared.trigger(.firstMetricLog)
        }
    }

    private func loadTodayMetric() {
        guard let metric = JourneyStore.metricForDay(.now, modelContext: modelContext) else { return }
        energy = Double(metric.energy ?? 3)
        mood = Double(metric.mood ?? 3)
        recovery = Double(metric.recovery ?? 3)
        sleep = Double(metric.sleepQuality ?? 3)
        skin = Double(metric.skin ?? 3)
    }
}

struct MetricSliderRow: View {
    let name: String
    let icon: String
    let color: Color
    @Binding var value: Double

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

private struct MetricDot: View {
    let label: String
    let value: Int?
    let color: Color

    var body: some View {
        VStack(spacing: 2) {
            Text(label)
                .font(PBFont.labelMicro)
                .foregroundStyle(PBColors.textMuted)
            ZStack {
                Circle()
                    .fill(color.opacity(valueOpacity))
                    .frame(width: 22, height: 22)
                Text(value.map { "\($0)" } ?? "-")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white)
            }
        }
    }

    private var valueOpacity: Double {
        guard let v = value else { return 0.15 }
        return 0.3 + Double(v) / 5 * 0.7
    }
}
