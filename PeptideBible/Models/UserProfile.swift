import Foundation
import SwiftData

// MARK: - User Profile (SwiftData — local)

@Model
final class UserProfile {
    var knowledgeLevel: String // beginner, intermediate, expert
    var currentPeptides: [String]
    var selectedGoals: [String]
    var interestedInSecret: Bool
    var subscriptionStatus: String // free, monthly, yearly
    var onboardingComplete: Bool
    var onboardingCompletedAt: Date?
    var createdAt: Date

    init(
        knowledgeLevel: String = "beginner",
        currentPeptides: [String] = [],
        selectedGoals: [String] = [],
        interestedInSecret: Bool = false,
        subscriptionStatus: String = "free",
        onboardingComplete: Bool = false
    ) {
        self.knowledgeLevel = knowledgeLevel
        self.currentPeptides = currentPeptides
        self.selectedGoals = selectedGoals
        self.interestedInSecret = interestedInSecret
        self.subscriptionStatus = subscriptionStatus
        self.onboardingComplete = onboardingComplete
        self.onboardingCompletedAt = nil
        self.createdAt = .now
    }
}

// MARK: - Dose Log (SwiftData — local)

@Model
final class DoseLog {
    var peptideID: String
    var peptideName: String
    var timestamp: Date
    var doseAmount: String
    var route: String // SubQ, IM, Oral, Nasal
    var injectionSite: String?
    var notes: String?
    var wasTaken: Bool
    var wasSkipped: Bool

    init(
        peptideID: String = "",
        peptideName: String = "",
        timestamp: Date = .now,
        doseAmount: String = "",
        route: String = "SubQ",
        injectionSite: String? = nil,
        notes: String? = nil,
        wasTaken: Bool = false,
        wasSkipped: Bool = false
    ) {
        self.peptideID = peptideID
        self.peptideName = peptideName
        self.timestamp = timestamp
        self.doseAmount = doseAmount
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
    var peptideID: String
    var peptideName: String
    var dosage: String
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
        peptideID: String = "",
        peptideName: String = "",
        dosage: String = "",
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

