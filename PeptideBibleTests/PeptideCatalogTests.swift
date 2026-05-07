import XCTest
@testable import PeptideBible

final class PeptideCatalogTests: XCTestCase {
    func testShippedCatalogContainsCuratedProfilesAndSafeWatchlistEntries() {
        let peptides = PeptideCatalog.build()

        XCTAssertEqual(peptides.count, PeptideCatalog.shippedCount)
        XCTAssertGreaterThanOrEqual(peptides.count, 200)
        XCTAssertFalse(peptides.contains(where: { $0.benefits == ["Premium content"] }))
    }

    func testDraftWatchlistEntriesDoNotExposeMedicalFields() {
        let draftEntries = PeptideCatalog.build().filter { $0.verificationStatus == .draft }

        XCTAssertGreaterThanOrEqual(draftEntries.count, 150)
        XCTAssertTrue(draftEntries.allSatisfy { $0.dosage == nil })
        XCTAssertTrue(draftEntries.allSatisfy { $0.sideEffects == nil })
        XCTAssertTrue(draftEntries.allSatisfy { $0.administrationRoutes.isEmpty })
        XCTAssertTrue(draftEntries.allSatisfy { $0.sourcePacket.isEmpty })
    }

    func testEveryPeptideCarriesVerificationMetadata() {
        let peptides = PeptideCatalog.build()

        XCTAssertFalse(peptides.isEmpty)
        XCTAssertTrue(peptides.allSatisfy { !$0.sourcePacket.isEmpty || $0.verificationStatus == .draft })
        XCTAssertTrue(peptides.allSatisfy { $0.lastVerifiedAt != nil || $0.verificationStatus == .draft })
    }

    func testOnlySourceBackedPeptidesExposeDosageAndSafety() {
        let peptides = PeptideCatalog.build()

        XCTAssertTrue(
            peptides.allSatisfy { peptide in
                peptide.hasSourceBackedDosage || peptide.dosage == nil
            }
        )
        XCTAssertTrue(
            peptides.allSatisfy { peptide in
                peptide.hasSourceBackedSafety || peptide.sideEffects == nil
            }
        )
    }

    func testSelectedPremiumProfilesNowHaveVerifiedSourcePackets() {
        let peptides = PeptideCatalog.premiumRealProfiles
        let promotedNames = [
            "PT-141 (Bremelanotide)",
            "Tesamorelin",
            "Liraglutide",
            "Tirzepatide",
        ]

        let promoted = peptides.filter { promotedNames.contains($0.name) }

        XCTAssertEqual(promoted.count, promotedNames.count)
        XCTAssertTrue(promoted.allSatisfy { $0.verificationStatus == .verified })
        XCTAssertTrue(promoted.allSatisfy { $0.hasSourceBackedDosage })
        XCTAssertTrue(promoted.allSatisfy { $0.hasSourceBackedSafety })
    }

    func testWatchlistProfilesCanBePartiallyVerifiedWithoutSurfacingDosage() {
        let peptides = PeptideCatalog.premiumRealProfiles
        let watchlistNames = [
            "Kisspeptin",
            "SS-31 (Elamipretide)",
        ]

        let watchlist = peptides.filter { watchlistNames.contains($0.name) }

        XCTAssertEqual(watchlist.count, watchlistNames.count)
        XCTAssertTrue(watchlist.allSatisfy { $0.verificationStatus == .partiallyVerified })
        XCTAssertTrue(watchlist.allSatisfy { !$0.sourcePacket.isEmpty })
        XCTAssertTrue(watchlist.allSatisfy { !$0.hasSourceBackedDosage })
        XCTAssertTrue(watchlist.allSatisfy { !$0.hasSourceBackedSafety })
    }

    func testRegulatoryCautionEntryCanBeExplicitlyBlocked() {
        let peptide = PeptideCatalog.premiumRealProfiles.first { $0.name == "Melanotan II" }

        XCTAssertNotNil(peptide)
        XCTAssertEqual(peptide?.verificationStatus, .blocked)
        XCTAssertFalse(peptide?.sourcePacket.isEmpty ?? true)
        XCTAssertNil(peptide?.dosage)
        XCTAssertNil(peptide?.sideEffects)
    }
}
