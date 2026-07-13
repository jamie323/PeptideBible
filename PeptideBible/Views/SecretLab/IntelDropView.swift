import SwiftUI

struct IntelDropView: View {
    @State private var vm = IntelDropViewModel()
    @State private var showPaywall = false

    var body: some View {
        ScrollView {
            VStack(spacing: PB.Space.s6) {
                Text("PREMIUM BRIEFINGS")
                    .font(.system(size: 11, weight: .black, design: .monospaced))
                    .tracking(1.8)
                    .foregroundStyle(PB.Gold.g500)
                    .padding(.top)

                Text("Intel Drops")
                    .font(PBType.title1)
                    .foregroundStyle(PB.Gold.g500)

                Text("Premium briefings built from named public sources, current watchlist programs, and clearly labeled research context.")
                    .font(PBType.bodySmall)
                    .foregroundStyle(PB.Text.secondary)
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

                Button("Unlock Peptide Pass") {
                    showPaywall = true
                }
                .buttonStyle(PBGoldButtonStyle())
                .padding(.top, PB.Space.s2)
            }
            .padding(.horizontal)
        }
        .background(PB.Section.deepSpaceNavy)
        .navigationTitle("Intel Drops")
        .fullScreenCover(isPresented: $showPaywall) {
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
        VStack(alignment: .leading, spacing: PB.Space.s4) {
            HStack {
                Text(date)
                    .font(PBType.micro)
                    .foregroundStyle(PB.Gold.g500)
                Spacer()
                if isLocked {
                    Image(systemName: "lock.fill")
                        .font(.caption)
                        .foregroundStyle(PB.Gold.g500)
                }
            }

            Text(title)
                .font(PBType.sans(17, weight: .semibold, relativeTo: .body))
                .foregroundStyle(PB.Text.primary)

            if frontierTier != nil || truthSignal != nil {
                FlowRow(spacing: 6) {
                    if let frontierTier {
                        IntelBadge(title: frontierTier.title, color: frontierTierColor(frontierTier))
                    }
                    if let truthSignal {
                        IntelBadge(title: truthSignal.title, color: truthSignalColor(truthSignal))
                    }
                    if let credibilityScore {
                        IntelBadge(title: "Credibility \(credibilityScore)", color: PB.Semantic.ok)
                    }
                    if let hypeScore {
                        IntelBadge(title: "Hype \(hypeScore)", color: PB.Gold.g500)
                    }
                }
            }

            if isLocked {
                Text("Unlock the full briefing for the neutral summary, why the program matters, and the linked source context.")
                    .font(PBType.sans(13, relativeTo: .footnote))
                    .foregroundStyle(PB.Text.secondary)
                    .lineLimit(3)
            } else {
                Text(summary)
                    .font(PBType.sans(13, relativeTo: .footnote))
                    .foregroundStyle(PB.Text.secondary)
                    .lineLimit(3)
            }

            if let sourceURL {
                Text(sourceURL)
                    .font(PBType.sans(13, weight: .semibold, relativeTo: .footnote))
                    .foregroundStyle(PB.Section.electricBlue)
                    .lineLimit(1)
            } else if frontierTier == .mythical {
                Text("No primary source linked yet.")
                    .font(PBType.sans(13, weight: .semibold, relativeTo: .footnote))
                    .foregroundStyle(PB.Text.tertiary)
            }

            HStack(spacing: 6) {
                Text("Unlock briefing")
                    .font(PBType.sans(13, weight: .semibold, relativeTo: .footnote))
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
            }
            .foregroundStyle(PB.Gold.g500)
        }
        .pbCard(isPremium: true)
    }
}

#Preview {
    IntelDropView()
        .preferredColorScheme(.dark)
}
