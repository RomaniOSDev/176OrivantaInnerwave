//
//  AppStorage.swift
//  176OrivantaInnerwave
//

import Combine
import Foundation
import SwiftUI

@MainActor
final class TravelDataStore: ObservableObject {
    private let defaults = UserDefaults.standard
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    @Published var hasSeenOnboarding: Bool = false
    @Published var wishlistDestinations: [WishlistDestination] = []
    @Published var trips: [Trip] = []
    @Published var selectedTripId: UUID?
    @Published var checklistItems: [ChecklistItem] = []
    @Published var preferredCurrencies: [String] = []
    @Published var favoritePhrases: [PhraseEntry] = []
    @Published var worldClockCities: [ClockCity] = []

    @Published var totalSessionsCompleted: Int = 0
    @Published var totalMinutesUsed: Int = 0
    @Published var streakDays: Int = 0
    @Published var lastActivityDate: Date?
    @Published var achievementsUnlocked: [String: Date] = [:]

    @Published var destinationsAdded: Int = 0
    @Published var checklistsCompleted: Int = 0
    @Published var phrasesViewed: Int = 0
    @Published var conversionsRun: Int = 0
    @Published var tripsCompleted: Int = 0

    private var countedTripsForDestinations: Set<UUID> = []

    private enum Keys {
        static let hasSeenOnboarding = "hasSeenOnboarding"
        static let wishlistDestinations = "wishlistDestinations"
        static let trips = "trips"
        static let selectedTripId = "selectedTripId"
        static let checklistItems = "checklistItems"
        static let preferredCurrencies = "preferredCurrencies"
        static let favoritePhrases = "favoritePhrases"
        static let worldClockCities = "worldClockCities"
        static let totalSessionsCompleted = "totalSessionsCompleted"
        static let totalMinutesUsed = "totalMinutesUsed"
        static let streakDays = "streakDays"
        static let lastActivityDate = "lastActivityDate"
        static let achievementsUnlocked = "achievementsUnlocked"
        static let destinationsAdded = "destinationsAdded"
        static let checklistsCompleted = "checklistsCompleted"
        static let phrasesViewed = "phrasesViewed"
        static let conversionsRun = "conversionsRun"
        static let tripsCompleted = "tripsCompleted"
        static let countedTripsForDestinations = "countedTripsForDestinations"
    }

    init() {
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
        loadFromDisk()
        ensureTripSelection()
        _ = syncAchievements()
    }

    func loadFromDisk() {
        hasSeenOnboarding = defaults.bool(forKey: Keys.hasSeenOnboarding)
        wishlistDestinations = decode([WishlistDestination].self, forKey: Keys.wishlistDestinations) ?? []
        trips = decode([Trip].self, forKey: Keys.trips) ?? []
        if let idString = defaults.string(forKey: Keys.selectedTripId), let id = UUID(uuidString: idString) {
            selectedTripId = id
        } else {
            selectedTripId = trips.first?.id
        }
        checklistItems = decode([ChecklistItem].self, forKey: Keys.checklistItems) ?? []
        preferredCurrencies = decode([String].self, forKey: Keys.preferredCurrencies) ?? []
        favoritePhrases = decode([PhraseEntry].self, forKey: Keys.favoritePhrases) ?? []
        worldClockCities = decode([ClockCity].self, forKey: Keys.worldClockCities) ?? []

        totalSessionsCompleted = defaults.integer(forKey: Keys.totalSessionsCompleted)
        totalMinutesUsed = defaults.integer(forKey: Keys.totalMinutesUsed)
        streakDays = defaults.integer(forKey: Keys.streakDays)
        if defaults.object(forKey: Keys.lastActivityDate) != nil {
            lastActivityDate = defaults.object(forKey: Keys.lastActivityDate) as? Date
        }
        achievementsUnlocked = decode([String: Date].self, forKey: Keys.achievementsUnlocked) ?? [:]

        destinationsAdded = defaults.integer(forKey: Keys.destinationsAdded)
        checklistsCompleted = defaults.integer(forKey: Keys.checklistsCompleted)
        phrasesViewed = defaults.integer(forKey: Keys.phrasesViewed)
        conversionsRun = defaults.integer(forKey: Keys.conversionsRun)
        tripsCompleted = defaults.integer(forKey: Keys.tripsCompleted)

        let countedArray = decode([UUID].self, forKey: Keys.countedTripsForDestinations) ?? []
        countedTripsForDestinations = Set(countedArray)
    }

    private func persist() {
        defaults.set(hasSeenOnboarding, forKey: Keys.hasSeenOnboarding)
        encode(wishlistDestinations, forKey: Keys.wishlistDestinations)
        encode(trips, forKey: Keys.trips)
        if let selectedTripId {
            defaults.set(selectedTripId.uuidString, forKey: Keys.selectedTripId)
        } else {
            defaults.removeObject(forKey: Keys.selectedTripId)
        }
        encode(checklistItems, forKey: Keys.checklistItems)
        encode(preferredCurrencies, forKey: Keys.preferredCurrencies)
        encode(favoritePhrases, forKey: Keys.favoritePhrases)
        encode(worldClockCities, forKey: Keys.worldClockCities)

        defaults.set(totalSessionsCompleted, forKey: Keys.totalSessionsCompleted)
        defaults.set(totalMinutesUsed, forKey: Keys.totalMinutesUsed)
        defaults.set(streakDays, forKey: Keys.streakDays)
        if let lastActivityDate {
            defaults.set(lastActivityDate, forKey: Keys.lastActivityDate)
        } else {
            defaults.removeObject(forKey: Keys.lastActivityDate)
        }
        encode(achievementsUnlocked, forKey: Keys.achievementsUnlocked)

        defaults.set(destinationsAdded, forKey: Keys.destinationsAdded)
        defaults.set(checklistsCompleted, forKey: Keys.checklistsCompleted)
        defaults.set(phrasesViewed, forKey: Keys.phrasesViewed)
        defaults.set(conversionsRun, forKey: Keys.conversionsRun)
        defaults.set(tripsCompleted, forKey: Keys.tripsCompleted)
        encode(Array(countedTripsForDestinations), forKey: Keys.countedTripsForDestinations)
    }

    private func encode<T: Encodable>(_ value: T, forKey key: String) {
        if let data = try? encoder.encode(value) {
            defaults.set(data, forKey: key)
        }
    }

    private func decode<T: Decodable>(_ type: T.Type, forKey key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? decoder.decode(T.self, from: data)
    }

    func finishOnboarding() {
        hasSeenOnboarding = true
        persist()
    }

    func recordSessionCompleted() {
        totalSessionsCompleted += 1
        persist()
    }

    func addForegroundMinutes(_ minutes: Int) {
        guard minutes > 0 else { return }
        totalMinutesUsed += minutes
        persist()
    }

    func recordMeaningfulAction() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        if let last = lastActivityDate {
            let lastDay = calendar.startOfDay(for: last)
            if calendar.isDate(lastDay, inSameDayAs: today) {
                lastActivityDate = today
            } else if let yesterday = calendar.date(byAdding: .day, value: -1, to: today),
                      calendar.isDate(lastDay, inSameDayAs: yesterday) {
                streakDays += 1
                lastActivityDate = today
            } else {
                streakDays = 1
                lastActivityDate = today
            }
        } else {
            streakDays = max(streakDays, 1)
            lastActivityDate = today
        }
        persist()
    }

    @discardableResult
    func registerPhraseViews(count: Int) -> [String] {
        guard count > 0 else { return [] }
        phrasesViewed += count
        recordMeaningfulAction()
        persist()
        return syncAchievements()
    }

    @discardableResult
    func registerConversionRun() -> [String] {
        conversionsRun += 1
        recordMeaningfulAction()
        persist()
        return syncAchievements()
    }

    func addWishlistDestination(_ destination: WishlistDestination) {
        wishlistDestinations.append(destination)
        destinationsAdded += 1
        recordMeaningfulAction()
        persist()
        syncAchievements()
    }

    func updateWishlistDestination(_ destination: WishlistDestination) {
        guard let index = wishlistDestinations.firstIndex(where: { $0.id == destination.id }) else { return }
        wishlistDestinations[index] = destination
        handleVisitedToggleIfNeeded(destination)
        persist()
        syncAchievements()
    }

    func setWishlistVisited(id: UUID, visited: Bool) {
        guard let index = wishlistDestinations.firstIndex(where: { $0.id == id }) else { return }
        wishlistDestinations[index].visited = visited
        handleVisitedToggleIfNeeded(wishlistDestinations[index])
        persist()
        syncAchievements()
    }

    private func handleVisitedToggleIfNeeded(_ destination: WishlistDestination) {
        guard destination.visited else { return }
        guard countedTripsForDestinations.contains(destination.id) == false else { return }
        countedTripsForDestinations.insert(destination.id)
        tripsCompleted += 1
    }

    func deleteWishlistDestination(id: UUID) {
        wishlistDestinations.removeAll { $0.id == id }
        persist()
    }

    func moveWishlist(from source: IndexSet, to destination: Int) {
        wishlistDestinations.move(fromOffsets: source, toOffset: destination)
        persist()
    }

    func addTrip(name: String) -> Trip {
        let trip = Trip(id: UUID(), name: name)
        trips.append(trip)
        if selectedTripId == nil {
            selectedTripId = trip.id
        }
        recordMeaningfulAction()
        persist()
        return trip
    }

    func updateTrip(_ trip: Trip) {
        guard let index = trips.firstIndex(where: { $0.id == trip.id }) else { return }
        trips[index] = trip
        persist()
    }

    func deleteTrip(id: UUID) {
        trips.removeAll { $0.id == id }
        checklistItems.removeAll { $0.tripId == id }
        if selectedTripId == id {
            selectedTripId = trips.first?.id
        }
        persist()
    }

    func selectTrip(id: UUID) {
        selectedTripId = id
        persist()
    }

    private func ensureTripSelection() {
        if trips.isEmpty {
            let trip = Trip(id: UUID(), name: "My Trip")
            trips = [trip]
            selectedTripId = trip.id
            persist()
            return
        }
        if let selectedTripId, trips.contains(where: { $0.id == selectedTripId }) == false {
            self.selectedTripId = trips.first?.id
            persist()
        }
        if selectedTripId == nil {
            selectedTripId = trips.first?.id
            persist()
        }
    }

    var currentTripItems: [ChecklistItem] {
        guard let selectedTripId else { return [] }
        return checklistItems.filter { $0.tripId == selectedTripId }
    }

    func reorderChecklistItems(for tripId: UUID, currentOrder: [ChecklistItem], from source: IndexSet, to destination: Int) {
        var slice = currentOrder
        slice.move(fromOffsets: source, toOffset: destination)
        checklistItems.removeAll { $0.tripId == tripId }
        checklistItems.append(contentsOf: slice)
        persist()
    }

    func categoriesForCurrentTrip() -> [String] {
        Array(Set(currentTripItems.map(\.category))).sorted()
    }

    func addChecklistItem(name: String, category: String) {
        guard let selectedTripId else { return }
        let item = ChecklistItem(id: UUID(), tripId: selectedTripId, name: name, category: category, isPacked: false)
        checklistItems.append(item)
        recordMeaningfulAction()
        persist()
    }

    func updateChecklistItem(_ item: ChecklistItem) {
        guard let index = checklistItems.firstIndex(where: { $0.id == item.id }) else { return }
        checklistItems[index] = item
        recordMeaningfulAction()
        persist()
    }

    func deleteChecklistItem(id: UUID) {
        checklistItems.removeAll { $0.id == id }
        persist()
    }

    func completeChecklistForCurrentTrip() {
        checklistsCompleted += 1
        recordMeaningfulAction()
        persist()
        syncAchievements()
    }

    func setPreferredCurrencies(_ codes: [String]) {
        preferredCurrencies = codes
        persist()
    }

    func addPreferredCurrency(_ code: String) {
        guard preferredCurrencies.contains(code) == false else { return }
        preferredCurrencies.append(code)
        persist()
    }

    func removePreferredCurrency(_ code: String) {
        preferredCurrencies.removeAll { $0 == code }
        persist()
    }

    func movePreferredCurrencies(from source: IndexSet, to destination: Int) {
        preferredCurrencies.move(fromOffsets: source, toOffset: destination)
        persist()
    }

    func addWorldClockCity(name: String, timeZoneIdentifier: String) {
        let city = ClockCity(id: UUID(), name: name, timeZoneIdentifier: timeZoneIdentifier)
        worldClockCities.append(city)
        recordMeaningfulAction()
        persist()
    }

    func deleteWorldClockCity(id: UUID) {
        worldClockCities.removeAll { $0.id == id }
        persist()
    }

    func moveWorldClockCities(from source: IndexSet, to destination: Int) {
        worldClockCities.move(fromOffsets: source, toOffset: destination)
        persist()
    }

    func addFavoritePhrase(text: String, translation: String) {
        let phrase = PhraseEntry(id: UUID(), text: text, translation: translation)
        favoritePhrases.append(phrase)
        recordMeaningfulAction()
        persist()
    }

    func deleteFavoritePhrase(id: UUID) {
        favoritePhrases.removeAll { $0.id == id }
        persist()
    }

    func resetAllData() {
        if let domain = Bundle.main.bundleIdentifier, domain.isEmpty == false {
            defaults.removePersistentDomain(forName: domain)
            defaults.synchronize()
        } else {
            let keys = [
                Keys.hasSeenOnboarding,
                Keys.wishlistDestinations,
                Keys.trips,
                Keys.selectedTripId,
                Keys.checklistItems,
                Keys.preferredCurrencies,
                Keys.favoritePhrases,
                Keys.worldClockCities,
                Keys.totalSessionsCompleted,
                Keys.totalMinutesUsed,
                Keys.streakDays,
                Keys.lastActivityDate,
                Keys.achievementsUnlocked,
                Keys.destinationsAdded,
                Keys.checklistsCompleted,
                Keys.phrasesViewed,
                Keys.conversionsRun,
                Keys.tripsCompleted,
                Keys.countedTripsForDestinations
            ]
            keys.forEach { defaults.removeObject(forKey: $0) }
        }
        wishlistDestinations = []
        trips = []
        selectedTripId = nil
        checklistItems = []
        preferredCurrencies = []
        favoritePhrases = []
        worldClockCities = []
        totalSessionsCompleted = 0
        totalMinutesUsed = 0
        streakDays = 0
        lastActivityDate = nil
        achievementsUnlocked = [:]
        destinationsAdded = 0
        checklistsCompleted = 0
        phrasesViewed = 0
        conversionsRun = 0
        tripsCompleted = 0
        countedTripsForDestinations = []
        hasSeenOnboarding = false
        ensureTripSelection()
        persist()
        NotificationCenter.default.post(name: .dataReset, object: nil)
    }

    /// Returns newly unlocked achievement titles for banners.
    @discardableResult
    func syncAchievements() -> [String] {
        var newlyUnlocked: [String] = []
        for achievement in AchievementDefinition.allCases {
            let unlocked = achievement.isUnlocked(
                destinationsAdded: destinationsAdded,
                checklistsCompleted: checklistsCompleted,
                phrasesViewed: phrasesViewed,
                conversionsRun: conversionsRun,
                tripsCompleted: tripsCompleted
            )
            guard unlocked else { continue }
            if achievementsUnlocked[achievement.rawValue] == nil {
                achievementsUnlocked[achievement.rawValue] = Date()
                newlyUnlocked.append(achievement.title)
            }
        }
        if newlyUnlocked.isEmpty == false {
            persist()
        }
        return newlyUnlocked
    }

    func achievementUnlockedDate(for achievement: AchievementDefinition) -> Date? {
        achievementsUnlocked[achievement.rawValue]
    }

    func handleDataResetNotification() {
        loadFromDisk()
        ensureTripSelection()
        objectWillChange.send()
    }
}
