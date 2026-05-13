//
//  ReferenceView.swift
//  176OrivantaInnerwave
//

import SwiftUI

struct ReferenceView: View {
    @EnvironmentObject private var store: TravelDataStore
    @EnvironmentObject private var bannerController: AchievementBannerController
    @StateObject private var viewModel = ReferenceViewModel()
    @Environment(\.scenePhase) private var scenePhase
    @State private var segment = 0

    var body: some View {
        NavigationStack {
            ZStack {
                LayeredBackgroundView()
                VStack(spacing: 12) {
                    Picker("Reference mode", selection: $segment) {
                        Text("Currency").tag(0)
                        Text("Phrases").tag(1)
                        Text("World Clocks").tag(2)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 10)
                    .onChange(of: segment) { _ in
                        HapticFeedback.lightTap()
                        playReferenceFeedback()
                    }
                    .padding(.horizontal, 12)
                    .appSoftElevatedCard(cornerRadius: 18)

                    Group {
                        switch segment {
                        case 0:
                            currencyContent
                        case 1:
                            phrasesContent
                        default:
                            clocksContent
                        }
                    }
                    .opacity(viewModel.contentFade)
                    .animation(.easeInOut(duration: 0.25), value: viewModel.contentFade)
                }
                .padding(.bottom, 8)
            }
            .navigationTitle("Reference")
            .sheet(isPresented: $viewModel.isPresentingAddCurrency) {
                addCurrencySheet
            }
            .sheet(isPresented: $viewModel.isPresentingAddCity) {
                addCitySheet
            }
        }
    }

    private func playReferenceFeedback() {
        HapticFeedback.lightTap()
        SystemSounds.play(SystemSounds.tock)
        viewModel.triggerContentFade()
    }

    private var currencyContent: some View {
        List {
            if store.preferredCurrencies.isEmpty {
                Section {
                    VStack(spacing: 14) {
                        Image(systemName: "globe")
                            .font(.system(size: 56))
                            .foregroundStyle(Color.appAccent)
                        Text("No currencies yet. Add your first!")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(Color.appTextPrimary)
                            .multilineTextAlignment(.center)
                        Text("Track static USD reference rates offline and convert amounts instantly.")
                            .font(.subheadline)
                            .foregroundStyle(Color.appTextSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                }
                .listRowBackground(Color.clear)
            } else {
                Section(header: Text("Rates (1 USD)").foregroundStyle(Color.appTextSecondary)) {
                    ForEach(store.preferredCurrencies, id: \.self) { code in
                        Text(CurrencyRates.displayLine(for: code))
                            .foregroundStyle(Color.appTextPrimary)
                    }
                    .onMove { from, to in
                        HapticFeedback.lightTap()
                        var list = store.preferredCurrencies
                        list.move(fromOffsets: from, toOffset: to)
                        store.setPreferredCurrencies(list)
                    }
                }
            }

            Section(header: Text("Quick calculation").foregroundStyle(Color.appTextSecondary)) {
                TextField("Amount", text: $viewModel.amountText)
                    .keyboardType(.decimalPad)
                    .foregroundStyle(Color.appTextPrimary)
                    .shake(trigger: viewModel.shakeToken)
                if let message = viewModel.validationMessage {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(Color.red.opacity(0.85))
                }
                HStack {
                    Picker("From", selection: $viewModel.fromCode) {
                        ForEach(CurrencyRates.allCodes, id: \.self) { code in
                            Text(code).tag(code)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(Color.appPrimary)
                    Picker("To", selection: $viewModel.toCode) {
                        ForEach(CurrencyRates.allCodes, id: \.self) { code in
                            Text(code).tag(code)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(Color.appPrimary)
                }
                if let value = parsedAmount() {
                    Text("Result: \(formatNumber(CurrencyRates.convert(amount: value, from: viewModel.fromCode, to: viewModel.toCode))) \(viewModel.toCode)")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.appAccent)
                }
                Button {
                    applyConversion()
                } label: {
                    Text("Apply Conversion")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.appBackground)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(AppVisualChrome.primaryButtonFill))
                        .compositingGroup()
                        .shadow(color: AppVisualChrome.shadowGlowPrimary.color, radius: 10, y: 4)
                }
                .buttonStyle(ScaleTapButtonStyle())
                .listRowBackground(Color.clear)
            }

            Section {
                Button {
                    HapticFeedback.lightTap()
                    viewModel.isPresentingAddCurrency = true
                } label: {
                    Text("Add Currency")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.appPrimary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(AppVisualChrome.rimStroke, lineWidth: 2))
                }
                .buttonStyle(ScaleTapButtonStyle())
                .listRowBackground(Color.clear)
            }
        }
        .scrollContentBackground(.hidden)
        .listStyle(.insetGrouped)
        .environment(\.editMode, store.preferredCurrencies.isEmpty ? .constant(.inactive) : .constant(.active))
    }

    private var phrasesContent: some View {
        List {
            Section(header: Text("Phrase categories").foregroundStyle(Color.appTextSecondary)) {
                ForEach(PhraseLibrary.categories) { category in
                    DisclosureGroup(
                        isExpanded: Binding(
                            get: { viewModel.expandedPhraseCategories.contains(category.id) },
                            set: { isOn in
                                if isOn {
                                    viewModel.expandedPhraseCategories.insert(category.id)
                                    bannerController.enqueue(store.registerPhraseViews(count: category.phrases.count))
                                    playReferenceFeedback()
                                } else {
                                    viewModel.expandedPhraseCategories.remove(category.id)
                                }
                            }
                        )
                    ) {
                        ForEach(category.phrases) { phrase in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(phrase.text)
                                    .font(.body.weight(.semibold))
                                    .foregroundStyle(Color.appTextPrimary)
                                Text(phrase.translation)
                                    .font(.subheadline)
                                    .foregroundStyle(Color.appTextSecondary)
                                Button {
                                    saveFavorite(phrase)
                                } label: {
                                    Label("Save to favorites", systemImage: "star.fill")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(Color.appPrimary)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    } label: {
                        Text(category.title)
                            .foregroundStyle(Color.appTextPrimary)
                    }
                }
            }
            if store.favoritePhrases.isEmpty == false {
                Section(header: Text("Favorites").foregroundStyle(Color.appTextSecondary)) {
                    ForEach(store.favoritePhrases) { phrase in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(phrase.text)
                                .foregroundStyle(Color.appTextPrimary)
                            Text(phrase.translation)
                                .font(.footnote)
                                .foregroundStyle(Color.appTextSecondary)
                        }
                        .swipeActions {
                            Button(role: .destructive) {
                                store.deleteFavoritePhrase(id: phrase.id)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .listStyle(.insetGrouped)
    }

    private var clocksContent: some View {
        List {
            if store.worldClockCities.isEmpty {
                Section {
                    VStack(spacing: 12) {
                        Image(systemName: "clock.fill")
                            .font(.system(size: 52))
                            .foregroundStyle(Color.appAccent)
                        Text("Tap to add cities and compare local times while you travel.")
                            .font(.subheadline)
                            .foregroundStyle(Color.appTextSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                }
                .listRowBackground(Color.clear)
            } else {
                Section(header: Text("Cities").foregroundStyle(Color.appTextSecondary)) {
                    ForEach(store.worldClockCities) { city in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(city.name)
                                .font(.headline.weight(.semibold))
                                .foregroundStyle(Color.appTextPrimary)
                            if scenePhase == .active {
                                TimelineView(.periodic(from: .now, by: 1)) { context in
                                    Text(timeString(for: city, date: context.date))
                                        .font(.title3.monospacedDigit().weight(.medium))
                                        .foregroundStyle(Color.appAccent)
                                }
                            } else {
                                Text("Paused while inactive")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(Color.appTextSecondary)
                            }
                            Text(city.timeZoneIdentifier)
                                .font(.caption)
                                .foregroundStyle(Color.appTextSecondary)
                        }
                        .padding(.vertical, 6)
                    }
                    .onMove { from, to in
                        HapticFeedback.lightTap()
                        store.moveWorldClockCities(from: from, to: to)
                    }
                }
            }

            Section {
                Button {
                    HapticFeedback.lightTap()
                    viewModel.newCityName = ""
                    viewModel.validationMessage = nil
                    viewModel.isPresentingAddCity = true
                } label: {
                    Text("Add City")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.appBackground)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(AppVisualChrome.primaryButtonFill))
                        .compositingGroup()
                        .shadow(color: AppVisualChrome.shadowGlowPrimary.color, radius: 10, y: 4)
                }
                .buttonStyle(ScaleTapButtonStyle())
                .listRowBackground(Color.clear)
            }
        }
        .scrollContentBackground(.hidden)
        .listStyle(.insetGrouped)
        .environment(\.editMode, store.worldClockCities.isEmpty ? .constant(.inactive) : .constant(.active))
    }

    private var addCurrencySheet: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                List {
                    ForEach(CurrencyRates.allCodes.filter { store.preferredCurrencies.contains($0) == false }, id: \.self) { code in
                        Button {
                            HapticFeedback.lightTap()
                            store.addPreferredCurrency(code)
                            playReferenceFeedback()
                            viewModel.isPresentingAddCurrency = false
                        } label: {
                            HStack {
                                Text(code)
                                    .foregroundStyle(Color.appTextPrimary)
                                Spacer()
                                Image(systemName: "plus.circle.fill")
                                    .foregroundStyle(Color.appPrimary)
                            }
                        }
                        .appFormRowSurface()
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Add Currency")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        HapticFeedback.lightTap()
                        viewModel.isPresentingAddCurrency = false
                    }
                }
            }
            .appThemedNavigationChrome()
        }
    }

    private var addCitySheet: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                Form {
                    Section(header: Text("City").foregroundStyle(Color.appTextSecondary)) {
                        TextField("Display name", text: $viewModel.newCityName)
                            .foregroundStyle(Color.appTextPrimary)
                            .shake(trigger: viewModel.shakeToken)
                            .appFormRowSurface()
                        if let message = viewModel.validationMessage {
                            Text(message)
                                .font(.footnote)
                                .foregroundStyle(Color.red.opacity(0.85))
                                .appFormRowSurface()
                        }
                        Picker("Time zone", selection: $viewModel.newCityTimeZone) {
                            ForEach(TimeZoneCatalog.commonIdentifiers, id: \.self) { id in
                                Text("\(id) — \(TimeZoneCatalog.displayName(for: id))").tag(id)
                            }
                        }
                        .foregroundStyle(Color.appTextPrimary)
                        .appFormRowSurface()
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color.appBackground)
            }
            .navigationTitle("Add Clock")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        HapticFeedback.lightTap()
                        viewModel.isPresentingAddCity = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveCity()
                    }
                    .foregroundStyle(Color.appPrimary)
                }
            }
            .appThemedNavigationChrome()
        }
    }

    private func parsedAmount() -> Double? {
        let normalized = viewModel.amountText.replacingOccurrences(of: ",", with: ".")
        return Double(normalized)
    }

    private func formatNumber(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 0
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
    }

    private func applyConversion() {
        guard parsedAmount() != nil else {
            HapticFeedback.warning()
            viewModel.validationMessage = "Enter a valid number."
            viewModel.shakeToken += 1
            return
        }
        viewModel.validationMessage = nil
        HapticFeedback.lightTap()
        SystemSounds.play(SystemSounds.tock)
        bannerController.enqueue(store.registerConversionRun())
        viewModel.triggerContentFade()
    }

    private func saveFavorite(_ phrase: PhraseLine) {
        HapticFeedback.mediumImpact()
        SystemSounds.play(SystemSounds.tock)
        store.addFavoritePhrase(text: phrase.text, translation: phrase.translation)
        SuccessFeedback.playStandardSuccess()
    }

    private func saveCity() {
        guard viewModel.validateCity() else { return }
        let name = viewModel.newCityName.trimmingCharacters(in: .whitespacesAndNewlines)
        store.addWorldClockCity(name: name, timeZoneIdentifier: viewModel.newCityTimeZone)
        playReferenceFeedback()
        viewModel.isPresentingAddCity = false
    }

    private func timeString(for city: ClockCity, date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeZone = TimeZone(identifier: city.timeZoneIdentifier)
        formatter.dateStyle = .medium
        formatter.timeStyle = .medium
        return formatter.string(from: date)
    }
}
