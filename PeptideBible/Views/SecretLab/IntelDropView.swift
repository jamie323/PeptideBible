import SwiftUI

struct IntelDropView: View {
    @State private var vm = IntelDropViewModel()
    @State private var showPaywall = false

    var body: some View {
        ScrollView {
            VStack(spacing: PBSpacing.lg) {
                Text("PREMIUM BRIEFINGS")
                    .font(.system(size: 11, weight: .black, design: .monospaced))
                    .tracking(1.8)
                    .foregroundStyle(PBColors.moltenGold)
                    .padding(.top)

                Text("Intel Drops")
                    .font(PBFont.screenTitle)
                    .foregroundStyle(PBColors.moltenGold)

                Text("Premium briefings built from named public sources, current watchlist programs, and clearly labeled research context.")
                    .font(PBFont.bodyMedium)
                    .foregroundStyle(PBColors.textSecondary)
                    .multilineTextAlignment(.center)

                ForEach(vm.drops) { drop in
                    IntelCard(
                        date: drop.publishedAt.formatted(.dateTime.month(.abbreviated).day().year()),
                        title: drop.title,
                        summary: drop.summary,
                        sourceURL: drop.sourceURL,
                        frontierTier: drop.frontierTier,
                        truthSignal: drop.truthSignal,
                        credibilityScore: drop.credibilityScore,
                        hypeScore: drop.hypeScore,
                        isLocked: true
                    )
                    .onTapGesture {
                        showPaywall = true
                    }
                }

                Button("Unlock Bible Pass") {
                    showPaywall = true
                }
                .buttonStyle(PBGoldButtonStyle())
                .padding(.top, PBSpacing.sm)
            }
            .padding(.horizontal)
        }
        .background(PBColors.deepSpaceNavy)
        .navigationTitle("Intel Drops")
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }
}

struct IntelCard: View {
    let date: String
    let title: String
    let summary: String
    let sourceURL: String?
    let frontierTier: FrontierTier?
    let truthSignal: TruthSignal?
    let credibilityScore: Int?
    let hypeScore: Int?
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

            if frontierTier != nil || truthSignal != nil {
                FlowRow(spacing: 6) {
                    if let frontierTier {
                        IntelBadge(title: frontierTier.title, color: frontierTierColor(frontierTier))
                    }
                    if let truthSignal {
                        IntelBadge(title: truthSignal.title, color: truthSignalColor(truthSignal))
                    }
                    if let credibilityScore {
                        IntelBadge(title: "Credibility \(credibilityScore)", color: PBColors.bioGreen)
                    }
                    if let hypeScore {
                        IntelBadge(title: "Hype \(hypeScore)", color: PBColors.moltenGold)
                    }
                }
            }

            if isLocked {
                Text("Unlock the full briefing for the neutral summary, why the program matters, and the linked source context.")
                    .font(PBFont.bodySmall)
                    .foregroundStyle(PBColors.textSecondary)
                    .lineLimit(3)
            } else {
                Text(summary)
                    .font(PBFont.bodySmall)
                    .foregroundStyle(PBColors.textSecondary)
                    .lineLimit(3)
            }

            if let sourceURL {
                Text(sourceURL)
                    .font(PBFont.labelSmall)
                    .foregroundStyle(PBColors.electricBlue)
                    .lineLimit(1)
            } else if frontierTier == .mythical {
                Text("No primary source packet linked yet.")
                    .font(PBFont.labelSmall)
                    .foregroundStyle(PBColors.textMuted)
            }

            HStack(spacing: 6) {
                Text("Unlock briefing")
                    .font(PBFont.labelSmall)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
            }
            .foregroundStyle(PBColors.moltenGold)
        }
        .pbCard(isPremium: true)
    }
}

#Preview {
    IntelDropView()
        .preferredColorScheme(.dark)
}
