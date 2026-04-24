import XCTest
@testable import PeptideBible

final class DoseActivityCalendarTests: XCTestCase {
    func testBuildEntriesUsesRealDoseCountsForEachDay() {
        let calendar = Calendar(identifier: .gregorian)
        let referenceDate = date("2026-04-16T12:00:00Z")

        let logs = [
            DoseLog(timestamp: date("2026-04-14T08:00:00Z"), wasTaken: true),
            DoseLog(timestamp: date("2026-04-14T20:00:00Z"), wasTaken: true),
            DoseLog(timestamp: date("2026-04-15T09:00:00Z"), wasTaken: true),
            DoseLog(timestamp: date("2026-04-15T12:00:00Z"), wasTaken: false)
        ]

        let entries = DoseActivityCalendar.buildEntries(
            doseLogs: logs,
            referenceDate: referenceDate,
            calendar: calendar
        )

        XCTAssertEqual(entries.count, 35)
        XCTAssertEqual(entry(on: "2026-04-14T00:00:00Z", in: entries, calendar: calendar)?.state, .multipleDoses)
        XCTAssertEqual(entry(on: "2026-04-15T00:00:00Z", in: entries, calendar: calendar)?.state, .singleDose)
        XCTAssertEqual(entry(on: "2026-04-16T00:00:00Z", in: entries, calendar: calendar)?.state, .noActivity)
    }

    func testBuildEntriesMarksFutureDatesSeparately() {
        let calendar = Calendar(identifier: .gregorian)
        let referenceDate = date("2026-04-16T12:00:00Z")

        let entries = DoseActivityCalendar.buildEntries(
            doseLogs: [],
            referenceDate: referenceDate,
            calendar: calendar
        )

        XCTAssertEqual(entry(on: "2026-04-17T00:00:00Z", in: entries, calendar: calendar)?.state, .future)
    }

    private func entry(
        on isoDate: String,
        in entries: [DoseActivityDay],
        calendar: Calendar
    ) -> DoseActivityDay? {
        let target = calendar.startOfDay(for: date(isoDate))
        return entries.first { calendar.isDate($0.date, inSameDayAs: target) }
    }

    private func date(_ isoString: String) -> Date {
        ISO8601DateFormatter().date(from: isoString)!
    }
}
