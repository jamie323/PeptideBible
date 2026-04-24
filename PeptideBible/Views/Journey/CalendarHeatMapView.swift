import SwiftUI

struct CalendarHeatMapView: View {
    let doseLogs: [DoseLog]

    let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    private var entries: [DoseActivityDay] {
        DoseActivityCalendar.buildEntries(doseLogs: doseLogs)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: PBSpacing.md) {
            Text("Dose Activity")
                .font(PBFont.labelLarge)
                .foregroundStyle(PBColors.textPrimary)

            Text("Your diary fills in as you log doses, so the calendar always reflects real activity.")
                .font(PBFont.bodySmall)
                .foregroundStyle(PBColors.textSecondary)

            HStack(spacing: 0) {
                ForEach(["S", "M", "T", "W", "T", "F", "S"], id: \.self) { day in
                    Text(day)
                        .font(PBFont.labelMicro)
                        .foregroundStyle(PBColors.textMuted)
                        .frame(maxWidth: .infinity)
                }
            }

            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(entries, id: \.date) { entry in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(activityColor(for: entry.state))
                        .frame(height: 28)
                        .overlay {
                            Text(entry.date.formatted(.dateTime.day()))
                                .font(.system(size: 10))
                                .foregroundStyle(entry.state == .future ? PBColors.textMuted.opacity(0.5) : PBColors.textMuted)
                        }
                }
            }

            HStack(spacing: PBSpacing.md) {
                HStack(spacing: 4) {
                    Circle().fill(PBColors.bioGreen).frame(width: 8, height: 8)
                    Text("2+ logs").font(PBFont.labelMicro).foregroundStyle(PBColors.textMuted)
                }
                HStack(spacing: 4) {
                    Circle().fill(PBColors.warningAmber).frame(width: 8, height: 8)
                    Text("1 log").font(PBFont.labelMicro).foregroundStyle(PBColors.textMuted)
                }
                HStack(spacing: 4) {
                    Circle().fill(PBColors.cardDarkElevated).frame(width: 8, height: 8)
                    Text("No logs").font(PBFont.labelMicro).foregroundStyle(PBColors.textMuted)
                }
            }
        }
        .pbCard()
    }

    private func activityColor(for state: DoseActivityDay.State) -> Color {
        switch state {
        case .future:
            return PBColors.cardDarkElevated.opacity(0.3)
        case .noActivity:
            return PBColors.cardDarkElevated
        case .singleDose:
            return PBColors.warningAmber
        case .multipleDoses:
            return PBColors.bioGreen
        }
    }
}

#Preview {
    CalendarHeatMapView(doseLogs: [])
        .padding()
        .background(PBColors.deepSpaceNavy)
        .preferredColorScheme(.dark)
}
