//
//  AchievementDefinitions.swift
//  176OrivantaInnerwave
//

import Foundation

enum AchievementDefinition: String, CaseIterable, Identifiable {
    case firstDestination
    case seasonedTraveler
    case packingPro
    case tourGuide
    case currencyConverter
    case frequentTraveler
    case tripPlannerGuru
    case polyglotExplorer

    var id: String { rawValue }

    var title: String {
        switch self {
        case .firstDestination: return "First Destination"
        case .seasonedTraveler: return "Seasoned Traveler"
        case .packingPro: return "Packing Pro"
        case .tourGuide: return "\"Tour Guide\""
        case .currencyConverter: return "Currency Converter"
        case .frequentTraveler: return "Frequent Traveler"
        case .tripPlannerGuru: return "Trip Planner Guru"
        case .polyglotExplorer: return "Polyglot Explorer"
        }
    }

    var detail: String {
        switch self {
        case .firstDestination: return "Added your first destination."
        case .seasonedTraveler: return "Added ten destinations."
        case .packingPro: return "Completed five packing checklists."
        case .tourGuide: return "Viewed ten phrases."
        case .currencyConverter: return "Ran currency conversions twenty times."
        case .frequentTraveler: return "Completed ten trips."
        case .tripPlannerGuru: return "Completed fifty trips."
        case .polyglotExplorer: return "Viewed fifty phrases."
        }
    }

    var systemImage: String {
        switch self {
        case .firstDestination: return "mappin.and.ellipse"
        case .seasonedTraveler: return "globe.americas.fill"
        case .packingPro: return "checkmark.circle.fill"
        case .tourGuide: return "text.bubble.fill"
        case .currencyConverter: return "dollarsign.circle.fill"
        case .frequentTraveler: return "airplane"
        case .tripPlannerGuru: return "calendar.badge.checkmark"
        case .polyglotExplorer: return "character.bubble.fill"
        }
    }

    func isUnlocked(destinationsAdded: Int, checklistsCompleted: Int, phrasesViewed: Int, conversionsRun: Int, tripsCompleted: Int) -> Bool {
        switch self {
        case .firstDestination: return destinationsAdded >= 1
        case .seasonedTraveler: return destinationsAdded >= 10
        case .packingPro: return checklistsCompleted >= 5
        case .tourGuide: return phrasesViewed >= 10
        case .currencyConverter: return conversionsRun >= 20
        case .frequentTraveler: return tripsCompleted >= 10
        case .tripPlannerGuru: return tripsCompleted >= 50
        case .polyglotExplorer: return phrasesViewed >= 50
        }
    }

    /// Raw progress toward the unlock threshold (current may exceed target after unlocked).
    func progressCounts(
        destinationsAdded: Int,
        checklistsCompleted: Int,
        phrasesViewed: Int,
        conversionsRun: Int,
        tripsCompleted: Int
    ) -> (current: Int, target: Int) {
        switch self {
        case .firstDestination: return (destinationsAdded, 1)
        case .seasonedTraveler: return (destinationsAdded, 10)
        case .packingPro: return (checklistsCompleted, 5)
        case .tourGuide: return (phrasesViewed, 10)
        case .currencyConverter: return (conversionsRun, 20)
        case .frequentTraveler: return (tripsCompleted, 10)
        case .tripPlannerGuru: return (tripsCompleted, 50)
        case .polyglotExplorer: return (phrasesViewed, 50)
        }
    }

    func progressFraction(
        destinationsAdded: Int,
        checklistsCompleted: Int,
        phrasesViewed: Int,
        conversionsRun: Int,
        tripsCompleted: Int
    ) -> Double {
        let (c, t) = progressCounts(
            destinationsAdded: destinationsAdded,
            checklistsCompleted: checklistsCompleted,
            phrasesViewed: phrasesViewed,
            conversionsRun: conversionsRun,
            tripsCompleted: tripsCompleted
        )
        guard t > 0 else { return 0 }
        return min(1, Double(c) / Double(t))
    }
}
