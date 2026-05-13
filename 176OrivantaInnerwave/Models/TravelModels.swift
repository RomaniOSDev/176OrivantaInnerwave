//
//  TravelModels.swift
//  176OrivantaInnerwave
//

import Foundation

struct WishlistDestination: Identifiable, Equatable {
    let id: UUID
    var name: String
    var notes: String
    var countryFlag: String
    var plannedDate: Date
    var visited: Bool
    /// Country or territory name (e.g. Italy).
    var country: String
    /// State, province, or area within the country.
    var region: String
    /// Optional end of trip for a date range.
    var plannedEndDate: Date?
    /// Leisure, business, family, etc.
    var tripPurpose: String
    /// Free-form budget notes (currency, rough amount).
    var budgetSummary: String
    /// Must-see places or top priorities.
    var highlights: String
    /// How you plan to get there (flight, train, drive).
    var transportNote: String

    init(
        id: UUID,
        name: String,
        notes: String,
        countryFlag: String,
        plannedDate: Date,
        visited: Bool,
        country: String = "",
        region: String = "",
        plannedEndDate: Date? = nil,
        tripPurpose: String = "",
        budgetSummary: String = "",
        highlights: String = "",
        transportNote: String = ""
    ) {
        self.id = id
        self.name = name
        self.notes = notes
        self.countryFlag = countryFlag
        self.plannedDate = plannedDate
        self.visited = visited
        self.country = country
        self.region = region
        self.plannedEndDate = plannedEndDate
        self.tripPurpose = tripPurpose
        self.budgetSummary = budgetSummary
        self.highlights = highlights
        self.transportNote = transportNote
    }
}

extension WishlistDestination: Codable {
    private enum CodingKeys: String, CodingKey {
        case id, name, notes, countryFlag, plannedDate, visited
        case country, region, plannedEndDate, tripPurpose, budgetSummary, highlights, transportNote
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        notes = try c.decode(String.self, forKey: .notes)
        countryFlag = try c.decode(String.self, forKey: .countryFlag)
        plannedDate = try c.decode(Date.self, forKey: .plannedDate)
        visited = try c.decode(Bool.self, forKey: .visited)
        country = try c.decodeIfPresent(String.self, forKey: .country) ?? ""
        region = try c.decodeIfPresent(String.self, forKey: .region) ?? ""
        plannedEndDate = try c.decodeIfPresent(Date.self, forKey: .plannedEndDate)
        tripPurpose = try c.decodeIfPresent(String.self, forKey: .tripPurpose) ?? ""
        budgetSummary = try c.decodeIfPresent(String.self, forKey: .budgetSummary) ?? ""
        highlights = try c.decodeIfPresent(String.self, forKey: .highlights) ?? ""
        transportNote = try c.decodeIfPresent(String.self, forKey: .transportNote) ?? ""
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(notes, forKey: .notes)
        try c.encode(countryFlag, forKey: .countryFlag)
        try c.encode(plannedDate, forKey: .plannedDate)
        try c.encode(visited, forKey: .visited)
        try c.encode(country, forKey: .country)
        try c.encode(region, forKey: .region)
        try c.encodeIfPresent(plannedEndDate, forKey: .plannedEndDate)
        try c.encode(tripPurpose, forKey: .tripPurpose)
        try c.encode(budgetSummary, forKey: .budgetSummary)
        try c.encode(highlights, forKey: .highlights)
        try c.encode(transportNote, forKey: .transportNote)
    }
}

extension WishlistDestination {
    var locationSubtitle: String {
        let r = region.trimmingCharacters(in: .whitespacesAndNewlines)
        let co = country.trimmingCharacters(in: .whitespacesAndNewlines)
        if r.isEmpty, co.isEmpty { return "" }
        if r.isEmpty { return co }
        if co.isEmpty { return r }
        return "\(r) · \(co)"
    }

    var dateSummary: String {
        let df = DateFormatter()
        df.dateStyle = .medium
        df.timeStyle = .none
        let start = df.string(from: plannedDate)
        guard let end = plannedEndDate else { return start }
        let endStr = df.string(from: end)
        if endStr == start { return start }
        return "\(start) – \(endStr)"
    }
}

struct Trip: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
}

struct ChecklistItem: Identifiable, Codable, Equatable {
    let id: UUID
    var tripId: UUID
    var name: String
    var category: String
    var isPacked: Bool
}

struct PhraseEntry: Identifiable, Codable, Equatable {
    let id: UUID
    var text: String
    var translation: String
}

struct ClockCity: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var timeZoneIdentifier: String
}

struct PhraseCategoryContent: Identifiable, Equatable, Hashable {
    let id: String
    let title: String
    let phrases: [PhraseLine]

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: PhraseCategoryContent, rhs: PhraseCategoryContent) -> Bool {
        lhs.id == rhs.id
    }
}

struct PhraseLine: Identifiable, Equatable, Hashable {
    let id: String
    let text: String
    let translation: String

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: PhraseLine, rhs: PhraseLine) -> Bool {
        lhs.id == rhs.id
    }
}
