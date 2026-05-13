//
//  WishlistViewModel.swift
//  176OrivantaInnerwave
//

import Combine
import Foundation

@MainActor
final class WishlistViewModel: ObservableObject {
    @Published var isPresentingEditor = false
    @Published var editingDestination: WishlistDestination?
    @Published var draftName = ""
    @Published var draftNotes = ""
    @Published var draftFlag = ""
    @Published var draftDate = Date()
    @Published var draftCountry = ""
    @Published var draftRegion = ""
    @Published var draftHasEndDate = false
    @Published var draftEndDate = Date()
    @Published var draftTripPurpose = ""
    @Published var draftBudgetSummary = ""
    @Published var draftHighlights = ""
    @Published var draftTransportNote = ""
    @Published var validationMessage: String?
    @Published var shakeToken: CGFloat = 0
    @Published var listRefreshToken = false

    func beginAdd() {
        editingDestination = nil
        draftName = ""
        draftNotes = ""
        draftFlag = "🏳️"
        draftDate = Date()
        draftCountry = ""
        draftRegion = ""
        draftHasEndDate = false
        draftEndDate = Date()
        draftTripPurpose = ""
        draftBudgetSummary = ""
        draftHighlights = ""
        draftTransportNote = ""
        validationMessage = nil
        isPresentingEditor = true
    }

    func beginEdit(_ destination: WishlistDestination) {
        editingDestination = destination
        draftName = destination.name
        draftNotes = destination.notes
        draftFlag = destination.countryFlag
        draftDate = destination.plannedDate
        draftCountry = destination.country
        draftRegion = destination.region
        draftHasEndDate = destination.plannedEndDate != nil
        draftEndDate = destination.plannedEndDate ?? destination.plannedDate
        draftTripPurpose = destination.tripPurpose
        draftBudgetSummary = destination.budgetSummary
        draftHighlights = destination.highlights
        draftTransportNote = destination.transportNote
        validationMessage = nil
        isPresentingEditor = true
    }

    func validate() -> Bool {
        let trimmed = draftName.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            validationMessage = "Please enter a destination name."
            shakeToken += 1
            HapticFeedback.warning()
            return false
        }
        validationMessage = nil
        return true
    }

    func buildDestination() -> WishlistDestination {
        let trimmedName = draftName.trimmingCharacters(in: .whitespacesAndNewlines)
        let endDate: Date? = draftHasEndDate ? draftEndDate : nil
        if let editingDestination {
            return WishlistDestination(
                id: editingDestination.id,
                name: trimmedName,
                notes: draftNotes,
                countryFlag: draftFlag.isEmpty ? "🏳️" : draftFlag,
                plannedDate: draftDate,
                visited: editingDestination.visited,
                country: draftCountry.trimmingCharacters(in: .whitespacesAndNewlines),
                region: draftRegion.trimmingCharacters(in: .whitespacesAndNewlines),
                plannedEndDate: endDate,
                tripPurpose: draftTripPurpose,
                budgetSummary: draftBudgetSummary,
                highlights: draftHighlights,
                transportNote: draftTransportNote
            )
        }
        return WishlistDestination(
            id: UUID(),
            name: trimmedName,
            notes: draftNotes,
            countryFlag: draftFlag.isEmpty ? "🏳️" : draftFlag,
            plannedDate: draftDate,
            visited: false,
            country: draftCountry.trimmingCharacters(in: .whitespacesAndNewlines),
            region: draftRegion.trimmingCharacters(in: .whitespacesAndNewlines),
            plannedEndDate: endDate,
            tripPurpose: draftTripPurpose,
            budgetSummary: draftBudgetSummary,
            highlights: draftHighlights,
            transportNote: draftTransportNote
        )
    }
}
