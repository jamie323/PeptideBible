import SwiftUI
import SwiftData

@Observable
final class PeptideDetailViewModel {
    let peptide: Peptide
    var showPaywall = false

    private let subscriptionService = SubscriptionService.shared

    init(peptide: Peptide) {
        self.peptide = peptide
    }

    var canAccess: Bool {
        subscriptionService.canAccess(peptide)
    }

    var showsDosageSummary: Bool {
        peptide.hasSourceBackedDosage
    }

    var showsSafetySummary: Bool {
        peptide.hasSourceBackedSafety
    }

    var showsHistorySummary: Bool {
        peptide.history != nil && !peptide.historySources.isEmpty
    }

    var verificationBadgeText: String {
        switch peptide.verificationStatus {
        case .verified:
            "Verified"
        case .partiallyVerified:
            "Partially Verified"
        case .draft:
            "Draft"
        case .blocked:
            "Blocked"
        }
    }

    var evidenceBandText: String {
        switch peptide.evidenceBand {
        case .approvedHumanUse:
            "Approved human use"
        case .lateStageClinical:
            "Late-stage clinical"
        case .midStageClinical:
            "Mid-stage clinical"
        case .earlyStageClinical:
            "Early-stage clinical"
        case .preclinical:
            "Preclinical"
        case .unclear:
            "Evidence unclear"
        }
    }

    var developmentStageText: String {
        switch peptide.developmentStage {
        case .approved:
            "Approved"
        case .phase3:
            "Phase 3"
        case .phase2:
            "Phase 2"
        case .phase1:
            "Phase 1"
        case .preclinical:
            "Preclinical"
        case .experimental:
            "Experimental"
        case .unclear:
            "Stage unclear"
        }
    }

    var sourceSummary: String {
        guard !peptide.sourcePacket.isEmpty else { return "" }
        return peptide.sourcePacket
            .map(\.publisher)
            .uniqued()
            .joined(separator: " • ")
    }

    var lastVerifiedText: String? {
        guard let lastVerifiedAt = peptide.lastVerifiedAt else { return nil }
        return lastVerifiedAt.formatted(date: .abbreviated, time: .omitted)
    }

    var dosageSources: [PeptideSource] {
        peptide.dosageSources
    }

    var safetySources: [PeptideSource] {
        peptide.safetySources
    }

    var allSources: [PeptideSource] {
        peptide.sourcePacket
    }
}

private extension Array where Element: Hashable {
    func uniqued() -> [Element] {
        var seen = Set<Element>()
        return filter { seen.insert($0).inserted }
    }
}
