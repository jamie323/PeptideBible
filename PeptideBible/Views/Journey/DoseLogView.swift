import SwiftUI
import SwiftData

struct DoseLogView: View {
    @Query(sort: \DoseLog.timestamp, order: .reverse) private var doseLogs: [DoseLog]
    private var groupedLogs: [(date: Date, logs: [DoseLog])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: doseLogs) { log in
            calendar.startOfDay(for: log.timestamp)
        }
        return grouped.keys
            .sorted(by: >)
            .map { date in
                (
                    date,
                    (grouped[date] ?? []).sorted { $0.timestamp > $1.timestamp }
                )
            }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: PB.Space.s6) {
                CalendarHeatMapView(doseLogs: doseLogs)
                    .padding(.horizontal)

                VStack(alignment: .leading, spacing: PB.Space.s4) {
                    Text("Recent Logs")
                        .font(PBType.sans(17, weight: .heavy, relativeTo: .headline))
                        .foregroundStyle(PB.Text.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                        .padding(.horizontal)

                    if doseLogs.isEmpty {
                        VStack(spacing: PB.Space.s4) {
                            Image(systemName: "list.clipboard")
                                .font(.system(size: 40))
                                .foregroundStyle(PB.Text.tertiary)
                            Text("No doses logged yet")
                                .font(PBType.bodySmall)
                                .foregroundStyle(PB.Text.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, PB.Space.s7)
                    } else {
                        VStack(spacing: PB.Space.s4) {
                            ForEach(groupedLogs, id: \.date) { group in
                                VStack(alignment: .leading, spacing: PB.Space.s2) {
                                    HStack {
                                        Label(diaryHeaderLabel(group.date), systemImage: "calendar")
                                            .font(PBType.sans(12.5, weight: .semibold, relativeTo: .footnote))
                                            .foregroundStyle(PB.Section.electricBlue)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.78)
                                        Spacer()
                                        Text("\(group.logs.count) \(group.logs.count == 1 ? "log" : "logs")")
                                            .font(PBType.micro)
                                            .foregroundStyle(PB.Text.tertiary)
                                            .lineLimit(1)
                                    }
                                    .padding(.horizontal, 2)

                                    ForEach(group.logs) { log in
                                        DoseLogRow(log: log, showsFullDate: false)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
            }
            .padding(.top)
        }
        .background(PB.Section.deepSpaceNavy)
        .navigationTitle("Dose Diary")
    }

    private func diaryHeaderLabel(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Today — \(date.formatted(.dateTime.month(.abbreviated).day().year()))"
        }
        if calendar.isDateInYesterday(date) {
            return "Yesterday — \(date.formatted(.dateTime.month(.abbreviated).day().year()))"
        }
        return date.formatted(.dateTime.weekday(.wide).month(.abbreviated).day().year())
    }
}

struct DoseLogRow: View {
    let log: DoseLog
    var showsFullDate = true

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Circle()
                .fill(log.wasTaken ? PB.Semantic.ok : PB.Semantic.err)
                .frame(width: 9, height: 9)
                .padding(.top, 6)

            VStack(alignment: .leading, spacing: 4) {
                Text(log.peptideName.isEmpty ? "Manual log" : log.peptideName)
                    .font(PBType.sans(14, weight: .heavy, relativeTo: .subheadline))
                    .foregroundStyle(PB.Text.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)

                HStack(spacing: PB.Space.s2) {
                    Text("\(log.doseAmount) \(log.route)")
                    if let site = log.injectionSite {
                        Text("- \(site)")
                    }
                }
                .font(PBType.sans(12, relativeTo: .footnote))
                .foregroundStyle(PB.Text.secondary)
                .lineLimit(2)
                .minimumScaleFactor(0.82)
                .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                if showsFullDate {
                    Text(log.timestamp.formatted(.dateTime.month(.abbreviated).day()))
                        .font(PBType.micro)
                        .foregroundStyle(PB.Text.tertiary)
                }
                Text(log.timestamp.formatted(.dateTime.hour().minute()))
                    .font(PBType.sans(12, weight: .semibold, relativeTo: .footnote))
                    .foregroundStyle(PB.Text.tertiary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
            }
            .frame(minWidth: 52, alignment: .trailing)
        }
        .pbCard()
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}
