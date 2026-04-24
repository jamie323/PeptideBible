import SwiftUI

struct CurrentUsageView: View {
    @Binding var selectedPeptides: Set<String>

    private let popularPeptides = [
        "BPC-157", "Semaglutide", "Tirzepatide", "GHK-Cu",
        "TB-500", "Ipamorelin", "PT-141", "Selank"
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: PBSpacing.sm) {
                Text("Any in your routine?")
                    .font(PBFont.sectionTitle)
                    .foregroundStyle(PBColors.textPrimary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, PBSpacing.lg)
                    .fixedSize(horizontal: false, vertical: true)

                Text("Pick current or past use.")
                    .font(PBFont.bodySmall)
                    .foregroundStyle(PBColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, PBSpacing.lg)
            }
            .padding(.top, PBSpacing.xxl)

            FlowLayout(spacing: PBSpacing.sm) {
                ForEach(popularPeptides, id: \.self) { peptide in
                    Button {
                        selectedPeptides = CurrentUsageSelection.toggled(peptide, in: selectedPeptides)
                    } label: {
                        Text(peptide)
                            .font(PBFont.labelSmall)
                            .padding(.horizontal, PBSpacing.md)
                            .padding(.vertical, PBSpacing.sm + 2)
                            .background(selectedPeptides.contains(peptide) ? PBColors.cardDarkElevated : PBColors.cardDark)
                            .foregroundStyle(selectedPeptides.contains(peptide) ? PBColors.textPrimary : PBColors.textSecondary)
                            .clipShape(Capsule())
                            .overlay(
                                Capsule()
                                    .stroke(selectedPeptides.contains(peptide) ? PBColors.neonCyan : Color.white.opacity(0.08), lineWidth: 1.5)
                            )
                    }
                }

                Button {
                    selectedPeptides = CurrentUsageSelection.noneYet(from: selectedPeptides)
                } label: {
                    Text("None yet")
                        .font(PBFont.labelSmall)
                        .padding(.horizontal, PBSpacing.md)
                        .padding(.vertical, PBSpacing.sm + 2)
                        .background(selectedPeptides.isEmpty ? PBColors.cardDarkElevated : PBColors.cardDark)
                        .foregroundStyle(selectedPeptides.isEmpty ? PBColors.textPrimary : PBColors.textSecondary)
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .stroke(selectedPeptides.isEmpty ? PBColors.neonCyan : Color.white.opacity(0.08), lineWidth: 1.5)
                        )
                }
            }
            .padding(.horizontal)
            .padding(.top, PBSpacing.lg)
            .padding(.bottom, PBSpacing.xxl)
        }
    }
}

// MARK: - Flow Layout

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrange(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (positions: [CGPoint], size: CGSize) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }

        return (positions, CGSize(width: maxWidth, height: y + rowHeight))
    }
}
