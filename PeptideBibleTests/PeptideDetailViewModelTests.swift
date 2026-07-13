import XCTest
@testable import PeptideBible

final class PeptideDetailViewModelTests: XCTestCase {
    func testSourceBackedFieldsAreExposedOnlyWhenVerified() {
        let peptide = PeptideCatalog.featuredFree.first { $0.name == "Semaglutide" }!
        let vm = PeptideDetailViewModel(peptide: peptide)

        XCTAssertTrue(vm.showsDosageSummary)
        XCTAssertTrue(vm.showsSafetySummary)
        XCTAssertFalse(vm.sourceSummary.isEmpty)
        XCTAssertEqual(vm.profileDepthTitle, "Deep Profile")
        XCTAssertFalse(vm.comparisonCandidates.isEmpty)
    }

    func testUnsourcedFieldsStayHiddenForDraftEntries() {
        let peptide = PeptideCatalog.premiumRealProfiles.first { $0.verificationStatus == .draft }!
        let vm = PeptideDetailViewModel(peptide: peptide)

        XCTAssertFalse(vm.showsDosageSummary)
        XCTAssertFalse(vm.showsSafetySummary)
        XCTAssertEqual(vm.profileDepthTitle, "Watchlist")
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
        XCTAssertEqual(vm.profileDepthTitle, "Caution")
        XCTAssertTrue(vm.safetySnapshotIsActionable == false)
    }

    func testGlpProfilesExposeComparisonCandidates() {
        let peptide = PeptideCatalog.build().first { $0.slug == "tirzepatide" }!
        let vm = PeptideDetailViewModel(peptide: peptide)

        XCTAssertEqual(vm.comparisonCandidates.map(\.slug), ["semaglutide", "tirzepatide", "retatrutide", "liraglutide"])
        XCTAssertEqual(vm.comparisonTitle, "Compare GLP-1 / incretin profiles")
    }
}
