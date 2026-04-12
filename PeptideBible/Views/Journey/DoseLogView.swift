import SwiftUI
import SwiftData

struct DoseLogView: View {
    @Query(sort: \DoseLog.timestamp, order: .reverse) private var doseLogs: [DoseLog]

    var body: some View {
        ScrollView {
            VStack(spacing: PBSpacing.lg) {
                // Calendar heat map placeholder
                CalendarHeatMapView()
                    .padding(.horizontal)

                // Log list
                VStack(alignment: .leading, spacing: PBSpacing.md) {
                    Text("Recent Logs")
                        .font(PBFont.sectionTitle)
                        .foregroundStyle(PBColors.textPrimary)
                        .padding(.horizontal)

                    if doseLogs.isEmpty {
                        VStack(spacing: PBSpacing.md) {
                            Image(systemName: "list.clipboard")
                                .font(.system(size: 40))
                                .foregroundStyle(PBColors.textMuted)
                            Text("No doses logged yet")
                                .font(PBFont.bodyMedium)
                                .foregroundStyle(PBColors.textSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, PBSpacing.xl)
                    } else {
                        ForEach(doseLogs) { log in
                            DoseLogRow(log: log)
                        }
                        .padding(.horizontal)
                    }
                }
            }
            .padding(.top)
        }
        .background(PBColors.deepSpaceNavy)
        .navigationTitle("Injection Diary")
    }
}

struct DoseLogRow: View {
    let log: DoseLog

    var body: some View {
        HStack(spacing: PBSpacing.md) {
            Circle()
                .fill(log.wasTaken ? PBColors.bioGreen : PBColors.errorRed)
                .frame(width: 10, height: 10)

            VStack(alignment: .leading, spacing: 2) {
                Text(log.peptideName)
                    .font(PBFont.labelMedium)
                    .foregroundStyle(PBColors.textPrimary)

                HStack(spacing: PBSpacing.sm) {
                    Text("\(String(format: "%.0f", log.doseAmount)) \(log.doseUnit)")
                    if let site = log.injectionSite {
                        Text("- \(site)")
                    }
                }
                .font(PBFont.bodySmall)
                .foregroundStyle(PBColors.textSecondary)
            }

            Spacer()

            Text(log.timestamp.formatted(.dateTime.hour().minute()))
                .font(PBFont.labelSmall)
                .foregroundStyle(PBColors.textMuted)
        }
        .pbCard()
    }
}
