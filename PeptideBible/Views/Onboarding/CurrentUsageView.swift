import SwiftUI

struct CurrentUsageView: View {
    @Binding var selectedPeptides: Set<String>

    private let popularPeptides = [
        "BPC-157", "Semaglutide", "Tirzepatide", "GHK-Cu", "TB-500",
        "CJC-1295", "Ipamorelin", "PT-141", "Epithalon", "Melanotan II",
        "Selank", "Semax", "AOD-9604", "DSIP", "Thymosin Alpha-1"
    ]

    var body: some View {
        VStack(spacing: PBSpacing.xl) {
            Spacer()

            VStack(spacing: PBSpacing.sm) {
                Text("Are you currently using\nany peptides?")
                    .font(PBFont.screenTitle)
                    .foregroundStyle(PBColors.textPrimary)
                    .multilineTextAlignment(.center)

                Text("Select any you're taking now or have tried")
                    .font(PBFont.bodyMedium)
                    .foregroundStyle(PBColors.textSecondary)
            }

            ScrollView {
                FlowLayout(spacing: PBSpacing.sm) {
                    ForEach(popularPeptides, id: \.self) { peptide in
                        Button {
                            if selectedPeptides.contains(peptide) {
                                selectedPeptides.remove(peptide)
                            } else {
                                selectedPeptides.insert(peptide)
                            }
                        } label: {
                            Text(peptide)
                                .font(PBFont.labelSmall)
                                .padding(.horizontal, PBSpacing.md)
                                .padding(.vertical, PBSpacing.sm)
                                .background(selectedPeptides.contains(peptide) ? PBColors.electricBlue : PBColors.cardDark)
                                .foregroundStyle(selectedPeptides.contains(peptide) ? .white : PBColors.textSecondary)
                                .clipShape(Capsule())
                        }
                    }

                    Button { } label: {
                        Text("None yet")
                            .font(PBFont.labelSmall)
                            .padding(.horizontal, PBSpacing.md)
                            .padding(.vertical, PBSpacing.sm)
                            .background(selectedPeptides.isEmpty ? PBColors.electricBlue : PBColors.cardDark)
                            .foregroundStyle(selectedPeptides.isEmpty ? .white : PBColors.textSecondary)
                            .clipShape(Capsule())
                    }
                }
                .padding(.horizontal)
            }

            Spacer()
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
