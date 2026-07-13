import SwiftUI

func frontierTierColor(_ tier: FrontierTier) -> Color {
    switch tier {
    case .verifiedFrontier:
        PB.Semantic.ok
    case .speculativeFrontier:
        PB.Section.electricBlue
    case .mythical:
        PB.Gold.g500
    }
}

func truthSignalColor(_ signal: TruthSignal) -> Color {
    switch signal {
    case .verified:
        PB.Semantic.ok
    case .partiallyVerified:
        PB.Section.electricBlue
    case .weakEvidence, .anecdotal:
        PB.Gold.g500
    case .unconfirmed, .blocked:
        PB.Semantic.err
    }
}

struct IntelBadge: View {
    let title: String
    let color: Color

    var body: some View {
        Text(title)
            .font(PBType.micro)
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.14))
            .clipShape(Capsule())
    }
}

struct FrontierScoreLine: View {
    let credibilityScore: Int?
    let hypeScore: Int?
    let hasSourceLink: Bool

    var body: some View {
        HStack(spacing: 8) {
            if let credibilityScore {
                Text("Credibility \(credibilityScore)")
                    .foregroundStyle(PB.Semantic.ok)
            }
            if let hypeScore {
                Text("Hype \(hypeScore)")
                    .foregroundStyle(PB.Gold.g500)
            }
            Text(hasSourceLink ? "Source linked" : "No source yet")
                .foregroundStyle(hasSourceLink ? PB.Section.electricBlue : PB.Text.tertiary)
        }
        .font(PBType.sans(13, weight: .semibold, relativeTo: .footnote))
    }
}

struct FlowRow: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .greatestFiniteMagnitude
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var lineHeight: CGFloat = 0
        var maxLineWidth: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > maxWidth, currentX > 0 {
                maxLineWidth = max(maxLineWidth, currentX - spacing)
                currentX = 0
                currentY += lineHeight + spacing
                lineHeight = 0
            }

            lineHeight = max(lineHeight, size.height)
            currentX += size.width + spacing
        }

        maxLineWidth = max(maxLineWidth, currentX - spacing)
        return CGSize(width: maxLineWidth, height: currentY + lineHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var currentX = bounds.minX
        var currentY = bounds.minY
        var lineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > bounds.maxX, currentX > bounds.minX {
                currentX = bounds.minX
                currentY += lineHeight + spacing
                lineHeight = 0
            }

            subview.place(
                at: CGPoint(x: currentX, y: currentY),
                proposal: ProposedViewSize(size)
            )

            currentX += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
    }
}
