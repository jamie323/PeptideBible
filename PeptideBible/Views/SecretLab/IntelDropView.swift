import SwiftUI

struct IntelDropView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: PBSpacing.lg) {
                Text("Intel Drops")
                    .font(PBFont.screenTitle)
                    .foregroundStyle(PBColors.moltenGold)
                    .padding(.top)

                // Placeholder intel items
                ForEach(0..<3) { index in
                    IntelCard(
                        date: "Apr \(10 - index), 2026",
                        title: ["Retatrutide Phase 3 Results", "New Cognitive Stack Research", "BPC-157 Regulation Update"][index],
                        summary: "Classified intelligence briefing. Unlock Bible Pass to read full analysis.",
                        isLocked: true
                    )
                }
            }
            .padding(.horizontal)
        }
        .background(PBColors.deepSpaceNavy)
        .navigationTitle("Intel Drops")
    }
}

struct IntelCard: View {
    let date: String
    let title: String
    let summary: String
    let isLocked: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: PBSpacing.md) {
            HStack {
                Text(date)
                    .font(PBFont.labelMicro)
                    .foregroundStyle(PBColors.moltenGold)
                Spacer()
                if isLocked {
                    Image(systemName: "lock.fill")
                        .font(.caption)
                        .foregroundStyle(PBColors.moltenGold)
                }
            }

            Text(title)
                .font(PBFont.labelLarge)
                .foregroundStyle(PBColors.textPrimary)

            Text(summary)
                .font(PBFont.bodySmall)
                .foregroundStyle(PBColors.textSecondary)
                .lineLimit(3)
                .blur(radius: isLocked ? 4 : 0)
        }
        .pbCard(isPremium: true)
    }
}

#Preview {
    IntelDropView()
        .preferredColorScheme(.dark)
}
