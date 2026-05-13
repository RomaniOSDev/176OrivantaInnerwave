//
//  PackingView.swift
//  176OrivantaInnerwave
//

import SwiftUI

struct PackingView: View {
    @EnvironmentObject private var store: TravelDataStore
    @EnvironmentObject private var bannerController: AchievementBannerController
    @StateObject private var viewModel = PackingViewModel()
    @State private var accentPulseId: UUID?
    @State private var editMode: EditMode = .inactive

    var body: some View {
        NavigationStack {
            ZStack {
                LayeredBackgroundView()
                Group {
                    if store.currentTripItems.isEmpty {
                        emptyState
                    } else {
                        checklistList
                    }
                }
            }
            .navigationTitle("Packing")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        HapticFeedback.lightTap()
                        viewModel.beginAddItem()
                    } label: {
                        Text("Add")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(Color.appPrimary)
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    EditButton()
                        .foregroundStyle(Color.appPrimary)
                }
            }
            .safeAreaInset(edge: .bottom) {
                tripSwitcher
            }
            .sheet(isPresented: $viewModel.isPresentingItemEditor) {
                itemEditorSheet
            }
            .sheet(isPresented: $viewModel.isPresentingTripSheet) {
                newTripSheet
            }
        }
    }

    private var emptyState: some View {
        ScrollView {
            VStack(spacing: 18) {
                Image(systemName: "suitcase.fill")
                    .font(.system(size: 72, weight: .regular))
                    .foregroundStyle(Color.appAccent)
                    .padding(.top, 32)
                Text("No items yet! Start by adding what you'll need.")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(Color.appTextPrimary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                Text("Use Add to create categories like Clothing or Toiletries, then check items off as you pack.")
                    .font(.subheadline)
                    .foregroundStyle(Color.appTextSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                Button {
                    HapticFeedback.lightTap()
                    viewModel.beginAddItem()
                } label: {
                    Text("Add First Item")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.appBackground)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(AppVisualChrome.primaryButtonFill)
                        )
                        .compositingGroup()
                        .shadow(
                            color: AppVisualChrome.shadowGlowPrimary.color,
                            radius: AppVisualChrome.shadowGlowPrimary.radius,
                            y: AppVisualChrome.shadowGlowPrimary.y
                        )
                }
                .buttonStyle(ScaleTapButtonStyle())
                .padding(.horizontal, 24)
                .padding(.top, 8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
        }
    }

    private var checklistList: some View {
        List {
            if let tripId = store.selectedTripId {
                Section(header: Text("Items").foregroundStyle(Color.appTextSecondary)) {
                    ForEach(store.currentTripItems) { item in
                        PackingRow(
                            item: item,
                            pulse: accentPulseId == item.id,
                            onToggle: { packed in
                                togglePacked(item: item, packed: packed)
                            }
                        )
                        .listRowBackground(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(AppVisualChrome.listRowFill(intensity: 0.8))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(AppVisualChrome.rimStroke.opacity(0.42), lineWidth: 1)
                                )
                        )
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                HapticFeedback.mediumImpact()
                                store.deleteChecklistItem(id: item.id)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                            Button {
                                HapticFeedback.lightTap()
                                viewModel.beginEditItem(item)
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            .tint(Color.appPrimary)
                        }
                    }
                    .onMove { indices, newOffset in
                        HapticFeedback.lightTap()
                        store.reorderChecklistItems(
                            for: tripId,
                            currentOrder: store.currentTripItems,
                            from: indices,
                            to: newOffset
                        )
                    }
                }
            }
            if allItemsPacked {
                Section {
                    Button {
                        completeChecklist()
                    } label: {
                        Text("Complete Checklist")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(Color.appBackground)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(AppVisualChrome.primaryButtonFill)
                            )
                            .compositingGroup()
                            .shadow(
                                color: AppVisualChrome.shadowGlowPrimary.color,
                                radius: AppVisualChrome.shadowGlowPrimary.radius,
                                y: AppVisualChrome.shadowGlowPrimary.y
                            )
                    }
                    .buttonStyle(ScaleTapButtonStyle())
                    .listRowBackground(Color.clear)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .environment(\.editMode, $editMode)
    }

    private var allItemsPacked: Bool {
        let items = store.currentTripItems
        return items.isEmpty == false && items.allSatisfy(\.isPacked)
    }

    private var tripSwitcher: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Active Trip")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.appTextSecondary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(store.trips) { trip in
                        let selected = store.selectedTripId == trip.id
                        Button {
                            HapticFeedback.lightTap()
                            store.selectTrip(id: trip.id)
                        } label: {
                            Text(trip.name)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(selected ? Color.appBackground : Color.appTextPrimary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background {
                                    if selected {
                                        Capsule()
                                            .fill(AppVisualChrome.primaryButtonFill)
                                    } else {
                                        Capsule()
                                            .fill(AppVisualChrome.listRowFill(intensity: 0.88))
                                    }
                                }
                        }
                        .buttonStyle(ScaleTapButtonStyle())
                    }
                    Button {
                        HapticFeedback.lightTap()
                        viewModel.newTripName = ""
                        viewModel.validationMessage = nil
                        viewModel.isPresentingTripSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundStyle(Color.appAccent)
                    }
                    .frame(width: 44, height: 44)
                }
                .padding(.horizontal, 4)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .appSoftElevatedCard(cornerRadius: 18)
        .padding(.horizontal, 12)
        .padding(.bottom, 6)
    }

    private var itemEditorSheet: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                Form {
                    Section(header: Text("Item").foregroundStyle(Color.appTextSecondary)) {
                        TextField("Item name", text: $viewModel.draftName)
                            .foregroundStyle(Color.appTextPrimary)
                            .shake(trigger: viewModel.shakeToken)
                            .appFormRowSurface()
                        if let message = viewModel.validationMessage {
                            Text(message)
                                .font(.footnote)
                                .foregroundStyle(Color.red.opacity(0.85))
                                .appFormRowSurface()
                        }
                        TextField("Category (e.g. Clothing)", text: $viewModel.draftCategory)
                            .foregroundStyle(Color.appTextPrimary)
                            .appFormRowSurface()
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color.appBackground)
            }
            .navigationTitle(viewModel.editingItem == nil ? "New Item" : "Edit Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        HapticFeedback.lightTap()
                        viewModel.isPresentingItemEditor = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveItem()
                    }
                    .foregroundStyle(Color.appPrimary)
                }
            }
            .appThemedNavigationChrome()
        }
    }

    private var newTripSheet: some View {
        NavigationStack {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                Form {
                    Section(header: Text("Trip").foregroundStyle(Color.appTextSecondary)) {
                        TextField("Trip name", text: $viewModel.newTripName)
                            .foregroundStyle(Color.appTextPrimary)
                            .shake(trigger: viewModel.shakeToken)
                            .appFormRowSurface()
                        if let message = viewModel.validationMessage {
                            Text(message)
                                .font(.footnote)
                                .foregroundStyle(Color.red.opacity(0.85))
                                .appFormRowSurface()
                        }
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color.appBackground)
            }
            .navigationTitle("New Trip")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        HapticFeedback.lightTap()
                        viewModel.isPresentingTripSheet = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        createTrip()
                    }
                    .foregroundStyle(Color.appPrimary)
                }
            }
            .appThemedNavigationChrome()
        }
    }

    private func saveItem() {
        guard let tripId = store.selectedTripId else { return }
        guard viewModel.validateItem() else { return }
        let item = viewModel.buildItem(tripId: tripId)
        if viewModel.editingItem == nil {
            SuccessFeedback.playStandardSuccess()
            store.addChecklistItem(name: item.name, category: item.category)
        } else {
            SuccessFeedback.playStandardSuccess()
            store.updateChecklistItem(item)
        }
        bannerController.enqueue(store.syncAchievements())
        viewModel.isPresentingItemEditor = false
    }

    private func createTrip() {
        guard viewModel.validateTripName() else { return }
        let name = viewModel.newTripName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trip = store.addTrip(name: name)
        store.selectTrip(id: trip.id)
        SuccessFeedback.playStandardSuccess()
        viewModel.isPresentingTripSheet = false
    }

    private func togglePacked(item: ChecklistItem, packed: Bool) {
        var updated = item
        updated.isPacked = packed
        store.updateChecklistItem(updated)
        if packed {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            SystemSounds.play(SystemSounds.vibrate)
            accentPulseId = item.id
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                accentPulseId = nil
            }
        } else {
            HapticFeedback.lightTap()
        }
    }

    private func completeChecklist() {
        SuccessFeedback.playStandardSuccess()
        store.completeChecklistForCurrentTrip()
        bannerController.enqueue(store.syncAchievements())
    }
}

private struct PackingRow: View {
    let item: ChecklistItem
    var pulse: Bool
    var onToggle: (Bool) -> Void

    var body: some View {
        HStack(spacing: 12) {
            Toggle(isOn: Binding(
                get: { item.isPacked },
                set: { onToggle($0) }
            )) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.name)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Color.appTextPrimary)
                    Text(item.category)
                        .font(.caption)
                        .foregroundStyle(Color.appTextSecondary)
                }
            }
            .tint(Color.appPrimary)
        }
        .padding(.vertical, 4)
        .background(
            Group {
                if pulse {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(AppVisualChrome.listRowFill(intensity: 0.95))
                } else {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.clear)
                }
            }
            .animation(.easeInOut(duration: 0.35), value: pulse)
        )
    }
}
