import SwiftUI

struct GoalResultsView: View {
    let selectedGoals: [String]
    let evidencePreference: GoalSearchViewModel.EvidencePreference
    let peptides: [Peptide]
    let onSelect: (Peptide) -> Void

    @State private var sortMode: PeptideSortMode = .mostDiscussed
    @State private var evidenceFacet: PeptideEvidenceFacet = .all
    @State private var comparisonTray: [Peptide] = []

    private var sortedPeptides: [Peptide] {
        PeptideDiscoveryEngine.apply(
            peptides: peptides,
            evidenceFacet: evidenceFacet,
            sortMode: sortMode
        )
    }

    private var sections: [ResultSection] {
        [
            ResultSection(
                title: "Best Evidence",
                subtitle: "Sources linked picks first.",
                peptides: sortedPeptides.filter { $0.verificationStatus != .draft && $0.verificationStatus != .blocked }
            ),
            ResultSection(
                title: "Frontier Watchlist",
                subtitle: "Emerging signals. Lower certainty.",
                peptides: sortedPeptides.filter { $0.verificationStatus == .draft }
            ),
            ResultSection(
                title: "Caution",
                subtitle: "Review risk notes before exploring.",
                peptides: sortedPeptides.filter { $0.verificationStatus == .blocked }
            ),
        ].filter { !$0.peptides.isEmpty }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PB.Space.s3) {
                header
                intelligenceControls
                if !comparisonTray.isEmpty { compareTray }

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

    private var header: some View {
        VStack(alignment: .leading, spacing: PB.Space.s2) {
            Text("— DISCOVERY RESULTS").pbMicro(color: PB.Accent.a300)
            Text("\(sortedPeptides.count) smart matches")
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

    private var intelligenceControls: some View {
        VStack(alignment: .leading, spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(PeptideSortMode.allCases, id: \.self) { mode in
                        controlChip(
                            title: mode.label,
                            micro: mode.shortLabel,
                            isOn: sortMode == mode,
                            activeColor: PB.Gold.g500
                        ) {
                            sortMode = mode
                        }
                    }
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5) {
                    ForEach(PeptideEvidenceFacet.allCases, id: \.self) { facet in
                        controlChip(
                            title: facet.label,
                            micro: "\(facetCount(facet))",
                            isOn: evidenceFacet == facet,
                            activeColor: PB.Accent.a300
                        ) {
                            evidenceFacet = facet
                        }
                    }
                }
            }
        }
        .padding(.vertical, PB.Space.s2)
    }

    private var compareTray: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Compare deck").pbMicro(color: PB.Gold.g500)
                Spacer()
                Button("Clear") { comparisonTray.removeAll() }
                    .font(PBType.label)
                    .foregroundColor(PB.Text.tertiary)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(comparisonTray) { peptide in
                        compareChip(peptide)
                    }
                }
            }
            HStack(spacing: 6) {
                compareMetric("TOP EV", value: comparisonTray.map(\.evidenceScore).max().map(String.init) ?? "—", color: PB.Semantic.ok)
                compareMetric("TOP HYPE", value: comparisonTray.sorted { $0.popularityRank < $1.popularityRank }.first?.name ?? "—", color: PB.Gold.g500)
            }
        }
        .padding(PB.Space.s3)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.lg)
                .fill(PB.Gold.g500.opacity(0.08))
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(PB.Gold.g500.opacity(0.24), lineWidth: 1))
        )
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
                    GoalResultRow(
                        peptide: peptide,
                        matchReasons: PeptideDiscoveryEngine.matchReasons(for: peptide, goals: selectedGoals),
                        isComparing: comparisonTray.contains(peptide),
                        onCompare: { toggleCompare(peptide) }
                    )
                    .contentShape(Rectangle())
                    .onTapGesture {
                        onSelect(peptide)
                    }
                }
            }
        }
        .padding(.top, PB.Space.s2)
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

    private func controlChip(title: String, micro: String, isOn: Bool, activeColor: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Text(micro)
                    .font(PBType.mono(10, weight: .heavy))
                    .tracking(0.7)
                Text(title)
                    .font(PBType.label)
            }
            .foregroundColor(isOn ? PB.Surface.bg0 : PB.Text.secondary)
            .padding(.horizontal, 10)
            .frame(height: 34)
            .background(
                Capsule()
                    .fill(isOn ? activeColor : PB.Surface.bg3)
                    .overlay(Capsule().stroke(isOn ? Color.clear : PB.Hairline.regular, lineWidth: 1))
            )
        }
        .buttonStyle(.plain)
    }

    private func compareChip(_ peptide: Peptide) -> some View {
        Button { toggleCompare(peptide) } label: {
            HStack(spacing: 6) {
                PeptideOrb(peptide: peptide, size: 28)
                Text(peptide.name)
                    .font(PBType.label)
                    .foregroundColor(PB.Text.primary)
                    .lineLimit(1)
                Image(systemName: "xmark")
                    .font(.system(size: 9, weight: .heavy))
                    .foregroundColor(PB.Text.tertiary)
            }
            .padding(.horizontal, 8)
            .frame(height: 38)
            .background(Capsule().fill(PB.Surface.bg3))
        }
        .buttonStyle(.plain)
    }

    private func compareMetric(_ label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).pbMicro(color: color)
            Text(value)
                .font(PBType.label)
                .foregroundColor(PB.Text.primary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.sm)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.sm).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }

    private func facetCount(_ facet: PeptideEvidenceFacet) -> Int {
        PeptideDiscoveryEngine.facetCount(facet, peptides: peptides)
    }

    private func toggleCompare(_ peptide: Peptide) {
        if let index = comparisonTray.firstIndex(of: peptide) {
            comparisonTray.remove(at: index)
        } else if comparisonTray.count < 4 {
            comparisonTray.append(peptide)
        } else {
            comparisonTray.removeFirst()
            comparisonTray.append(peptide)
        }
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

    private struct ResultSection: Identifiable {
        let title: String
        let subtitle: String?
        let peptides: [Peptide]

        var id: String { title }
    }
}

private struct GoalResultRow: View {
    let peptide: Peptide
    let matchReasons: [String]
    let isComparing: Bool
    let onCompare: () -> Void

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
                Text("Evidence")
                    .font(PBType.mono(8, weight: .semibold))
                    .foregroundColor(PB.Text.quaternary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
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
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 6) {
                    resultPill(status, color: statusColor)
                    resultPill(approval, color: approvalColor)
                    resultPill("#\(peptide.popularityRank)", color: PB.Text.tertiary)
                }

                if !matchReasons.isEmpty {
                    FlowRow(spacing: 5) {
                        ForEach(matchReasons, id: \.self) { reason in
                            Text(reason)
                                .font(PBType.mono(9, weight: .semibold))
                                .tracking(0.7)
                                .foregroundColor(PB.Accent.a300)
                                .padding(.horizontal, 6)
                                .frame(height: 20)
                                .background(Capsule().fill(PB.Accent.bg))
                        }
                    }
                }
            }

            Spacer(minLength: 8)

            Button(action: onCompare) {
                Image(systemName: isComparing ? "checkmark.square.fill" : "plus.square")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(isComparing ? PB.Gold.g500 : PB.Text.tertiary)
            }
            .buttonStyle(.plain)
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
