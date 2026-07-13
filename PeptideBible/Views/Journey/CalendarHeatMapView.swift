import SwiftUI

struct CalendarHeatMapView: View {
    let doseLogs: [DoseLog]

    let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    private var entries: [DoseActivityDay] {
        DoseActivityCalendar.buildEntries(doseLogs: doseLogs)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: PB.Space.s4) {
            Text("Log Activity")
                .font(PBType.sans(16, weight: .semibold, relativeTo: .body))
                .foregroundStyle(PB.Text.primary)

            Text("Your diary fills in as you add tracker logs, so the calendar always reflects real activity.")
                .font(PBType.sans(12, relativeTo: .footnote))
                .foregroundStyle(PB.Text.secondary)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 0) {
                ForEach(["S", "M", "T", "W", "T", "F", "S"], id: \.self) { day in
                    Text(day)
                        .font(PBType.micro)
                        .foregroundStyle(PB.Text.tertiary)
                        .frame(maxWidth: .infinity)
                }
            }

            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(entries, id: \.date) { entry in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(activityColor(for: entry.state))
                        .frame(height: 26)
                        .overlay {
                            Text(entry.date.formatted(.dateTime.day()))
                                .font(.system(size: 10))
                                .foregroundStyle(entry.state == .future ? PB.Text.tertiary.opacity(0.5) : PB.Text.tertiary)
                        }
                }
            }

            HStack(spacing: PB.Space.s4) {
                HStack(spacing: 4) {
                    Circle().fill(PB.Semantic.ok).frame(width: 8, height: 8)
                    Text("2+ logs").font(PBType.micro).foregroundStyle(PB.Text.tertiary)
                }
                HStack(spacing: 4) {
                    Circle().fill(PB.Semantic.warn).frame(width: 8, height: 8)
                    Text("1 log").font(PBType.micro).foregroundStyle(PB.Text.tertiary)
                }
                HStack(spacing: 4) {
                    Circle().fill(PB.Section.cardDarkElevated).frame(width: 8, height: 8)
                    Text("No logs").font(PBType.micro).foregroundStyle(PB.Text.tertiary)
                }
            }
        }
        .pbCard()
    }

    private func activityColor(for state: DoseActivityDay.State) -> Color {
        switch state {
        case .future:
            return PB.Section.cardDarkElevated.opacity(0.3)
        case .noActivity:
            return PB.Section.cardDarkElevated
        case .singleDose:
            return PB.Semantic.warn
        case .multipleDoses:
            return PB.Semantic.ok
        }
    }
}

#Preview {
    CalendarHeatMapView(doseLogs: [])
        .padding()
        .background(PB.Section.deepSpaceNavy)
        .preferredColorScheme(.dark)
}
