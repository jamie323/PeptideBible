import XCTest
@testable import PeptideBible

final class PeptideDetailViewModelTests: XCTestCase {
    func testSourceBackedFieldsAreExposedOnlyWhenVerified() {
        let peptide = PeptideCatalog.featuredFree.first { $0.name == "Semaglutide" }!
        let vm = PeptideDetailViewModel(peptide: peptide)

        XCTAssertTrue(vm.showsDosageSummary)
        XCTAssertTrue(vm.showsSafetySummary)
        XCTAssertFalse(vm.sourceSummary.isEmpty)
    }

    func testUnsourcedFieldsStayHiddenForDraftEntries() {
        let peptide = PeptideCatalog.premiumRealProfiles.first { $0.verificationStatus == .draft }!
        let vm = PeptideDetailViewModel(peptide: peptide)

        XCTAssertFalse(vm.showsDosageSummary)
        XCTAssertFalse(vm.showsSafetySummary)
    }

    func testPromotedPremiumEntryExposesSourceBackedFields() {
        let peptide = PeptideCatalog.premiumRealProfiles.first { $0.name == "Tirzepatide" }!
        let vm = PeptideDetailViewModel(peptide: peptide)

        XCTAssertTrue(vm.showsDosageSummary)
        XCTAssertTrue(vm.showsSafetySummary)
        XCTAssertEqual(vm.verificationBadgeText, "Verified")
        XCTAssertTrue(vm.sourceSummary.contains("DailyMed"))
    }

    func testPartiallyVerifiedWatchlistEntryKeepsUnsourcedFieldsHidden() {
        let peptide = PeptideCatalog.premiumRealProfiles.first { $0.name == "SS-31 (Elamipretide)" }!
        let vm = PeptideDetailViewModel(peptide: peptide)

        XCTAssertFalse(vm.showsDosageSummary)
        XCTAssertFalse(vm.showsSafetySummary)
        XCTAssertEqual(vm.verificationBadgeText, "Partially Verified")
        XCTAssertTrue(vm.sourceSummary.contains("ClinicalTrials.gov"))
    }

    func testBlockedEntryStillShowsTrustBadgeAndSources() {
        let peptide = PeptideCatalog.premiumRealProfiles.first { $0.name == "Melanotan II" }!
        let vm = PeptideDetailViewModel(peptide: peptide)

        XCTAssertFalse(vm.showsDosageSummary)
        XCTAssertFalse(vm.showsSafetySummary)
        XCTAssertEqual(vm.verificationBadgeText, "Blocked")
        XCTAssertTrue(vm.sourceSummary.contains("FDA"))
    }
}
