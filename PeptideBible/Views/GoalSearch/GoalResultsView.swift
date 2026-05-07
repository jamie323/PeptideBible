import SwiftUI

struct GoalResultsView: View {
    let selectedGoals: [String]
    let evidencePreference: GoalSearchViewModel.EvidencePreference
    let peptides: [Peptide]
    let onSelect: (Peptide) -> Void

    private var sortedPeptides: [Peptide] {
        peptides.sorted { lhs, rhs in
            if lhs.verificationStatus == .draft && rhs.verificationStatus != .draft { return false }
            if lhs.verificationStatus != .draft && rhs.verificationStatus == .draft { return true }
            return lhs.evidenceScore > rhs.evidenceScore
        }
    }

    private var sections: [ResultSection] {
        [
            ResultSection(
                title: "Best Evidence",
                subtitle: nil,
                peptides: sortedPeptides.filter { $0.verificationStatus != .draft && $0.verificationStatus != .blocked }
            ),
            ResultSection(
                title: "Frontier Watchlist",
                subtitle: nil,
                peptides: sortedPeptides.filter { $0.verificationStatus == .draft }
            ),
            ResultSection(
                title: "Caution",
                subtitle: nil,
                peptides: sortedPeptides.filter { $0.verificationStatus == .blocked }
            ),
        ].filter { !$0.peptides.isEmpty }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PB.Space.s3) {
                header

                if sortedPeptides.isEmpty {
                    emptyState
                } else {
                    ForEach(sections) { section in
                        resultSection(section)
                    }
                }
            }
            .padding(PB.Space.s4)
            .padding(.bottom, 80)
        }
        .background(PB.Surface.bg1.ignoresSafeArea())
        .navigationTitle("Discover")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func resultSection(_ section: ResultSection) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(section.title)
                    .font(PBType.title2)
                    .foregroundColor(PB.Text.primary)
                Spacer()
                Text("\(section.peptides.count)").pbMicro(color: PB.Accent.a300)
            }
            if let subtitle = section.subtitle {
                Text(subtitle)
                    .font(PBType.bodySmall)
                    .foregroundColor(PB.Text.secondary)
            }

            VStack(spacing: 7) {
                ForEach(section.peptides) { peptide in
                    Button {
                        onSelect(peptide)
                    } label: {
                        GoalResultRow(peptide: peptide)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.top, PB.Space.s2)
    }

    private struct ResultSection: Identifiable {
        let title: String
        let subtitle: String?
        let peptides: [Peptide]

        var id: String { title }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: PB.Space.s2) {
            Text("— DISCOVERY RESULTS").pbMicro(color: PB.Accent.a300)
            Text("\(sortedPeptides.count) matches")
                .font(PBType.title1)
                .foregroundColor(PB.Text.primary)
            HStack(spacing: 6) {
                ForEach(selectedGoals, id: \.self) { goal in
                    compactPill(goal)
                }
                compactPill(evidencePreference.shortLabel, color: PB.Accent.a300)
            }
        }
    }

    private func compactPill(_ text: String, color: Color = PB.Text.secondary) -> some View {
        Text(text)
            .font(PBType.sans(11, weight: .semibold))
            .foregroundColor(color)
            .padding(.horizontal, 8)
            .frame(height: 24)
            .background(
                Capsule()
                    .fill(PB.Surface.bg3)
                    .overlay(Capsule().stroke(PB.Hairline.regular, lineWidth: 1))
            )
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: PB.Space.s2) {
            Text("No matches yet")
                .font(PBType.title3)
                .foregroundColor(PB.Text.primary)
            Text("Try All Leads, or search the Bible by name.")
                .font(PBType.bodySmall)
                .foregroundColor(PB.Text.secondary)
        }
        .padding(PB.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }
}

private struct GoalResultRow: View {
    let peptide: Peptide

    private var scoreText: String {
        peptide.verificationStatus == .draft ? "?" : "\(peptide.evidenceScore)"
    }

    private var status: String {
        switch peptide.verificationStatus {
        case .verified: "Verified"
        case .partiallyVerified: "Partial"
        case .draft: "Watchlist"
        case .blocked: "Caution"
        }
    }

    private var approval: String {
        switch peptide.evidenceBand {
        case .approvedHumanUse: "FDA / approved"
        case .lateStageClinical, .midStageClinical, .earlyStageClinical: "Human data"
        case .preclinical: "Early research"
        case .unclear: "Unverified"
        }
    }

    var body: some View {
        HStack(spacing: PB.Space.s3) {
            VStack(spacing: 2) {
                Text(scoreText)
                    .font(PBType.mono(20, weight: .semibold))
                    .foregroundColor(scoreColor)
                Text("EV")
                    .font(PBType.mono(8, weight: .semibold))
                    .foregroundColor(PB.Text.quaternary)
            }
            .frame(width: 42)

            VStack(alignment: .leading, spacing: 5) {
                Text(peptide.name)
                    .font(PBType.title3)
                    .foregroundColor(PB.Text.primary)
                    .lineLimit(1)

                Text(peptide.elevatorPitch)
                    .font(PBType.bodySmall)
                    .foregroundColor(PB.Text.secondary)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    resultPill(status, color: statusColor)
                    resultPill(approval, color: approvalColor)
                    resultPill("#\(peptide.popularityRank)", color: PB.Text.tertiary)
                }
            }

            Spacer(minLength: 8)

            Image(systemName: "arrow.right")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(PB.Text.tertiary)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }

    private func resultPill(_ text: String, color: Color) -> some View {
        Text(text)
            .pbMicro(color: color)
            .lineLimit(1)
    }

    private var scoreColor: Color {
        if peptide.verificationStatus == .draft { return PB.Semantic.warn }
        if peptide.evidenceScore >= 75 { return PB.Semantic.ok }
        if peptide.evidenceScore >= 55 { return PB.Accent.a300 }
        return PB.Semantic.warn
    }

    private var statusColor: Color {
        switch peptide.verificationStatus {
        case .verified: PB.Semantic.ok
        case .partiallyVerified: PB.Accent.a300
        case .draft: PB.Semantic.warn
        case .blocked: PB.Semantic.err
        }
    }

    private var approvalColor: Color {
        switch peptide.evidenceBand {
        case .approvedHumanUse: PB.Semantic.ok
        case .lateStageClinical, .midStageClinical, .earlyStageClinical: PB.Accent.a300
        case .preclinical: PB.Semantic.warn
        case .unclear: PB.Text.tertiary
        }
    }
}
