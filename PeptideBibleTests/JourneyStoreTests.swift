import SwiftData
import XCTest
@testable import PeptideBible

final class JourneyStoreTests: XCTestCase {
    func testRecordDoseUpdatesExistingSameDayEntryInsteadOfInsertingDuplicate() throws {
        let context = try makeModelContext()
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let morning = makeDate(year: 2026, month: 4, day: 19, hour: 9, minute: 0)
        let evening = makeDate(year: 2026, month: 4, day: 19, hour: 18, minute: 0)

        JourneyStore.recordDose(
            peptideID: "semaglutide",
            peptideName: "Semaglutide",
            dose: "0.5 mg",
            route: "SubQ",
            site: nil,
            notes: nil,
            at: morning,
            calendar: calendar,
            modelContext: context
        )

        JourneyStore.recordDose(
            peptideID: "semaglutide",
            peptideName: "Semaglutide",
            dose: "1.0 mg",
            route: "SubQ",
            site: "Abdomen",
            notes: "Updated",
            at: evening,
            calendar: calendar,
            modelContext: context
        )

        let logs = try context.fetch(FetchDescriptor<DoseLog>(sortBy: [SortDescriptor(\.timestamp)]))
        XCTAssertEqual(logs.count, 1)
        XCTAssertEqual(logs[0].doseAmount, "1.0 mg")
        XCTAssertEqual(logs[0].injectionSite, "Abdomen")
        XCTAssertEqual(logs[0].notes, "Updated")
        XCTAssertEqual(logs[0].timestamp, evening)
    }

    func testLogFiltersKeepSelectedPeptideHistorySeparate() {
        let tirzepatide = DoseLog(
            peptideID: "tirzepatide",
            peptideName: "Tirzepatide",
            timestamp: makeDate(year: 2026, month: 4, day: 19, hour: 9, minute: 0),
            doseAmount: "2.5 mg",
            route: "SubQ",
            wasTaken: true
        )
        let bpc = DoseLog(
            peptideID: "bpc-157",
            peptideName: "BPC-157",
            timestamp: makeDate(year: 2026, month: 4, day: 19, hour: 10, minute: 0),
            doseAmount: "250 mcg",
            route: "SubQ",
            wasTaken: true
        )

        let filtered = JourneyLogFilters.logs(for: "tirzepatide", in: [tirzepatide, bpc])

        XCTAssertEqual(filtered.map(\.peptideName), ["Tirzepatide"])
    }

    func testUpsertMetricUpdatesExistingSameDayMetric() throws {
        let context = try makeModelContext()
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let morning = makeDate(year: 2026, month: 4, day: 19, hour: 8, minute: 0)
        let evening = makeDate(year: 2026, month: 4, day: 19, hour: 21, minute: 30)

        JourneyStore.upsertMetric(
            date: morning,
            energy: 2,
            mood: 3,
            recovery: 4,
            sleepQuality: 2,
            skin: 1,
            calendar: calendar,
            modelContext: context
        )

        JourneyStore.upsertMetric(
            date: evening,
            energy: 5,
            mood: 4,
            recovery: 3,
            sleepQuality: 5,
            skin: 4,
            calendar: calendar,
            modelContext: context
        )

        let metrics = try context.fetch(FetchDescriptor<HealthMetric>(sortBy: [SortDescriptor(\.date)]))
        XCTAssertEqual(metrics.count, 1)
        XCTAssertEqual(metrics[0].energy, 5)
        XCTAssertEqual(metrics[0].mood, 4)
        XCTAssertEqual(metrics[0].recovery, 3)
        XCTAssertEqual(metrics[0].sleepQuality, 5)
        XCTAssertEqual(metrics[0].skin, 4)
        XCTAssertEqual(metrics[0].date, evening)
    }

    private func makeModelContext() throws -> ModelContext {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(
            for: DoseLog.self,
            ActivePeptide.self,
            HealthMetric.self,
            UserProfile.self,
            configurations: configuration
        )
        return ModelContext(container)
    }

    private func makeDate(year: Int, month: Int, day: Int, hour: Int, minute: Int) -> Date {
        let calendar = Calendar(identifier: .gregorian)
        let components = DateComponents(
            calendar: calendar,
            timeZone: TimeZone(secondsFromGMT: 0),
            year: year,
            month: month,
            day: day,
            hour: hour,
            minute: minute
        )
        return calendar.date(from: components)!
    }
}
