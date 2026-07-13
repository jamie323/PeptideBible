import SwiftUI

struct ShareableCardView: View {
    let peptideName: String
    let category: String
    let evidenceScore: Int
    let elevatorPitch: String

    var body: some View {
        VStack(spacing: PB.Space.s4) {
            // Header
            HStack {
                VStack(alignment: .leading) {
                    Text(peptideName)
                        .font(PBType.title1)
                        .foregroundStyle(PB.Text.primary)
                    Text(category)
                        .font(PBType.sans(13, weight: .semibold, relativeTo: .footnote))
                        .foregroundStyle(PB.Section.electricBlue)
                }
                Spacer()
                ZStack {
                    Circle()
                        .stroke(PB.Section.electricBlue, lineWidth: 3)
                        .frame(width: 50, height: 50)
                    Text("\(evidenceScore)")
                        .font(PBType.sans(17, weight: .semibold, relativeTo: .body))
                        .foregroundStyle(PB.Section.electricBlue)
                }
            }

            Text(elevatorPitch)
                .font(PBType.bodySmall)
                .foregroundStyle(PB.Text.secondary)

            Divider()
                .background(PB.Section.cardDarkElevated)

            HStack {
                Image(systemName: "book.fill")
                    .foregroundStyle(PB.Section.electricBlue)
                Text("Peptide Bible")
                    .font(PBType.sans(13, weight: .semibold, relativeTo: .footnote))
                    .foregroundStyle(PB.Text.tertiary)
            }
        }
        .padding(PB.Space.s6)
        .background(PB.Section.deepSpaceNavy)
        .clipShape(RoundedRectangle(cornerRadius: PB.Radius.xl))
        .overlay(
            RoundedRectangle(cornerRadius: PB.Radius.xl)
                .stroke(PB.Section.electricBlue.opacity(0.3), lineWidth: 1)
        )
    }
}
