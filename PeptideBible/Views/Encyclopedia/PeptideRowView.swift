import SwiftUI

// MARK: - PeptideRowView (legacy)
// Extracted from the pre-redesign PeptideListView so GoalSearchView (and any
// other pre-migration callers) continue to compile. Will be replaced when
// GoalSearchView migrates to the v2 list row.

struct PeptideRowView: View {
    let peptide: Peptide
    @State private var subscriptionService = SubscriptionService.shared

    var body: some View {
        HStack(spacing: PB.Space.s4) {
            ZStack {
                Circle()
                    .stroke(PB.Section.bibleViolet.opacity(0.25), lineWidth: 4)
                    .frame(width: 54, height: 54)
                Circle()
                    .trim(from: 0, to: CGFloat(peptide.evidenceScore) / 100)
                    .stroke(evidenceColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 54, height: 54)
                    .rotationEffect(.degrees(-90))
                Text("\(peptide.evidenceScore)")
                    .font(PBType.sans(13, weight: .semibold, relativeTo: .footnote))
                    .foregroundStyle(PB.Text.primary)
            }

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: PB.Space.s1) {
                    Text(peptide.name)
                        .font(PBType.label)
                        .foregroundStyle(PB.Text.primary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.78)
                        .fixedSize(horizontal: false, vertical: true)
                        .layoutPriority(1)
                    if peptide.trendDirection == .up {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.orange)
                    }
                }
                Text("\(peptide.category.rawValue) • \(evidenceBandText)")
                    .font(PBType.micro)
                    .foregroundStyle(PB.Text.secondary)
                Text(verificationText)
                    .font(PBType.micro)
                    .foregroundStyle(PB.Text.tertiary)
            }

            Spacer(minLength: PB.Space.s2)

            if peptide.isFree {
                Text("FREE")
                    .font(PBType.micro)
                    .foregroundStyle(PB.Semantic.ok)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(PB.Semantic.ok.opacity(0.18))
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(PB.Semantic.ok.opacity(0.4), lineWidth: 1))
            } else if subscriptionService.hasPremiumAccess {
                Text("PASS")
                    .font(PBType.micro)
                    .foregroundStyle(PB.Gold.g500)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(PB.Gold.g500.opacity(0.15))
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(PB.Gold.g500.opacity(0.4), lineWidth: 1))
            } else {
                Image(systemName: "lock.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(PB.Gold.g500)
                    .padding(8)
                    .background(PB.Gold.g500.opacity(0.15))
                    .clipShape(Circle())
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(PB.Text.tertiary)
        }
        .pbCard(accent: PB.Section.bibleViolet)
    }

    private var evidenceColor: Color {
        if peptide.evidenceScore >= 80 { return PB.Semantic.ok }
        if peptide.evidenceScore >= 50 { return PB.Section.bibleViolet }
        return .orange
    }

    private var evidenceBandText: String {
        switch peptide.evidenceBand {
        case .approvedHumanUse:   "Approved"
        case .lateStageClinical:  "Late-stage"
        case .midStageClinical:   "Mid-stage"
        case .earlyStageClinical: "Early-stage"
        case .preclinical:        "Preclinical"
        case .unclear:            "Draft"
        }
    }

    private var verificationText: String {
        switch peptide.verificationStatus {
        case .verified:          "Verified sources"
        case .partiallyVerified: "Partially verified"
        case .draft:             "Draft profile"
        case .blocked:           "Blocked"
        }
    }
}
