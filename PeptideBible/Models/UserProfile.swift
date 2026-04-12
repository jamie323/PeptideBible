import Foundation
import SwiftData

// MARK: - User Profile (SwiftData — local)

@Model
final class UserProfile {
    var knowledgeLevel: String // beginner, intermediate, expert
    var currentPeptides: [String]
    var goals: [String]
    var interestedInSecret: Bool
    var subscriptionStatus: String // free, monthly, yearly
    var onboardingComplete: Bool
    var createdAt: Date

    init(
        knowledgeLevel: String = "beginner",
        currentPeptides: [String] = [],
        goals: [String] = [],
        interestedInSecret: Bool = false,
        subscriptionStatus: String = "free",
        onboardingComplete: Bool = false
    ) {
        self.knowledgeLevel = knowledgeLevel
        self.currentPeptides = currentPeptides
        self.goals = goals
        self.interestedInSecret = interestedInSecret
        self.subscriptionStatus = subscriptionStatus
        self.onboardingComplete = onboardingComplete
        self.createdAt = .now
    }
}

// MARK: - Dose Log (SwiftData — local)

@Model
final class DoseLog {
    var peptideID: UUID
    var peptideName: String
    var timestamp: Date
    var doseAmount: Double
    var doseUnit: String
    var route: String // SubQ, IM, Oral, Nasal
    var injectionSite: String?
    var notes: String?
    var wasTaken: Bool
    var wasSkipped: Bool

    init(
        peptideID: UUID,
        peptideName: String,
        timestamp: Date = .now,
        doseAmount: Double,
        doseUnit: String = "mcg",
        route: String = "SubQ",
        injectionSite: String? = nil,
        notes: String? = nil,
        wasTaken: Bool = true,
        wasSkipped: Bool = false
    ) {
        self.peptideID = peptideID
        self.peptideName = peptideName
        self.timestamp = timestamp
        self.doseAmount = doseAmount
        self.doseUnit = doseUnit
        self.route = route
        self.injectionSite = injectionSite
        self.notes = notes
        self.wasTaken = wasTaken
        self.wasSkipped = wasSkipped
    }
}

// MARK: - Active Peptide (SwiftData — local)

@Model
final class ActivePeptide {
    var peptideID: UUID
    var peptideName: String
    var dosage: Double
    var doseUnit: String
    var frequency: String // daily, eod, twice_weekly, weekly
    var route: String
    var startDate: Date
    var endDate: Date?
    var reminderHour: Int
    var reminderMinute: Int
    var reminderWindowMins: Int
    var supplyRemaining: Double?
    var supplyUnit: String?
    var isActive: Bool

    init(
        peptideID: UUID,
        peptideName: String,
        dosage: Double,
        doseUnit: String = "mcg",
        frequency: String = "daily",
        route: String = "SubQ",
        startDate: Date = .now,
        reminderHour: Int = 8,
        reminderMinute: Int = 0,
        reminderWindowMins: Int = 60
    ) {
        self.peptideID = peptideID
        self.peptideName = peptideName
        self.dosage = dosage
        self.doseUnit = doseUnit
        self.frequency = frequency
        self.route = route
        self.startDate = startDate
        self.endDate = nil
        self.reminderHour = reminderHour
        self.reminderMinute = reminderMinute
        self.reminderWindowMins = reminderWindowMins
        self.supplyRemaining = nil
        self.supplyUnit = nil
        self.isActive = true
    }
}

// MARK: - Health Metric (SwiftData — local)

@Model
final class HealthMetric {
    var date: Date
    var energy: Int? // 1-5
    var mood: Int?
    var recovery: Int?
    var pain: Int?
    var sleepQuality: Int?
    var skin: Int?
    var weight: Double?
    var notes: String?

    init(date: Date = .now) {
        self.date = date
    }
}

// MARK: - Progress Photo (SwiftData — local)

@Model
final class ProgressPhoto {
    var date: Date
    var imageData: Data?
    var peptideIDs: [UUID]
    var caption: String?

    init(date: Date = .now, imageData: Data? = nil, peptideIDs: [UUID] = [], caption: String? = nil) {
        self.date = date
        self.imageData = imageData
        self.peptideIDs = peptideIDs
        self.caption = caption
    }
}

// MARK: - Bookmark (SwiftData — local)

@Model
final class PeptideBookmark {
    var peptideID: UUID
    var peptideName: String
    var listType: String // active, wishlist, archive
    var notes: String?
    var createdAt: Date

    init(peptideID: UUID, peptideName: String, listType: String = "wishlist", notes: String? = nil) {
        self.peptideID = peptideID
        self.peptideName = peptideName
        self.listType = listType
        self.notes = notes
        self.createdAt = .now
    }
}

// MARK: - Protocol (SwiftData — local)

@Model
final class DoseProtocol {
    var name: String
    var peptidesConfig: [ProtocolEntry]
    var durationWeeks: Int?
    var notes: String?
    var isTemplate: Bool

    init(name: String, peptidesConfig: [ProtocolEntry] = [], durationWeeks: Int? = nil, notes: String? = nil, isTemplate: Bool = false) {
        self.name = name
        self.peptidesConfig = peptidesConfig
        self.durationWeeks = durationWeeks
        self.notes = notes
        self.isTemplate = isTemplate
    }
}

struct ProtocolEntry: Codable, Hashable {
    var peptideID: UUID
    var peptideName: String
    var dosage: Double
    var doseUnit: String
    var frequency: String
    var route: String
}
