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
            VStack(spacing: PB.Space.s6) {
                VStack(alignment: .leading, spacing: PB.Space.s4) {
                    Text("DAILY CHECK-IN")
                        .font(.system(size: 11, weight: .black, design: .monospaced))
                        .tracking(1.5)
                        .foregroundStyle(PB.Section.journeyEmerald)

                    Text("How are you feeling today?")
                        .font(PBType.sans(17, weight: .semibold, relativeTo: .body))
                        .foregroundStyle(PB.Text.primary)

                    Text("A quick score across energy, mood, recovery, sleep, and skin gives Journey a better daily picture.")
                        .font(PBType.bodySmall)
                        .foregroundStyle(PB.Text.secondary)

                    MetricSliderRow(name: "Energy", icon: "bolt.fill", color: PB.Gold.g500, value: $energy)
                    MetricSliderRow(name: "Mood", icon: "face.smiling.fill", color: PB.Semantic.ok, value: $mood)
                    MetricSliderRow(name: "Recovery", icon: "bandage.fill", color: PB.Section.electricBlue, value: $recovery)
                    MetricSliderRow(name: "Sleep", icon: "moon.fill", color: .indigo, value: $sleep)
                    MetricSliderRow(name: "Skin", icon: "sparkles", color: PB.Section.neonCyan, value: $skin)

                    Button {
                        saveMetrics()
                    } label: {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text(justSaved ? "Saved!" : "Save Today's Metrics")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PBPrimaryButtonStyle(gradient: PB.Gradient.journey, glow: .emeraldGlow))
                }
                .pbCard(accent: PB.Section.journeyEmerald)
                .padding(.horizontal)

                VStack(alignment: .leading, spacing: PB.Space.s4) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Recent Check-ins")
                            .font(PBType.title2)
                            .foregroundStyle(PB.Text.primary)
                        Text("Your latest daily entries, kept lightweight and easy to scan.")
                            .font(PBType.sans(13, relativeTo: .footnote))
                            .foregroundStyle(PB.Text.secondary)
                    }

                    if metrics.isEmpty {
                        ZStack {
                            RoundedRectangle(cornerRadius: PB.Radius.compact)
                                .fill(PB.Section.cardDark)
                                .frame(height: 200)

                            VStack(spacing: PB.Space.s2) {
                                Image(systemName: "chart.xyaxis.line")
                                    .font(.system(size: 40))
                                    .foregroundStyle(PB.Text.tertiary)
                                Text("Log metrics for a few days to build a trend line")
                                    .font(PBType.sans(13, relativeTo: .footnote))
                                    .foregroundStyle(PB.Text.tertiary)
                            }
                        }
                    } else {
                        VStack(spacing: PB.Space.s2) {
                            ForEach(metrics.prefix(7)) { m in
                                HStack {
                                    Text(m.date.formatted(.dateTime.month(.abbreviated).day()))
                                        .font(PBType.sans(13, weight: .semibold, relativeTo: .footnote))
                                        .foregroundStyle(PB.Text.secondary)
                                        .frame(width: 64, alignment: .leading)
                                    MetricDot(label: "E", value: m.energy, color: PB.Gold.g500)
                                    MetricDot(label: "M", value: m.mood, color: PB.Semantic.ok)
                                    MetricDot(label: "R", value: m.recovery, color: PB.Section.electricBlue)
                                    MetricDot(label: "S", value: m.sleepQuality, color: .indigo)
                                    MetricDot(label: "Sk", value: m.skin, color: PB.Section.neonCyan)
                                    Spacer()
                                }
                                .padding(.horizontal, PB.Space.s4)
                                .padding(.vertical, PB.Space.s2)
                                .background(PB.Section.cardDark)
                                .clipShape(RoundedRectangle(cornerRadius: PB.Radius.compact))
                            }
                        }
                    }
                }
                .padding(.horizontal)

                Spacer(minLength: PB.Space.s9)
            }
            .padding(.top)
        }
        .background(PB.Section.deepSpaceNavy)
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
        VStack(spacing: PB.Space.s1) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(color)
                    .frame(width: 24)
                Text(name)
                    .font(PBType.sans(13, weight: .semibold, relativeTo: .footnote))
                    .foregroundStyle(PB.Text.primary)
                Spacer()
                Text("\(Int(value))/5")
                    .font(PBType.sans(13, weight: .semibold, relativeTo: .footnote))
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
                .font(PBType.micro)
                .foregroundStyle(PB.Text.tertiary)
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
