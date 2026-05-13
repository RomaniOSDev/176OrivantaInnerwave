//
//  PackingViewModel.swift
//  176OrivantaInnerwave
//

import Combine
import Foundation

@MainActor
final class PackingViewModel: ObservableObject {
    @Published var isPresentingItemEditor = false
    @Published var editingItem: ChecklistItem?
    @Published var draftName = ""
    @Published var draftCategory = "Clothing"
    @Published var validationMessage: String?
    @Published var shakeToken: CGFloat = 0
    @Published var isPresentingTripSheet = false
    @Published var newTripName = ""

    func beginAddItem() {
        editingItem = nil
        draftName = ""
        draftCategory = "Clothing"
        validationMessage = nil
        isPresentingItemEditor = true
    }

    func beginEditItem(_ item: ChecklistItem) {
        editingItem = item
        draftName = item.name
        draftCategory = item.category
        validationMessage = nil
        isPresentingItemEditor = true
    }

    func validateItem() -> Bool {
        let trimmed = draftName.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            validationMessage = "Please enter an item name."
            shakeToken += 1
            HapticFeedback.warning()
            return false
        }
        validationMessage = nil
        return true
    }

    func buildItem(tripId: UUID) -> ChecklistItem {
        let trimmed = draftName.trimmingCharacters(in: .whitespacesAndNewlines)
        if let editingItem {
            return ChecklistItem(
                id: editingItem.id,
                tripId: tripId,
                name: trimmed,
                category: draftCategory.isEmpty ? "General" : draftCategory,
                isPacked: editingItem.isPacked
            )
        }
        return ChecklistItem(
            id: UUID(),
            tripId: tripId,
            name: trimmed,
            category: draftCategory.isEmpty ? "General" : draftCategory,
            isPacked: false
        )
    }

    func validateTripName() -> Bool {
        let trimmed = newTripName.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            validationMessage = "Please enter a trip name."
            shakeToken += 1
            HapticFeedback.warning()
            return false
        }
        validationMessage = nil
        return true
    }
}
