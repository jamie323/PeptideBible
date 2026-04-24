import SwiftUI

struct SecretLabView: View {
    @State private var showPaywall = false
    @State private var showFeaturedPreview = false
    private let secretLabArticles = ArticleCatalog.build()
        .filter { $0.category == .secretLab }
        .sorted { $0.publishedAt > $1.publishedAt }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: PBSpacing.md) {
                    VStack(spacing: PBSpacing.xs) {
                        Text("SECRET LAB")
                            .font(.system(size: 11, weight: .black, design: .monospaced))
                            .tracking(1.8)
                            .foregroundStyle(PBColors.moltenGold)

                        Text(SecretLabScreenCopy.featuredTitle)
                            .font(PBFont.sectionTitle)
                            .foregroundStyle(PBColors.moltenGold)
                            .multilineTextAlignment(.center)

                        Text(SecretLabScreenCopy.intro)
                            .font(PBFont.bodyMedium)
                            .foregroundStyle(PBColors.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, PBSpacing.lg)
                    .padding(.bottom, PBSpacing.sm)

                    VStack(spacing: PBSpacing.sm) {
                        HStack {
                            Image(systemName: "star.fill")
                                .foregroundStyle(PBColors.moltenGold)
                            Text("FEATURED")
                                .font(.system(size: 11, weight: .black, design: .monospaced))
                                .foregroundStyle(PBColors.moltenGold)
                                .tracking(2)
                            Spacer()
                        }

                        VStack(alignment: .leading, spacing: PBSpacing.sm) {
                            Text(featuredHeadline)
                                .font(.system(size: 22, weight: .black, design: .rounded))
                                .foregroundStyle(PBColors.textPrimary)
                                .lineLimit(1)

                            Text(featuredArticle?.body ?? "Secret Lab follows named public programs with visible trial records and dated source links.")
                                .font(PBFont.bodySmall)
                                .foregroundStyle(PBColors.textSecondary)
                                .lineLimit(1)

                            if let tier = featuredArticle?.frontierTier,
                               let signal = featuredArticle?.truthSignal {
                                Text("\(tier.title) • \(signal.title)")
                                    .font(PBFont.labelSmall)
                                    .foregroundStyle(PBColors.moltenGold)
                            }

                        }

                        Button {
                            showFeaturedPreview = true
                        } label: {
                            HStack(spacing: 6) {
                                Text(SecretLabScreenCopy.featuredCTA)
                                Spacer()
                                Image(systemName: "arrow.right.circle.fill")
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(PBGoldButtonStyle())
                    }
                    .padding(PBSpacing.md)
                    .background(
                        RoundedRectangle(cornerRadius: PBRadius.lg)
                            .fill(PBColors.cardDark)
                            .overlay(
                                RoundedRectangle(cornerRadius: PBRadius.lg)
                                    .stroke(PBColors.moltenGold.opacity(0.3), lineWidth: 1)
                            )
                    )
                    .padding(.horizontal)

                    VStack(spacing: PBSpacing.md) {
                        NavigationLink {
                            SecretLabSectionPreviewView(
                                title: "Verified Frontier",
                                subtitle: "Named programs with public records and the strongest visible trail",
                                icon: "waveform.path.ecg",
                                highlights: [
                                    "Monitor the programs with the clearest public trial or sponsor evidence.",
                                    "See why each compound earned a higher credibility score in the watchlist.",
                                    "Follow the most serious frontier contenders without mixing them with rumor-only compounds."
                                ]
                            ) {
                                showPaywall = true
                            }
                        } label: {
                            SecretLabSection(
                                icon: "waveform.path.ecg",
                                title: "Verified Frontier",
                                subtitle: "Best-backed future compounds",
                                count: verifiedFrontierArticles.count,
                                label: "Credible"
                            )
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            SecretLabSectionPreviewView(
                                title: "Speculative Frontier",
                                subtitle: "Interesting programs with meaningful signal but less certainty",
                                icon: "arrow.up.circle.fill",
                                highlights: [
                                    "Track compounds that look promising but still need more validation.",
                                    "Compare the hype cycle against the actual public evidence trail.",
                                    "Keep frontier curiosity separate from the stricter core reference library."
                                ]
                            ) {
                                showPaywall = true
                            }
                        } label: {
                            SecretLabSection(
                                icon: "arrow.up.circle.fill",
                                title: "Speculative Frontier",
                                subtitle: "Promising, but less certain",
                                count: speculativeFrontierArticles.count,
                                label: "Watchlist"
                            )
                        }
                        .buttonStyle(.plain)

                        NavigationLink {
                            SecretLabSectionPreviewView(
                                title: "Mythical / Unconfirmed",
                                subtitle: "Rumored or weakly surfaced compounds kept separate on purpose",
                                icon: "testtube.2",
                                highlights: [
                                    "Follow the sci-fi edge without confusing it for validated reference material.",
                                    "See which names have hype and conversation but no solid source packet yet.",
                                    "Use credibility and truth signals to separate curiosity from confidence."
                                ]
                            ) {
                                showPaywall = true
                            }
                        } label: {
                            SecretLabSection(
                                icon: "testtube.2",
                                title: "Mythical / Unconfirmed",
                                subtitle: "Rumors and weak signals",
                                count: mythicalArticles.count,
                                label: "Low Certainty"
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal)

                    Spacer(minLength: 120)
                }
            }
            .pbSectionBackground(PBColors.secretLabGradient, imageAsset: "HeroSecretLab")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(isPresented: $showFeaturedPreview) {
                SecretLabSectionPreviewView(
                    title: "Verified Frontier",
                    subtitle: "Named programs with public records and the strongest visible trail",
                    icon: "waveform.path.ecg",
                    highlights: [
                        "Monitor the programs with the clearest public trial or sponsor evidence.",
                        "See why each compound earned a higher credibility score in the watchlist.",
                        "Follow serious frontier contenders without mixing them with rumor-only names."
                    ]
                ) {
                    showPaywall = true
                }
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 6) {
                        Image(systemName: "crown.fill")
                            .foregroundStyle(PBColors.moltenGold)
                        Text("Secret Lab")
                            .font(PBFont.rounded(26, weight: .heavy))
                            .foregroundStyle(PBColors.moltenGold)
                    }
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }
}

private extension SecretLabView {
    var featuredArticle: Article? {
        verifiedFrontierArticles.first ?? speculativeFrontierArticles.first ?? mythicalArticles.first
    }

    var featuredHeadline: String {
        guard let title = featuredArticle?.title, !title.isEmpty else {
            return "Retatrutide"
        }
        return title.components(separatedBy: ":").first?.trimmingCharacters(in: .whitespacesAndNewlines) ?? title
    }

    var verifiedFrontierArticles: [Article] {
        secretLabArticles.filter { $0.frontierTier == .verifiedFrontier }
    }

    var speculativeFrontierArticles: [Article] {
        secretLabArticles.filter { $0.frontierTier == .speculativeFrontier }
    }

    var mythicalArticles: [Article] {
        secretLabArticles.filter { $0.frontierTier == .mythical }
    }
}

// MARK: - Mini Stat

struct MiniStat: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundStyle(color)
            Text(label)
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(PBColors.textMuted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, PBSpacing.xs)
        .background(PBColors.cardDarkElevated)
        .clipShape(RoundedRectangle(cornerRadius: PBRadius.sm))
    }
}

// MARK: - Secret Lab Section Card

struct SecretLabSection: View {
    let icon: String
    let title: String
    let subtitle: String
    let count: Int
    let label: String

    var body: some View {
        HStack(spacing: PBSpacing.md) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(PBColors.moltenGold)
                .frame(width: 44)

            VStack(alignment: .leading, spacing: 2) {
                Text(label.uppercased())
                    .font(.system(size: 10, weight: .black, design: .monospaced))
                    .tracking(1.2)
                    .foregroundStyle(PBColors.moltenGold.opacity(0.85))
                Text(title)
                    .font(PBFont.labelLarge)
                    .foregroundStyle(PBColors.textPrimary)
                Text(subtitle)
                    .font(PBFont.labelSmall)
                    .foregroundStyle(PBColors.textSecondary)
                    .lineLimit(1)
            }

            Spacer()

            HStack(spacing: 4) {
                Text("\(count)")
                    .font(PBFont.labelSmall)
                    .foregroundStyle(PBColors.moltenGold)
                Image(systemName: "lock.fill")
                    .font(.caption)
                    .foregroundStyle(PBColors.textMuted)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(PBColors.textMuted.opacity(0.8))
            }
        }
        .pbCard(isPremium: true)
    }
}

#Preview {
    SecretLabView()
        .preferredColorScheme(.dark)
}
