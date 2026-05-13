//
//  ReferenceViewModel.swift
//  176OrivantaInnerwave
//

import Combine
import Foundation
import SwiftUI

@MainActor
final class ReferenceViewModel: ObservableObject {
    @Published var amountText: String = "1"
    @Published var fromCode: String = CurrencyRates.baseCode
    @Published var toCode: String = "EUR"
    @Published var expandedPhraseCategories: Set<String> = []
    @Published var isPresentingAddCurrency = false
    @Published var isPresentingAddCity = false
    @Published var newCityName = ""
    @Published var newCityTimeZone = TimeZoneCatalog.commonIdentifiers.first ?? "UTC"
    @Published var validationMessage: String?
    @Published var shakeToken: CGFloat = 0
    @Published var contentFade: Double = 1

    func triggerContentFade() {
        contentFade = 0.4
        withAnimation(.easeInOut(duration: 0.25)) {
            contentFade = 1
        }
    }

    func validateCity() -> Bool {
        let trimmed = newCityName.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            validationMessage = "Please enter a city label."
            shakeToken += 1
            HapticFeedback.warning()
            return false
        }
        validationMessage = nil
        return true
    }
}
