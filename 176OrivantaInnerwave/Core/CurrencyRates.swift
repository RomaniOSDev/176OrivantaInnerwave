//
//  CurrencyRates.swift
//  176OrivantaInnerwave
//

import Foundation

enum CurrencyRates {
    static let baseCode = "USD"

    /// Static illustrative rates: 1 USD = rate units of currency.
    static let rateFromOneUSD: [String: Double] = [
        "USD": 1.0,
        "EUR": 0.92,
        "GBP": 0.79,
        "JPY": 149.0,
        "CHF": 0.88,
        "CAD": 1.36,
        "AUD": 1.52,
        "NZD": 1.64,
        "SEK": 10.5,
        "NOK": 10.7,
        "DKK": 6.9,
        "PLN": 4.0,
        "MXN": 17.0,
        "INR": 83.0,
        "CNY": 7.2,
        "KRW": 1330.0,
        "SGD": 1.35,
        "HKD": 7.8,
        "TRY": 32.0,
        "ZAR": 18.5,
        "BRL": 5.0
    ]

    static var allCodes: [String] {
        rateFromOneUSD.keys.sorted()
    }

    static func displayLine(for code: String) -> String {
        let rate = rateFromOneUSD[code] ?? 1.0
        return "1 USD = \(formatNumber(rate)) \(code)"
    }

    static func convert(amount: Double, from fromCode: String, to toCode: String) -> Double {
        let fromRate = rateFromOneUSD[fromCode] ?? 1.0
        let toRate = rateFromOneUSD[toCode] ?? 1.0
        guard fromRate > 0, toRate > 0 else { return amount }
        let inUSD = amount / fromRate
        return inUSD * toRate
    }

    private static func formatNumber(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.maximumFractionDigits = 4
        formatter.minimumFractionDigits = value == floor(value) ? 0 : 2
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "%.4f", value)
    }
}
