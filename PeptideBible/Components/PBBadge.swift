import SwiftUI

// MARK: - PBBadge
// Mono-style pill. Used for tier labels, status chips, evidence tags.
// Matches `.pb-badge` and its variants in pb-tokens.css.

struct PBBadge: View {
    let text: String
    var style: Style = .neutral
    var icon: String? = nil

    enum Style {
        case neutral, ok, warn, err, gold, blue

        var fg: Color {
            switch self {
            case .neutral: return PB.Text.secondary
            case .ok:      return PB.Semantic.ok
            case .warn:    return PB.Semantic.warn
            case .err:     return PB.Semantic.err
            case .gold:    return PB.Gold.g500
            case .blue:    return PB.Accent.a300
            }
        }

        var bg: Color {
            switch self {
            case .neutral: return Color.white.opacity(0.04)
            case .ok:      return PB.Semantic.okBg
            case .warn:    return PB.Semantic.warnBg
            case .err:     return PB.Semantic.errBg
            case .gold:    return PB.Gold.bg
            case .blue:    return PB.Accent.bg
            }
        }

        var stroke: Color {
            switch self {
            case .neutral: return PB.Hairline.regular
            case .ok:      return PB.Semantic.ok.opacity(0.30)
            case .warn:    return PB.Semantic.warn.opacity(0.30)
            case .err:     return PB.Semantic.err.opacity(0.30)
            case .gold:    return PB.Gold.g500.opacity(0.30)
            case .blue:    return PB.Accent.a500.opacity(0.30)
            }
        }
    }

    var body: some View {
        HStack(spacing: 6) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 9, weight: .bold))
            }
            Text(text)
                .font(PBType.micro)
                .tracking(1.0)
                .textCase(.uppercase)
        }
        .foregroundColor(style.fg)
        .padding(.horizontal, 8)
        .frame(height: 20)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.xs)
                .fill(style.bg)
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.xs)
                        .stroke(style.stroke, lineWidth: 1)
                )
        )
        .pbMonoDynamicType()
    }
}

// MARK: - TierBadge
// Evidence-tier pill: A (teal) / B / C (neutral) / Research / Clinical.

struct TierBadge: View {
    let tier: Tier

    enum Tier: String {
        case a = "A"
        case b = "B"
        case c = "C"
        case research = "Research"
        case clinical = "Clinical"

        var badgeStyle: PBBadge.Style {
            switch self {
            case .a:        return .blue
            case .b, .c:    return .neutral
            case .research: return .neutral
            case .clinical: return .gold
            }
        }
    }

    var body: some View {
        PBBadge(text: tier.rawValue, style: tier.badgeStyle)
    }
}

#Preview {
    VStack(spacing: 12) {
        HStack { PBBadge(text: "verified", style: .ok); PBBadge(text: "caution", style: .warn); PBBadge(text: "contraindicated", style: .err) }
        HStack { PBBadge(text: "premium", style: .gold); PBBadge(text: "tier a", style: .blue); PBBadge(text: "beta", style: .neutral) }
        HStack { TierBadge(tier: .a); TierBadge(tier: .b); TierBadge(tier: .c); TierBadge(tier: .clinical) }
    }
    .padding()
    .background(PB.Surface.bg1)
    .preferredColorScheme(.dark)
}
