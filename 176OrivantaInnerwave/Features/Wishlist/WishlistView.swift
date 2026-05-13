//
//  WishlistView.swift
//  176OrivantaInnerwave
//

import SwiftUI

private enum WishlistRowFilter: String, CaseIterable {
    case all, upcoming, visited

    var title: String {
        switch self {
        case .all: return "All"
        case .upcoming: return "Planned"
        case .visited: return "Visited"
        }
    }
}

private enum WishlistSortMode: String, CaseIterable {
    case manual, byDate, byName

    var title: String {
        switch self {
        case .manual: return "Your order"
        case .byDate: return "By start date"
        case .byName: return "By name"
        }
    }

    var icon: String {
        switch self {
        case .manual: return "hand.draw"
        case .byDate: return "calendar"
        case .byName: return "textformat.abc"
        }
    }
}

struct WishlistView: View {
    @EnvironmentObject private var store: TravelDataStore
    @EnvironmentObject private var bannerController: AchievementBannerController
    @StateObject private var viewModel = WishlistViewModel()
    @State private var accentPulseId: UUID?
    @State private var showSuccessBadge = false
    @State private var editMode: EditMode = .inactive
    @State private var searchText = ""
    @State private var rowFilter: WishlistRowFilter = .all
    @State private var sortMode: WishlistSortMode = .manual

    private var searchQuery: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private var filteredDestinations: [WishlistDestination] {
        store.wishlistDestinations.filter { destination in
            if searchQuery.isEmpty == false {
                let blob = [
                    destination.name,
                    destination.notes,
                    destination.country,
                    destination.region,
                    destination.tripPurpose,
                    destination.highlights,
                    destination.transportNote
                ]
                .joined(separator: " ")
                .lowercased()
                guard blob.contains(searchQuery) else { return false }
            }
            switch rowFilter {
            case .all: return true
            case .upcoming: return destination.visited == false
            case .visited: return destination.visited
            }
        }
    }

    private var displayedDestinations: [WishlistDestination] {
        switch sortMode {
        case .manual:
            let idSet = Set(filteredDestinations.map(\.id))
            return store.wishlistDestinations.filter { idSet.contains($0.id) }
        case .byDate:
            return filteredDestinations.sorted { $0.plannedDate < $1.plannedDate }
        case .byName:
            return filteredDestinations.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        }
    }

    private var canReorder: Bool {
        sortMode == .manual && rowFilter == .all && searchQuery.isEmpty
    }

    private var wishlistTotal: Int { store.wishlistDestinations.count }
    private var wishlistVisited: Int { store.wishlistDestinations.filter(\.visited).count }
    private var wishlistPlanned: Int { max(0, wishlistTotal - wishlistVisited) }

    var body: some View {
        NavigationStack {
            ZStack {
                LayeredBackgroundView()
                Group {
                    if store.wishlistDestinations.isEmpty {
                        emptyState
                    } else if displayedDestinations.isEmpty {
                        filterEmptyState
                    } else {
                        listWithChrome
                    }
                }
            }
            .navigationTitle("Wishlist")
            .searchable(text: $searchText, prompt: "Search places, notes, country…")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if canReorder {
                        EditButton()
                            .foregroundStyle(Color.appPrimary)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 14) {
                        Menu {
                            Section("Sort") {
                                ForEach(WishlistSortMode.allCases, id: \.self) { mode in
                                    Button {
                                        HapticFeedback.lightTap()
                                        sortMode = mode
                                        if mode != .manual || rowFilter != .all || searchQuery.isEmpty == false {
                                            editMode = .inactive
                                        }
                                    } label: {
                                        Label(mode.title, systemImage: mode.icon)
                                    }
                                }
                            }
                        } label: {
                            Image(systemName: "arrow.up.arrow.down.circle.fill")
                                .font(.system(size: 22, weight: .semibold))
                                .foregroundStyle(Color.appPrimary)
                        }
                        .accessibilityLabel("Sort list")

                        Button {
                            HapticFeedback.lightTap()
                            viewModel.beginAdd()
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 22, weight: .semibold))
                                .foregroundStyle(Color.appPrimary)
                        }
                        .accessibilityLabel("Add Destination")
                    }
                }
            }
            .onChange(of: sortMode) { _ in
                if sortMode != .manual || rowFilter != .all || searchQuery.isEmpty == false {
                    editMode = .inactive
                }
            }
            .onChange(of: rowFilter) { _ in
                if sortMode != .manual || rowFilter != .all || searchQuery.isEmpty == false {
                    editMode = .inactive
                }
            }
            .onChange(of: searchText) { _ in
                if sortMode != .manual || rowFilter != .all || searchQuery.isEmpty == false {
                    editMode = .inactive
                }
            }
            .safeAreaInset(edge: .bottom) {
                addButtonInset
            }
            .sheet(isPresented: $viewModel.isPresentingEditor) {
                destinationEditorSheet
            }
            .overlay(alignment: .center) {
                SuccessCheckmarkBadge(isVisible: $showSuccessBadge)
                    .padding(.top, 120)
            }
        }
    }

    private var emptyState: some View {
        ScrollView {
            VStack(spacing: 18) {
                Image(systemName: "globe.europe.africa")
                    .font(.system(size: 72, weight: .regular))
                    .foregroundStyle(Color.appAccent)
                    .padding(.top, 40)
                Text("No Destinations Yet — Add Your Dream Places!")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(Color.appTextPrimary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                Text("Use the button below to capture places you want to visit, notes, and dates.")
                    .font(.subheadline)
                    .foregroundStyle(Color.appTextSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 32)
        }
    }

    private var listWithChrome: some View {
        List {
            Section {
                wishlistSummaryCard
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 4, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                filterChipsRow
                    .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 8, trailing: 0))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }

            Section {
                ForEach(displayedDestinations) { destination in
                    destinationRow(destination)
                }
                .onMove { indices, newOffset in
                    guard canReorder else { return }
                    HapticFeedback.lightTap()
                    store.moveWishlist(from: indices, to: newOffset)
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .animation(.spring(response: 0.45, dampingFraction: 0.78), value: displayedDestinations.map(\.id))
        .environment(\.editMode, canReorder ? $editMode : .constant(.inactive))
    }

    private var filterChipsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(WishlistRowFilter.allCases, id: \.self) { filter in
                    let selected = rowFilter == filter
                    Button {
                        HapticFeedback.lightTap()
                        rowFilter = filter
                        if sortMode != .manual || filter != .all || searchQuery.isEmpty == false {
                            editMode = .inactive
                        }
                    } label: {
                        Text(filter.title)
                            .font(.subheadline.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .foregroundStyle(selected ? Color.appBackground : Color.appTextPrimary)
                            .background(
                                Capsule()
                                    .fill(selected ? AppVisualChrome.primaryButtonFill : AppVisualChrome.listRowFill(intensity: 0.82))
                            )
                            .overlay(
                                Capsule()
                                    .stroke(Color.appAccent.opacity(selected ? 0 : 0.25), lineWidth: 1)
                            )
                    }
                    .buttonStyle(ScaleTapButtonStyle())
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
        }
    }

    private var wishlistSummaryCard: some View {
        HStack(spacing: 0) {
            summaryMetric(value: wishlistTotal, label: "Places", icon: "globe.europe.africa.fill")
            summaryDivider
            summaryMetric(value: wishlistPlanned, label: "Planned", icon: "suitcase.fill")
            summaryDivider
            summaryMetric(value: wishlistVisited, label: "Visited", icon: "checkmark.seal.fill")
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 8)
        .appSoftElevatedCard(cornerRadius: 22)
    }

    private var summaryDivider: some View {
        Rectangle()
            .fill(Color.appAccent.opacity(0.22))
            .frame(width: 1, height: 36)
    }

    private func summaryMetric(value: Int, label: String, icon: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.appPrimary)
            Text("\(value)")
                .font(.title2.weight(.bold))
                .foregroundStyle(Color.appAccent)
            Text(label)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(Color.appTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func destinationRow(_ destination: WishlistDestination) -> some View {
        let pulse = accentPulseId == destination.id
        NavigationLink {
            WishlistDetailView(destinationId: destination.id)
        } label: {
            WishlistRow(destination: destination, pulse: pulse)
        }
        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
        .listRowSeparator(.hidden)
        .listRowBackground(wishlistRowCardBackground(pulse: pulse))
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                HapticFeedback.mediumImpact()
                store.deleteWishlistDestination(id: destination.id)
            } label: {
                Label("Delete", systemImage: "trash")
            }
            Button {
                HapticFeedback.lightTap()
                store.setWishlistVisited(id: destination.id, visited: destination.visited == false)
                bannerController.enqueue(store.syncAchievements())
            } label: {
                Label(destination.visited ? "Mark Planned" : "Visited", systemImage: destination.visited ? "arrow.uturn.backward" : "checkmark.circle.fill")
            }
            .tint(Color.appPrimary)
        }
    }

    private func wishlistRowCardBackground(pulse: Bool) -> some View {
        let intensity: CGFloat = pulse ? 1 : 0.72
        return RoundedRectangle(cornerRadius: 22, style: .continuous)
            .fill(AppVisualChrome.listRowFill(intensity: intensity))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(AppVisualChrome.rimStroke.opacity(0.85), lineWidth: 1)
            )
            .animation(.spring(response: 0.38, dampingFraction: 0.75), value: pulse)
    }

    private var filterEmptyState: some View {
        ScrollView {
            VStack(spacing: 20) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 48, weight: .medium))
                    .foregroundStyle(Color.appAccent)
                    .padding(.top, 32)
                Text("No matches")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Color.appTextPrimary)
                Text("Try another filter, clear search, or add a destination that fits.")
                    .font(.subheadline)
                    .foregroundStyle(Color.appTextSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
                Button {
                    HapticFeedback.lightTap()
                    searchText = ""
                    rowFilter = .all
                    sortMode = .manual
                } label: {
                    Text("Reset filters")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.appBackground)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(AppVisualChrome.primaryButtonFill))
                }
                .buttonStyle(ScaleTapButtonStyle())
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var addButtonInset: some View {
        Button {
            HapticFeedback.lightTap()
            viewModel.beginAdd()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "plus.circle.fill")
                    .font(.title3.weight(.semibold))
                Text("Add Destination")
                    .font(.headline.weight(.semibold))
            }
            .foregroundStyle(Color.appBackground)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(AppVisualChrome.primaryButtonFill)
            )
            .compositingGroup()
            .shadow(
                color: AppVisualChrome.shadowGlowPrimary.color,
                radius: AppVisualChrome.shadowGlowPrimary.radius,
                y: AppVisualChrome.shadowGlowPrimary.y
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.appAccent.opacity(0.55), lineWidth: 1)
            )
        }
        .buttonStyle(ScaleTapButtonStyle())
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .appSoftElevatedCard(cornerRadius: 24)
        .padding(.horizontal, 8)
    }

    private var destinationEditorSheet: some View {
        NavigationStack {
            ZStack {
                LayeredBackgroundView()
                WishlistDestinationFormSections(viewModel: viewModel)
            }
            .navigationTitle(viewModel.editingDestination == nil ? "New Destination" : "Edit Destination")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        HapticFeedback.lightTap()
                        viewModel.isPresentingEditor = false
                    }
                    .foregroundStyle(Color.appTextSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveDestination()
                    }
                    .foregroundStyle(Color.appPrimary)
                }
            }
            .appThemedNavigationChrome()
        }
    }

    private func saveDestination() {
        guard viewModel.validate() else { return }
        let built = viewModel.buildDestination()
        if viewModel.editingDestination == nil {
            HapticFeedback.mediumImpact()
            SystemSounds.play(SystemSounds.wishlistAdded)
            store.addWishlistDestination(built)
            accentPulseId = built.id
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                accentPulseId = nil
            }
            withAnimation(.easeInOut(duration: 0.25)) {
                viewModel.listRefreshToken.toggle()
            }
        } else {
            SuccessFeedback.playStandardSuccess()
            store.updateWishlistDestination(built)
        }
        let unlocked = store.syncAchievements()
        bannerController.enqueue(unlocked)
        presentSuccessBadge()
        viewModel.isPresentingEditor = false
    }

    private func presentSuccessBadge() {
        withAnimation {
            showSuccessBadge = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation {
                showSuccessBadge = false
            }
        }
    }
}

// MARK: - Destination editor (scroll + cards)

private struct DestinationEditorSectionCard<Content: View>: View {
    let title: String
    let icon: String
    var subtitle: String?
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Color.appPrimary.opacity(0.22))
                        .frame(width: 44, height: 44)
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Color.appPrimary)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(Color.appTextPrimary)
                    if let subtitle {
                        Text(subtitle)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(Color.appTextSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 0)
            }
            content()
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .appElevatedCard(cornerRadius: 24, deepShadow: true)
    }
}

private struct WishlistDestinationFormSections: View {
    @ObservedObject var viewModel: WishlistViewModel

    private var flagDisplay: String {
        let t = viewModel.draftFlag.trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? "🏳️" : t
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                heroHeader

                DestinationEditorSectionCard(
                    title: "Details",
                    icon: "mappin.and.ellipse",
                    subtitle: "Name your spot and choose a flag for the list."
                ) {
                    VStack(alignment: .leading, spacing: 14) {
                        TextField("Place or city name", text: $viewModel.draftName)
                            .font(.body.weight(.medium))
                            .foregroundStyle(Color.appTextPrimary)
                            .shake(trigger: viewModel.shakeToken)
                            .editorFieldShell()
                        if let message = viewModel.validationMessage {
                            Text(message)
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(Color.red.opacity(0.9))
                        }
                        TextField("Flag emoji", text: $viewModel.draftFlag)
                            .font(.body.weight(.medium))
                            .foregroundStyle(Color.appTextPrimary)
                            .editorFieldShell()
                    }
                }

                DestinationEditorSectionCard(
                    title: "Location",
                    icon: "globe.europe.africa.fill",
                    subtitle: "Country and region help you stay organized."
                ) {
                    VStack(alignment: .leading, spacing: 14) {
                        TextField("Country", text: $viewModel.draftCountry)
                            .font(.body.weight(.medium))
                            .foregroundStyle(Color.appTextPrimary)
                            .textInputAutocapitalization(.words)
                            .editorFieldShell()
                        TextField("Region or area", text: $viewModel.draftRegion)
                            .font(.body.weight(.medium))
                            .foregroundStyle(Color.appTextPrimary)
                            .textInputAutocapitalization(.words)
                            .editorFieldShell()
                    }
                }

                DestinationEditorSectionCard(
                    title: "Dates",
                    icon: "calendar.circle.fill",
                    subtitle: "Plan when you want to be there."
                ) {
                    VStack(alignment: .leading, spacing: 14) {
                        DatePicker("Start date", selection: $viewModel.draftDate, displayedComponents: .date)
                            .font(.body.weight(.medium))
                            .foregroundStyle(Color.appTextPrimary)
                            .tint(Color.appPrimary)
                            .editorFieldShell()
                        Toggle(isOn: $viewModel.draftHasEndDate) {
                            Text("Add end date")
                                .font(.body.weight(.medium))
                                .foregroundStyle(Color.appTextPrimary)
                        }
                        .tint(Color.appPrimary)
                        .editorFieldShell()
                        if viewModel.draftHasEndDate {
                            DatePicker("End date", selection: $viewModel.draftEndDate, displayedComponents: .date)
                                .font(.body.weight(.medium))
                                .foregroundStyle(Color.appTextPrimary)
                                .tint(Color.appPrimary)
                                .transition(.opacity.combined(with: .move(edge: .top)))
                                .editorFieldShell()
                        }
                    }
                    .animation(.spring(response: 0.4, dampingFraction: 0.82), value: viewModel.draftHasEndDate)
                }

                DestinationEditorSectionCard(
                    title: "Plans",
                    icon: "sparkles",
                    subtitle: "Purpose, highlights, transport, and budget at a glance."
                ) {
                    VStack(alignment: .leading, spacing: 14) {
                        TextField("Trip purpose (e.g. leisure)", text: $viewModel.draftTripPurpose)
                            .font(.body.weight(.medium))
                            .foregroundStyle(Color.appTextPrimary)
                            .editorFieldShell()
                        TextField("Highlights & must-sees", text: $viewModel.draftHighlights, axis: .vertical)
                            .lineLimit(4)
                            .font(.body.weight(.medium))
                            .foregroundStyle(Color.appTextPrimary)
                            .editorFieldShell()
                        TextField("Transport (flight, train…)", text: $viewModel.draftTransportNote)
                            .font(.body.weight(.medium))
                            .foregroundStyle(Color.appTextPrimary)
                            .editorFieldShell()
                        TextField("Budget notes", text: $viewModel.draftBudgetSummary, axis: .vertical)
                            .lineLimit(3)
                            .font(.body.weight(.medium))
                            .foregroundStyle(Color.appTextPrimary)
                            .editorFieldShell()
                    }
                }

                DestinationEditorSectionCard(
                    title: "Notes",
                    icon: "note.text",
                    subtitle: "Anything else you do not want to forget."
                ) {
                    TextField("Free-form notes", text: $viewModel.draftNotes, axis: .vertical)
                        .lineLimit(5)
                        .font(.body.weight(.medium))
                        .foregroundStyle(Color.appTextPrimary)
                        .editorFieldShell()
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 36)
        }
    }

    private var heroHeader: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.appPrimary.opacity(0.15))
                    .frame(width: 120, height: 120)
                Circle()
                    .stroke(Color.appAccent.opacity(0.35), lineWidth: 2)
                    .frame(width: 96, height: 96)
                Text(flagDisplay)
                    .font(.system(size: 56))
                    .shadow(color: Color.black.opacity(0.2), radius: 8, y: 4)
            }
            Text("Shape your next stop")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.appTextSecondary)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
    }
}

private struct WishlistRow: View {
    @EnvironmentObject private var store: TravelDataStore
    @EnvironmentObject private var bannerController: AchievementBannerController
    let destination: WishlistDestination
    var pulse: Bool

    private var notesPreview: String {
        let n = destination.notes.trimmingCharacters(in: .whitespacesAndNewlines)
        if n.isEmpty { return "No notes yet" }
        return n
    }

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            ZStack {
                Circle()
                    .fill(AppVisualChrome.panelFillLifted)
                    .frame(width: 56, height: 56)
                Text(destination.countryFlag)
                    .font(.system(size: 30))
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(destination.name)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(Color.appTextPrimary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)
                    if destination.visited {
                        Text("Visited")
                            .font(.caption2.weight(.heavy))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .foregroundStyle(Color.appBackground)
                            .background(Capsule().fill(AppVisualChrome.primaryButtonFill))
                    }
                }

                if destination.locationSubtitle.isEmpty == false {
                    HStack(spacing: 6) {
                        Image(systemName: "location.fill")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(Color.appAccent)
                        Text(destination.locationSubtitle)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(Color.appTextSecondary)
                            .lineLimit(1)
                    }
                }

                HStack(spacing: 6) {
                    Image(systemName: "calendar")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color.appAccent)
                    Text(destination.dateSummary)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.appAccent)
                }

                if destination.tripPurpose.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
                    Text(destination.tripPurpose)
                        .font(.caption)
                        .foregroundStyle(Color.appTextSecondary)
                        .lineLimit(1)
                }

                Text(notesPreview)
                    .font(.subheadline)
                    .foregroundStyle(Color.appTextSecondary)
                    .lineLimit(2)
            }

            Spacer(minLength: 4)

            Toggle("Visited", isOn: Binding(
                get: { destination.visited },
                set: { newValue in
                    HapticFeedback.lightTap()
                    store.setWishlistVisited(id: destination.id, visited: newValue)
                    bannerController.enqueue(store.syncAchievements())
                }
            ))
            .labelsHidden()
            .tint(Color.appPrimary)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 4)
        .overlay(alignment: .leading) {
            if pulse {
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(Color.appAccent)
                    .frame(width: 4)
                    .padding(.vertical, 10)
            }
        }
        .animation(.spring(response: 0.38, dampingFraction: 0.72), value: pulse)
    }
}

private struct WishlistDetailView: View {
    @EnvironmentObject private var store: TravelDataStore
    @EnvironmentObject private var bannerController: AchievementBannerController
    let destinationId: UUID
    @State private var visitedLocal: Bool = false
    @StateObject private var viewModel = WishlistViewModel()

    var destination: WishlistDestination? {
        store.wishlistDestinations.first { $0.id == destinationId }
    }

    var body: some View {
        Group {
            if let destination {
                detail(for: destination)
            } else {
                Text("This destination is no longer available.")
                    .foregroundStyle(Color.appTextSecondary)
                    .padding()
            }
        }
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            syncVisited()
        }
        .onChange(of: store.wishlistDestinations) { _ in
            syncVisited()
        }
    }

    private func syncVisited() {
        if let destination {
            visitedLocal = destination.visited
        }
    }

    @ViewBuilder
    private func detail(for destination: WishlistDestination) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .center, spacing: 16) {
                    Text(destination.countryFlag)
                        .font(.system(size: 56))
                    VStack(alignment: .leading, spacing: 6) {
                        Text(destination.name)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(Color.appTextPrimary)
                        let loc = destination.locationSubtitle
                        if loc.isEmpty == false {
                            Text(loc)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(Color.appTextSecondary)
                        }
                        Text(destination.dateSummary)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.appAccent)
                    }
                    Spacer(minLength: 0)
                }
                Toggle(isOn: Binding(
                    get: { visitedLocal },
                    set: { newValue in
                        HapticFeedback.lightTap()
                        visitedLocal = newValue
                        store.setWishlistVisited(id: destination.id, visited: newValue)
                        let unlocked = store.syncAchievements()
                        bannerController.enqueue(unlocked)
                    }
                )) {
                    Text("Visited")
                        .foregroundStyle(Color.appTextPrimary)
                }
                .tint(Color.appPrimary)

                detailSection(title: "Trip purpose", body: destination.tripPurpose, placeholder: "Not set")
                detailSection(title: "Highlights", body: destination.highlights, placeholder: "No priorities listed.")
                detailSection(title: "Transport", body: destination.transportNote, placeholder: "No transport notes.")
                detailSection(title: "Budget", body: destination.budgetSummary, placeholder: "No budget notes.")

                VStack(alignment: .leading, spacing: 8) {
                    Text("Notes")
                        .font(.headline)
                        .foregroundStyle(Color.appTextPrimary)
                    Text(destination.notes.isEmpty ? "No notes added." : destination.notes)
                        .font(.body)
                        .foregroundStyle(Color.appTextSecondary)
                }

                Button {
                    HapticFeedback.lightTap()
                    viewModel.beginEdit(destination)
                } label: {
                    Text("Edit Details")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.appBackground)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(AppVisualChrome.primaryButtonFill))
                        .compositingGroup()
                        .shadow(color: AppVisualChrome.shadowGlowPrimary.color, radius: 10, y: 4)
                }
                .buttonStyle(ScaleTapButtonStyle())
                .padding(.top, 8)
            }
            .padding(20)
        }
        .background(LayeredBackgroundView())
        .sheet(isPresented: $viewModel.isPresentingEditor) {
            destinationEditorSheet(for: destination)
        }
    }

    private func destinationEditorSheet(for destination: WishlistDestination) -> some View {
        NavigationStack {
            ZStack {
                LayeredBackgroundView()
                WishlistDestinationFormSections(viewModel: viewModel)
            }
            .navigationTitle("Edit Destination")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        HapticFeedback.lightTap()
                        viewModel.isPresentingEditor = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveEdits()
                    }
                    .foregroundStyle(Color.appPrimary)
                }
            }
            .appThemedNavigationChrome()
        }
    }

    @ViewBuilder
    private func detailSection(title: String, body text: String, placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundStyle(Color.appTextPrimary)
            Text(text.isEmpty ? placeholder : text)
                .font(.body)
                .foregroundStyle(Color.appTextSecondary)
        }
    }

    private func saveEdits() {
        guard viewModel.validate() else { return }
        var updated = viewModel.buildDestination()
        updated.visited = visitedLocal
        SuccessFeedback.playStandardSuccess()
        store.updateWishlistDestination(updated)
        let unlocked = store.syncAchievements()
        bannerController.enqueue(unlocked)
        viewModel.isPresentingEditor = false
    }
}
