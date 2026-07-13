import SwiftUI

// MARK: - GetStartedView (redesign v1, step 11)
// Implements `S11Ready` — 3 free-tier peptide cards + "What to do first"
// checklist card + primary CTA with tertiary Bible-Pass hint.

struct GetStartedView: View {
    var knowledgeLevel: String = "Beginner"
    var selectedGoals: [String] = []
    var currentPeptides: [String] = []
    var interestedInSecret = false
    var onNext: () -> Void = {}
    var onBack: () -> Void = {}

    private struct Starter: Identifiable {
        let id: UUID
        let name: String
        let sub: String
        let score: Int
        let icon: String
        let reason: String
        let badge: String
        let badgeStyle: PBBadge.Style
    }

    private var starters: [Starter] {
        PersonalizedRecommendationEngine.starterDeck(
            goals: selectedGoals,
            currentPeptides: currentPeptides,
            interestedInSecret: interestedInSecret
        )
        .prefix(5)
        .map {
            Starter(
                id: $0.peptide.id,
                name: $0.peptide.name,
                sub: $0.peptide.useCaseLine,
                score: $0.peptide.verificationStatus == .draft ? 0 : $0.peptide.evidenceScore,
                icon: $0.peptide.peptideClass.icon,
                reason: $0.reason,
                badge: $0.peptide.isFree ? "FREE" : "PRO",
                badgeStyle: $0.peptide.isFree ? .ok : .blue
            )
        }
    }

    private var frontierPreviews: [Starter] {
        guard interestedInSecret else { return [] }
        return PersonalizedRecommendationEngine.frontierPreview(
            goals: selectedGoals,
            currentPeptides: currentPeptides
        )
        .prefix(3)
        .map {
            Starter(
                id: $0.peptide.id,
                name: $0.peptide.name,
                sub: $0.peptide.useCaseLine,
                score: $0.peptide.verificationStatus == .draft ? 0 : $0.peptide.evidenceScore,
                icon: $0.peptide.peptideClass.icon,
                reason: $0.reason,
                badge: $0.peptide.isFree ? "FREE" : ($0.peptide.verificationStatus == .draft ? "WATCH" : "PRO"),
                badgeStyle: $0.peptide.verificationStatus == .draft ? .warn : .blue
            )
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            OnboardingStep(
                step: 11,
                label: "Ready",
                title: "Your Starter Deck is ready.",
                onBack: onBack
            ) {
                VStack(alignment: .leading, spacing: PB.Space.s3) {
                    Text(starterSubtitle)
                        .font(PBType.body)
                        .foregroundColor(PB.Text.secondary)
                        .lineLimit(2)
                    ForEach(starters) { starter in
                        starterRow(starter)
                    }
                    if !frontierPreviews.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("FRONTIER WATCHLIST PREVIEW")
                                .pbMicro(color: PB.Gold.g500)
                                .pbMonoDynamicType()
                            Text("Research awareness only, not usage recommendations.")
                                .font(PBType.bodySmall)
                                .foregroundColor(PB.Text.secondary)
                            ForEach(frontierPreviews) { starter in
                                starterRow(starter)
                            }
                        }
                        .padding(.top, PB.Space.s2)
                    }
                }
            }
            PBOnboardingCTABar(
                primary: "Enter the Bible",
                onPrimary: onNext
            )
            .accessibilityLabel("Enter Peptide Bible")
        }
    }

    private func starterRow(_ starter: Starter) -> some View {
        HStack(spacing: 12) {
            Image(systemName: starter.icon)
                .font(.system(size: 18, weight: .regular))
                .foregroundColor(PB.Accent.a300)
                .frame(width: 40, height: 40)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(PB.Accent.bg)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(PB.Accent.a500.opacity(0.25), lineWidth: 1)
                        )
                )
            VStack(alignment: .leading, spacing: 2) {
                Text(starter.name)
                    .font(PBType.title3)
                    .foregroundColor(PB.Text.primary)
                Text(starter.sub)
                    .font(PBType.bodySmall)
                    .foregroundColor(PB.Text.secondary)
                    .lineLimit(1)
                Text(starter.reason)
                    .font(PBType.sans(11, weight: .heavy))
                    .foregroundColor(PB.Gold.g500)
                    .lineLimit(1)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 0) {
                Text("\(starter.score)")
                    .font(PBType.mono(17, weight: .semibold))
                    .foregroundColor(PB.Semantic.ok)
                Text("Evidence")
                    .pbMicro()
                    .pbMonoDynamicType()
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
            }
            PBBadge(text: starter.badge, style: starter.badgeStyle)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Surface.bg3)
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.md)
                        .stroke(PB.Hairline.regular, lineWidth: 1)
                )
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(starter.name), \(starter.sub), evidence \(starter.score)")
    }

    private var starterSubtitle: String {
        let goal = selectedGoals.first ?? "your goals"
        if interestedInSecret {
            return "Evidence-first starters from \(goal), with a separate Frontier preview below."
        }
        return "Built from \(goal), evidence strength, and your experience level."
    }
}

struct PersonalizedRecommendationEngine {
    struct Recommendation {
        let peptide: Peptide
        let reason: String
        let score: Int
    }

    static func starterDeck(
        goals: [String],
        currentPeptides: [String],
        interestedInSecret: Bool,
        catalog: [Peptide] = PeptideCatalog.build()
    ) -> [Recommendation] {
        let goalSet = Set(goals)
        let selectedCategories = GoalSearchViewModel.matchingCategories(for: goalSet)
        let currentNames = Set(currentPeptides.map { $0.lowercased() })

        let safeStarterCatalog = catalog.filter {
            $0.isFree &&
            $0.verificationStatus != .draft &&
            $0.verificationStatus != .blocked &&
            !$0.sourcePacket.isEmpty
        }

        let scored = safeStarterCatalog.map { peptide -> Recommendation in
            var score = 0
            if selectedCategories.contains(peptide.category) { score += 70 }
            if peptide.verificationStatus == .verified { score += 20 }
            if !peptide.sourcePacket.isEmpty { score += 12 }
            score += min(20, peptide.evidenceScore / 5)
            if currentNames.contains(peptide.name.lowercased()) {
                score -= 30
            }
            if peptide.verificationStatus == .blocked {
                score -= 120
            }
            let primaryGoal = goals.first
            return Recommendation(
                peptide: peptide,
                reason: PeptideSearchIndex.matchReason(for: peptide, goal: primaryGoal),
                score: score
            )
        }

        return scored
            .filter { $0.score > 0 }
            .sorted {
                if $0.score != $1.score { return $0.score > $1.score }
                return $0.peptide.popularityRank < $1.peptide.popularityRank
            }
    }

    static func frontierPreview(
        goals: [String],
        currentPeptides: [String],
        catalog: [Peptide] = PeptideCatalog.build()
    ) -> [Recommendation] {
        let goalSet = Set(goals)
        let selectedCategories = GoalSearchViewModel.matchingCategories(for: goalSet)
        let currentNames = Set(currentPeptides.map { $0.lowercased() })

        let scored = catalog
            .filter {
                !$0.isFree &&
                $0.verificationStatus != .blocked &&
                ($0.isSecret || $0.verificationStatus == .draft || $0.category == .experimental || $0.developmentStage == .phase3)
            }
            .map { peptide -> Recommendation in
                var score = 0
                if selectedCategories.contains(peptide.category) { score += 40 }
                if peptide.developmentStage == .phase3 { score += 22 }
                if peptide.trendDirection == .up { score += 14 }
                if !peptide.sourcePacket.isEmpty { score += 12 }
                if currentNames.contains(peptide.name.lowercased()) { score -= 20 }
                return Recommendation(
                    peptide: peptide,
                    reason: peptide.verificationStatus == .draft ? "Watchlist only" : PeptideSearchIndex.matchReason(for: peptide, goal: goals.first),
                    score: score
                )
            }

        return scored
            .filter { $0.score > 0 }
            .sorted {
                if $0.score != $1.score { return $0.score > $1.score }
                return $0.peptide.popularityRank < $1.peptide.popularityRank
            }
    }
}

#Preview {
    GetStartedView()
        .background(PB.Surface.bg1)
        .preferredColorScheme(.dark)
}
