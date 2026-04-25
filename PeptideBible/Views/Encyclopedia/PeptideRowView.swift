import SwiftUI

// MARK: - PeptideRowView (legacy)
// Extracted from the pre-redesign PeptideListView so GoalSearchView (and any
// other pre-migration callers) continue to compile. Will be replaced when
// GoalSearchView migrates to the v2 list row.

struct PeptideRowView: View {
    let peptide: Peptide

    var body: some View {
        HStack(spacing: PBSpacing.md) {
            ZStack {
                Circle()
                    .stroke(PBColors.bibleViolet.opacity(0.25), lineWidth: 4)
                    .frame(width: 54, height: 54)
                Circle()
                    .trim(from: 0, to: CGFloat(peptide.evidenceScore) / 100)
                    .stroke(evidenceColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 54, height: 54)
                    .rotationEffect(.degrees(-90))
                Text("\(peptide.evidenceScore)")
                    .font(PBFont.labelSmall)
                    .foregroundStyle(PBColors.textPrimary)
            }

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: PBSpacing.xs) {
                    Text(peptide.name)
                        .font(PBFont.labelMedium)
                        .foregroundStyle(PBColors.textPrimary)
                        .lineLimit(1)
                    if peptide.trendDirection == .up {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.orange)
                    }
                }
                Text("\(peptide.category.rawValue) • \(evidenceBandText)")
                    .font(PBFont.labelMicro)
                    .foregroundStyle(PBColors.textSecondary)
                Text(verificationText)
                    .font(PBFont.labelMicro)
                    .foregroundStyle(PBColors.textMuted)
            }

            Spacer(minLength: PBSpacing.sm)

            if peptide.isFree {
                Text("FREE")
                    .font(PBFont.labelMicro)
                    .foregroundStyle(PBColors.bioGreen)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(PBColors.bioGreen.opacity(0.18))
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(PBColors.bioGreen.opacity(0.4), lineWidth: 1))
            } else {
                Image(systemName: "lock.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(PBColors.moltenGold)
                    .padding(8)
                    .background(PBColors.moltenGold.opacity(0.15))
                    .clipShape(Circle())
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(PBColors.textMuted)
        }
        .pbCard(accent: PBColors.bibleViolet)
    }

    private var evidenceColor: Color {
        if peptide.evidenceScore >= 80 { return PBColors.bioGreen }
        if peptide.evidenceScore >= 50 { return PBColors.bibleViolet }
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
        case .verified:          "Verified source packet"
        case .partiallyVerified: "Partially verified"
        case .draft:             "Draft profile"
        case .blocked:           "Blocked"
        }
    }
}
