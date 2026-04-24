import Foundation

struct DoseActivityDay {
    enum State: Equatable {
        case future
        case noActivity
        case singleDose
        case multipleDoses
    }

    let date: Date
    let state: State
    let doseCount: Int
}

enum DoseActivityCalendar {
    static func buildEntries(
        doseLogs: [DoseLog],
        referenceDate: Date = .now,
        calendar: Calendar = .current
    ) -> [DoseActivityDay] {
        let today = calendar.startOfDay(for: referenceDate)
        let currentWeekStart = calendar.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        let gridStart = calendar.date(byAdding: .day, value: -28, to: currentWeekStart) ?? currentWeekStart

        let countsByDay = Dictionary(grouping: doseLogs.filter(\.wasTaken)) {
            calendar.startOfDay(for: $0.timestamp)
        }
        .mapValues(\.count)

        return (0..<35).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: gridStart) else {
                return nil
            }

            let day = calendar.startOfDay(for: date)
            let count = countsByDay[day] ?? 0
            let state: DoseActivityDay.State

            if day > today {
                state = .future
            } else if count >= 2 {
                state = .multipleDoses
            } else if count == 1 {
                state = .singleDose
            } else {
                state = .noActivity
            }

            return DoseActivityDay(date: day, state: state, doseCount: count)
        }
    }
}
