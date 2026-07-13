import Foundation

struct OnboardingGoalOption: Equatable {
    let name: String
    let icon: String
}

enum OnboardingGoalCatalog {
    static let options: [OnboardingGoalOption] = [
        .init(name: "Anti-Aging", icon: "sparkles"),
        .init(name: "Weight Loss", icon: "flame.fill"),
        .init(name: "Muscle Growth", icon: "figure.strengthtraining.traditional"),
        .init(name: "Cognitive", icon: "brain.head.profile.fill"),
        .init(name: "Recovery", icon: "bandage.fill"),
        .init(name: "Sleep", icon: "moon.fill"),
        .init(name: "Skin & Hair", icon: "face.smiling.fill"),
        .init(name: "Longevity", icon: "hourglass"),
        .init(name: "Mood", icon: "sun.max.fill"),
        .init(name: "Sexual Health", icon: "heart.fill")
    ]

    static let featured = options
}

enum JourneyScreenCopy {
    static let emptyStateTitle = "No active peptides"
    static let emptyStateDetail = "Tap below to add your first peptide."
    static let emptyStateActionTitle = "Start Tracker"
    static let emptyStateHint = "Fast setup. Start with one."
    static let stackHeaderTitle = "Your tracker"
    static let stackHeaderEmptyTitle = "Start your tracker"
    static let stackHeaderDetail = "Record user-entered routines and reminders."
}

enum StackEntryCatalog {
    static let frequencies: [(key: String, label: String)] = [
        ("daily", "Daily"),
        ("eod", "Every Other Day"),
        ("weekly", "Weekly")
    ]

    static let routes = ["SC injection", "IM injection", "Oral"]
    static let doseUnits = ["mg", "mcg", "IU"]

    static func frequencyKey(for sourceFrequency: String?) -> String {
        let normalized = sourceFrequency?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased() ?? ""

        if normalized.contains("week") { return "weekly" }
        if normalized.contains("every other") || normalized.contains("eod") { return "eod" }
        return "daily"
    }

    static func effectiveFrequency(savedFrequency: String, sourceFrequency: String?) -> String {
        let saved = savedFrequency.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let sourceKey = frequencyKey(for: sourceFrequency)

        // Early builds defaulted every new log item to daily. If a source-backed
        // profile clearly says weekly, prefer the safer source schedule for display.
        if saved == "daily", sourceKey == "weekly" {
            return sourceKey
        }

        return saved.isEmpty ? sourceKey : saved
    }

    static func doseUnitKey(for sourceDose: String?) -> String {
        let normalized = sourceDose?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased() ?? ""

        if normalized.contains("mcg") || normalized.contains("µg") { return "mcg" }
        if normalized.contains("iu") { return "IU" }
        return "mg"
    }
}

enum PeptideHeroCardCopy {
    static func evidenceStat(for peptide: Peptide) -> String {
        peptide.verificationStatus == .draft ? "Review" : "\(peptide.evidenceScore)/100"
    }

    static func summaryTags(for peptide: Peptide) -> [String] {
        var tags: [String] = []
        tags.append(primaryUseTag(for: peptide))

        if let regulatory = regulatoryTag(for: peptide) {
            tags.append(regulatory)
        }

        if let evidence = evidenceTag(for: peptide), !tags.contains(evidence) {
            tags.append(evidence)
        }

        if let safety = safetyTag(for: peptide), !tags.contains(safety) {
            tags.append(safety)
        }

        if let source = sourceTag(for: peptide), !tags.contains(source) {
            tags.append(source)
        }

        let uniqueTags = Array(NSOrderedSet(array: tags).compactMap { $0 as? String })
            .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

        return Array(uniqueTags.prefix(3))
    }

    static func compactBenefitLabel(_ text: String) -> String {
        let lower = text.lowercased()
        if lower.contains("not a verified") || lower.contains("unverified") { return "Unverified" }
        if lower.contains("protocol") { return "Use caution" }
        if lower.contains("hype") || lower.contains("talk") { return "High attention" }
        if lower.contains("community") { return "Community watch" }
        if lower.contains("watchlist") || lower.contains("watch") { return "Watchlist" }
        if lower.contains("frontier") { return "Frontier" }
        if lower.contains("fibrosis") && lower.contains("inflammation") { return "Fibrosis/inflammation" }
        if lower.contains("wound") && lower.contains("healing") { return "Wound-healing research" }
        if lower.contains("dermatology") { return "Dermatology" }
        if lower.contains("glp") || lower.contains("metabolic") { return "Metabolic" }
        if lower.contains("weight") || lower.contains("fat") { return "Weight" }
        if lower.contains("diabetes") { return "Type 2 diabetes" }
        if lower.contains("comparator") { return "Class compare" }
        if lower.contains("human-use") || lower.contains("human use") { return "Human evidence" }
        if lower.contains("clinical") || lower.contains("trial") { return "Trials" }
        if lower.contains("repair") { return "Repair" }
        if lower.contains("recovery") { return "Recovery" }
        if lower.contains("sleep") { return "Sleep" }
        if lower.contains("cognitive") || lower.contains("neuro") { return "Brain" }
        if lower.contains("longevity") || lower.contains("aging") { return "Longevity" }
        if lower.contains("experimental") { return "Experimental" }

        let compactWords = text
            .replacingOccurrences(of: " interest", with: "")
            .replacingOccurrences(of: " use", with: "")
            .split(separator: " ")
            .prefix(2)
            .map(String.init)
            .filter { $0.caseInsensitiveCompare("and") != .orderedSame }

        return compactWords.joined(separator: " ")
    }

    private static func primaryUseTag(for peptide: Peptide) -> String {
        switch peptide.category {
        case .recovery: "Recovery Support"
        case .antiAging: "Healthy Aging"
        case .weightLoss: "Weight Loss"
        case .muscleGrowth: "Muscle Growth"
        case .cognitive: "Cognitive Support"
        case .sleep: "Sleep Support"
        case .sexualHealth: "Sexual Health"
        case .skinHair: "Skin & Hair"
        case .longevity: "Longevity"
        case .moodAnxiety: "Mood Support"
        case .immune: "Immune Support"
        case .experimental: "Research Watch"
        }
    }

    private static func regulatoryTag(for peptide: Peptide) -> String? {
        if peptide.verificationStatus == .blocked { return "Regulatory Warning" }

        return switch peptide.developmentStage {
        case .approved: "FDA Approved"
        case .phase3: "Phase 3 Trial"
        case .phase2: "Phase 2 Trial"
        case .phase1: "Phase 1 Trial"
        case .preclinical: "Preclinical"
        case .experimental: "Research Use Only"
        case .unclear: nil
        }
    }

    private static func evidenceTag(for peptide: Peptide) -> String? {
        switch peptide.evidenceBand {
        case .approvedHumanUse, .lateStageClinical:
            peptide.evidenceScore >= 85 ? "Strong Evidence" : "Human Data"
        case .midStageClinical, .earlyStageClinical:
            "Human Studies"
        case .preclinical:
            "Animal Data"
        case .unclear:
            "Needs Review"
        }
    }

    private static func safetyTag(for peptide: Peptide) -> String? {
        if peptide.verificationStatus == .blocked { return "Use Caution" }
        if peptide.verificationStatus == .draft { return "Verify First" }
        if peptide.safetySources.isEmpty || peptide.sideEffects == nil {
            return peptide.evidenceScore < 45 ? "Safety Unknown" : nil
        }
        return nil
    }

    private static func sourceTag(for peptide: Peptide) -> String? {
        if peptide.displaySourceCount >= 8 { return "Source Backed" }
        if peptide.displaySourceCount == 0 { return "Limited Sources" }
        return nil
    }
}

enum CopyRedundancy {
    static func isNearDuplicate(_ candidate: String, of reference: String) -> Bool {
        let candidateTokens = meaningfulTokens(in: candidate)
        let referenceTokens = meaningfulTokens(in: reference)

        guard candidateTokens.count >= 3, referenceTokens.count >= 3 else {
            return normalized(candidate) == normalized(reference)
        }

        let overlap = candidateTokens.intersection(referenceTokens)
        let overlapRatio = Double(overlap.count) / Double(min(candidateTokens.count, referenceTokens.count))
        return overlapRatio >= 0.62
    }

    private static func meaningfulTokens(in text: String) -> Set<String> {
        Set(
            normalized(text)
                .split(separator: " ")
                .map(String.init)
                .filter { token in
                    token.count > 2 && !stopwords.contains(token)
                }
        )
    }

    private static func normalized(_ text: String) -> String {
        text
            .lowercased()
            .replacingOccurrences(of: "[^a-z0-9]+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static let stopwords: Set<String> = [
        "and", "the", "for", "with", "through", "which", "may", "help",
        "into", "from", "that", "this", "are", "can", "not", "its"
    ]
}

struct JourneyAmountDisplay: Equatable {
    let amount: String
    let unit: String

    var formatted: String {
        let trimmedAmount = amount.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedUnit = unit.trimmingCharacters(in: .whitespacesAndNewlines)

        if trimmedAmount.isEmpty { return "—" }
        if trimmedUnit.isEmpty { return trimmedAmount }
        return "\(trimmedAmount) \(trimmedUnit)"
    }

    static func make(amount: String, fallbackUnit: String) -> JourneyAmountDisplay {
        let trimmed = amount.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return JourneyAmountDisplay(amount: "—", unit: "")
        }

        let parts = trimmed.split(separator: " ").map(String.init)
        if parts.count > 1 {
            return JourneyAmountDisplay(amount: parts[0], unit: parts.dropFirst().joined(separator: " "))
        }

        return JourneyAmountDisplay(amount: trimmed, unit: fallbackUnit)
    }
}

struct StackDoseInput: Equatable {
    var amount: String
    var unit: String

    var formattedDose: String {
        "\(normalizedAmount) \(unit)"
    }

    var validationError: String? {
        let trimmed = normalizedAmount
        guard !trimmed.isEmpty else { return nil }
        guard let value = Double(trimmed) else { return "Enter a number." }
        guard value > 0 else { return "Amount must be above zero." }
        guard value < 10_000 else { return "Amount looks unusually high. Check the unit." }
        return nil
    }

    var isReadyToSave: Bool {
        !normalizedAmount.isEmpty && validationError == nil
    }

    private var normalizedAmount: String {
        amount.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

enum RouteDisplayName {
    static func make(_ rawValue: String) -> String {
        switch rawValue.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "subq", "subcutaneous", "sc", "sc injection", "under skin", "under the skin":
            return "SC injection"
        case "im", "intramuscular", "im injection":
            return "IM injection"
        case "iv", "intravenous":
            return "IV"
        case "oral":
            return "Oral"
        case "nasal":
            return "Nasal"
        case "topical":
            return "Topical"
        default:
            return rawValue
        }
    }

    static func defaultUnit(for route: String) -> String {
        switch route.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        default:
            return ""
        }
    }
}

extension EvidenceBand {
    var compactLabel: String {
        switch self {
        case .approvedHumanUse:
            return "Approved"
        case .lateStageClinical:
            return "Late-stage"
        case .midStageClinical:
            return "Mid-stage"
        case .earlyStageClinical:
            return "Early-stage"
        case .preclinical:
            return "Preclinical"
        case .unclear:
            return "Unclear"
        }
    }

    var quickReadLabel: String {
        switch self {
        case .approvedHumanUse:
            return "Approved human use"
        case .lateStageClinical:
            return "Late-stage clinical"
        case .midStageClinical:
            return "Mid-stage clinical"
        case .earlyStageClinical:
            return "Early-stage clinical"
        case .preclinical:
            return "Preclinical"
        case .unclear:
            return "Evidence unclear"
        }
    }
}

enum StackMembership {
    static func isAlreadyTracking(peptideID: String, activePeptideIDs: [String]) -> Bool {
        activePeptideIDs.contains(peptideID)
    }
}

enum SecretLabScreenCopy {
    static let intro = "Before it goes mainstream."
    static let featuredTitle = "Secret Lab"
    static let featuredCTA = "Open Lab"
    static let featuredUnlockLine = "Unlock source links and curated frontier briefs."
}

struct PeptideSafetyUsageSummary: Equatable {
    let purpose: String
    let route: String
    let doseStatus: String
    let frequency: String
    let safetyStatus: String
    let avoidNote: String
    let hasActionableSourceContext: Bool

    static func make(for peptide: Peptide) -> PeptideSafetyUsageSummary {
        PeptideSafetyUsageSummary(
            purpose: purposeContext(for: peptide),
            route: routeText(for: peptide),
            doseStatus: doseStatus(for: peptide),
            frequency: peptide.dosage?.frequency ?? "Not established",
            safetyStatus: safetyStatus(for: peptide),
            avoidNote: avoidNote(for: peptide),
            hasActionableSourceContext: peptide.hasSourceBackedDosage || peptide.hasSourceBackedSafety
        )
    }

    private static func purposeContext(for peptide: Peptide) -> String {
        if peptide.verificationStatus == .draft {
            return "\(peptide.category.rawValue) watchlist context"
        }

        if peptide.developmentStage == .approved {
            return "\(peptide.category.rawValue) approved-use reference"
        }

        return "\(peptide.category.rawValue) research context"
    }

    private static func routeText(for peptide: Peptide) -> String {
        guard !peptide.administrationRoutes.isEmpty else {
            return peptide.verificationStatus == .draft ? "Hidden until sourced" : "Check sources"
        }

        return peptide.administrationRoutes.map(\.displayName).joined(separator: " + ")
    }

    private static func doseStatus(for peptide: Peptide) -> String {
        if peptide.hasSourceBackedDosage { return "Sources linked" }
        if peptide.dosage != nil { return "Needs source check" }
        return "No approved human dosing"
    }

    private static func safetyStatus(for peptide: Peptide) -> String {
        switch peptide.verificationStatus {
        case .blocked:
            return "Regulatory caution"
        case .draft:
            return "Verify sources first"
        case .verified, .partiallyVerified:
            if let sideEffects = peptide.sideEffects,
               let firstSentence = sideEffects
                    .split(separator: ".")
                    .map(String.init)
                    .first?
                    .trimmingCharacters(in: .whitespacesAndNewlines),
               !firstSentence.isEmpty {
                return firstSentence.hasSuffix(".") ? firstSentence : "\(firstSentence)."
            }
            return peptide.hasSourceBackedSafety ? "See linked safety notes" : "Clinician review"
        }
    }

    private static func avoidNote(for peptide: Peptide) -> String {
        switch peptide.verificationStatus {
        case .blocked:
            return "Avoid outside regulated care"
        case .draft:
            return "Do not use as a protocol"
        case .verified, .partiallyVerified:
            if peptide.hasSourceBackedSafety {
                return "Review safety warnings"
            }
            return "No safety guide"
        }
    }
}
