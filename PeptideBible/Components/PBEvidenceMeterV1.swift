import SwiftUI

// MARK: - PBEvidenceMeterV1
// The locked V1 variant: numeric score (0-100) + horizontal band bar
// with 4 tiers — Anecdotal · Limited · Moderate · Strong.
//
// Design notes:
// - Data-first: the number is the hero, not the bar.
// - Tabular mono for the score so digits don't jitter across peptides.
// - Band labels use mono micro type and uppercase tracking.
// - Band fill color maps to the tier bucket, not a spectrum.

struct PBEvidenceMeterV1: View {
    let score: Int               // 0-100
    var maxScore: Int = 100
    var showLabels: Bool = true

    private var tier: Tier {
        switch score {
        case 80...:   return .strong
        case 60..<80: return .moderate
        case 40..<60: return .limited
        default:      return .anecdotal
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: PB.Space.s3) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("\(score)")
                    .font(PBType.numberLarge)
                    .foregroundColor(PB.Text.primary)
                Text("/ \(maxScore)")
                    .font(PBType.numberSmall)
                    .foregroundColor(PB.Text.tertiary)
                Spacer()
                Text(tier.label)
                    .pbMicro(color: tier.color)
                    .tracking(1.4)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(PB.Surface.bg5)
                        .frame(height: 6)
                    Capsule()
                        .fill(tier.color)
                        .frame(width: max(8, geo.size.width * CGFloat(score) / CGFloat(maxScore)), height: 6)
                }
            }
            .frame(height: 6)

            if showLabels {
                HStack(spacing: 0) {
                    bandLabel("Anecdotal")
                    Spacer()
                    bandLabel("Limited")
                    Spacer()
                    bandLabel("Moderate")
                    Spacer()
                    bandLabel("Strong")
                }
                .pbMonoDynamicType()
            }
        }
    }

    private func bandLabel(_ text: String) -> some View {
        Text(text)
            .font(PBType.micro)
            .tracking(1.2)
            .textCase(.uppercase)
            .foregroundColor(PB.Text.tertiary)
    }

    private enum Tier {
        case anecdotal, limited, moderate, strong

        var label: String {
            switch self {
            case .anecdotal: return "Anecdotal"
            case .limited:   return "Limited"
            case .moderate:  return "Moderate"
            case .strong:    return "Strong"
            }
        }

        var color: Color {
            switch self {
            case .anecdotal: return PB.Semantic.warn
            case .limited:   return PB.Accent.a400
            case .moderate:  return PB.Accent.a500
            case .strong:    return PB.Semantic.ok
            }
        }
    }
}

#Preview {
    VStack(spacing: PB.Space.s6) {
        PBEvidenceMeterV1(score: 96)
        PBEvidenceMeterV1(score: 72)
        PBEvidenceMeterV1(score: 45)
        PBEvidenceMeterV1(score: 18, showLabels: false)
    }
    .padding()
    .background(PB.Surface.bg1)
    .preferredColorScheme(.dark)
}
