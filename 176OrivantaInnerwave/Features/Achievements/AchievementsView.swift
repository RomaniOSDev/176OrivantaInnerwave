//
//  AchievementsView.swift
//  176OrivantaInnerwave
//

import SwiftUI

private enum AchievementRowFilter: String, CaseIterable {
    case all, unlocked, locked

    var title: String {
        switch self {
        case .all: return "All"
        case .unlocked: return "Unlocked"
        case .locked: return "Locked"
        }
    }
}

private enum AchievementSortMode: String, CaseIterable {
    case `default`, unlockedFirst, name, closest

    var title: String {
        switch self {
        case .default: return "Default order"
        case .unlockedFirst: return "Unlocked first"
        case .name: return "By name"
        case .closest: return "Closest to unlock"
        }
    }
}

struct AchievementsView: View {
    @EnvironmentObject private var store: TravelDataStore

    @State private var searchText = ""
    @State private var rowFilter: AchievementRowFilter = .all
    @State private var sortMode: AchievementSortMode = .default

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    private var searchQuery: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private var totalAchievements: Int { AchievementDefinition.allCases.count }

    private var unlockedCount: Int {
        AchievementDefinition.allCases.filter { isUnlocked($0) }.count
    }

    private var displayedAchievements: [AchievementDefinition] {
        var list = AchievementDefinition.allCases.filter { passesSearch($0) && passesFilter($0) }

        switch sortMode {
        case .default:
            list.sort { orderIndex($0) < orderIndex($1) }
        case .name:
            list.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        case .unlockedFirst:
            list.sort { a, b in
                let ua = isUnlocked(a), ub = isUnlocked(b)
                if ua != ub { return ua && !ub }
                if ua && ub {
                    return unlockedDateSort(a, b)
                }
                return orderIndex(a) < orderIndex(b)
            }
        case .closest:
            list.sort { a, b in
                let ua = isUnlocked(a), ub = isUnlocked(b)
                if ua != ub { return !ua && ub }
                if ua && ub { return unlockedDateSort(a, b) }
                return progressFraction(a) > progressFraction(b)
            }
        }
        return list
    }

    private var nextClosestLocked: (achievement: AchievementDefinition, current: Int, target: Int)? {
        let locked = AchievementDefinition.allCases.filter { !isUnlocked($0) }
        guard let best = locked.max(by: { progressFraction($0) < progressFraction($1) }) else { return nil }
        let (c, t) = progressPair(best)
        return (best, min(c, t), t)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LayeredBackgroundView()
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        heroSummaryCard

                        if displayedAchievements.isEmpty {
                            filterEmptyState
                        } else {
                            filterChipsRow
                            achievementsHeaderRow
                            LazyVGrid(columns: columns, spacing: 12) {
                                ForEach(displayedAchievements) { achievement in
                                    achievementCell(achievement)
                                }
                            }
                            .animation(.spring(response: 0.4, dampingFraction: 0.82), value: displayedAchievements.map(\.id))
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 16)
                    .padding(.bottom, 96)
                }
            }
            .navigationTitle("Progress")
            .searchable(text: $searchText, prompt: "Search achievements")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        ForEach(AchievementSortMode.allCases, id: \.rawValue) { mode in
                            Button {
                                HapticFeedback.lightTap()
                                sortMode = mode
                            } label: {
                                HStack {
                                    Text(mode.title)
                                    Spacer(minLength: 8)
                                    if sortMode == mode {
                                        Image(systemName: "checkmark")
                                            .font(.body.weight(.semibold))
                                            .foregroundStyle(Color.appPrimary)
                                    }
                                }
                            }
                        }
                    } label: {
                        Image(systemName: "arrow.up.arrow.down.circle.fill")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Color.appPrimary)
                    }
                    .accessibilityLabel("Sort achievements")
                }
            }
            .onAppear {
                _ = store.syncAchievements()
            }
        }
    }

    // MARK: - Empty state

    private var filterEmptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "sparkle.magnifyingglass")
                .font(.system(size: 48, weight: .regular))
                .foregroundStyle(Color.appAccent)
            Text("Nothing matches")
                .font(.headline.weight(.semibold))
                .foregroundStyle(Color.appTextPrimary)
            Text("Try another filter, clear the search, or reset to see all achievements.")
                .font(.subheadline)
                .foregroundStyle(Color.appTextSecondary)
                .multilineTextAlignment(.center)
            Button {
                HapticFeedback.lightTap()
                searchText = ""
                rowFilter = .all
                sortMode = .default
            } label: {
                Text("Reset filters")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.appBackground)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 11)
                    .background(Capsule().fill(AppVisualChrome.primaryButtonFill))
            }
            .buttonStyle(ScaleTapButtonStyle())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 36)
        .padding(.horizontal, 12)
    }

    // MARK: - Header row

    private var achievementsHeaderRow: some View {
        HStack {
            Text("Achievements")
                .font(.title3.weight(.bold))
                .foregroundStyle(Color.appTextPrimary)
            Spacer(minLength: 0)
            Text("\(displayedAchievements.count) shown")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.appTextSecondary)
        }
    }

    // MARK: - Filter chips

    private var filterChipsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(AchievementRowFilter.allCases, id: \.self) { filter in
                    let selected = rowFilter == filter
                    Button {
                        HapticFeedback.lightTap()
                        rowFilter = filter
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
            .padding(.vertical, 6)
        }
    }

    // MARK: - Hero summary

    private var heroSummaryCard: some View {
        let ratio = totalAchievements > 0 ? CGFloat(unlockedCount) / CGFloat(totalAchievements) : 0

        return VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 16) {
                ZStack {
                    Circle()
                        .stroke(Color.appBackground.opacity(0.42), lineWidth: 9)
                    Circle()
                        .trim(from: 0, to: ratio)
                        .stroke(
                            AngularGradient(
                                colors: [Color.appAccent, Color.appPrimary, Color.appAccent],
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 9, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: 2) {
                        Text("\(unlockedCount)")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(Color.appTextPrimary)
                        Text("of \(totalAchievements)")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(Color.appTextSecondary)
                    }
                }
                .frame(width: 88, height: 88)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Your milestones")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(Color.appTextPrimary)
                    Text("Track streaks, trips, and badges you have earned.")
                        .font(.caption)
                        .foregroundStyle(Color.appTextSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    if let next = nextClosestLocked {
                        HStack(spacing: 6) {
                            Image(systemName: "target")
                                .font(.caption.weight(.bold))
                            Text("Next: \(next.achievement.title) — \(next.current)/\(next.target)")
                                .font(.caption.weight(.semibold))
                        }
                        .foregroundStyle(Color.appPrimary)
                    } else if unlockedCount >= totalAchievements, totalAchievements > 0 {
                        HStack(spacing: 6) {
                            Image(systemName: "crown.fill")
                                .font(.caption.weight(.bold))
                            Text("All achievements unlocked!")
                                .font(.caption.weight(.semibold))
                        }
                        .foregroundStyle(Color.appAccent)
                    }
                }
                Spacer(minLength: 0)
            }

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                statPill(icon: "globe.europe.africa.fill", value: "\(store.destinationsAdded)", label: "Destinations")
                statPill(icon: "airplane", value: "\(store.tripsCompleted)", label: "Trips")
                statPill(icon: "checkmark.circle.fill", value: "\(store.checklistsCompleted)", label: "Packed")
                statPill(icon: "flame.fill", value: "\(store.streakDays)d", label: "Streak")
                statPill(icon: "clock.fill", value: "\(store.totalMinutesUsed)", label: "Minutes")
                statPill(icon: "text.bubble.fill", value: "\(store.phrasesViewed)", label: "Phrases")
                statPill(icon: "arrow.left.arrow.right", value: "\(store.conversionsRun)", label: "Converts")
                    .gridCellColumns(2)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .appElevatedCard(cornerRadius: 22)
    }

    private func statPill(icon: String, value: String, label: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.appPrimary)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color.appAccent)
                Text(label)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color.appTextSecondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .appListTileShell(cornerRadius: 14, intensity: 0.92)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Achievement cells

    private func achievementCell(_ achievement: AchievementDefinition) -> some View {
        let unlocked = isUnlocked(achievement)
        let (rawCurrent, target) = progressPair(achievement)
        let shownCurrent = min(rawCurrent, target)
        let fraction = target > 0 ? min(1, Double(shownCurrent) / Double(target)) : 0

        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                ZStack(alignment: .bottomTrailing) {
                    Image(systemName: achievement.systemImage)
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundStyle(unlocked ? Color.appPrimary : Color.appTextSecondary.opacity(0.5))
                        .frame(width: 36, height: 36)
                    if unlocked {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(Color.appAccent)
                            .offset(x: 6, y: 6)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(achievement.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.appTextPrimary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.75)
                    Text(achievement.detail)
                        .font(.caption)
                        .foregroundStyle(Color.appTextSecondary)
                        .lineLimit(3)
                        .minimumScaleFactor(0.8)
                }
                Spacer(minLength: 0)
            }

            if unlocked {
                if let date = store.achievementUnlockedDate(for: achievement) {
                    HStack(spacing: 6) {
                        Image(systemName: "calendar")
                            .font(.caption2.weight(.semibold))
                        Text(date, style: .date)
                            .font(.caption2.weight(.semibold))
                    }
                    .foregroundStyle(Color.appAccent)
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    ProgressView(value: fraction)
                        .tint(Color.appPrimary)
                    Text("\(shownCurrent) / \(target)")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(Color.appTextSecondary)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .appListTileShell(cornerRadius: 18, intensity: unlocked ? 1 : 0.78)
    }

    // MARK: - Helpers

    private func isUnlocked(_ achievement: AchievementDefinition) -> Bool {
        achievement.isUnlocked(
            destinationsAdded: store.destinationsAdded,
            checklistsCompleted: store.checklistsCompleted,
            phrasesViewed: store.phrasesViewed,
            conversionsRun: store.conversionsRun,
            tripsCompleted: store.tripsCompleted
        )
    }

    private func progressPair(_ achievement: AchievementDefinition) -> (Int, Int) {
        achievement.progressCounts(
            destinationsAdded: store.destinationsAdded,
            checklistsCompleted: store.checklistsCompleted,
            phrasesViewed: store.phrasesViewed,
            conversionsRun: store.conversionsRun,
            tripsCompleted: store.tripsCompleted
        )
    }

    private func progressFraction(_ achievement: AchievementDefinition) -> Double {
        achievement.progressFraction(
            destinationsAdded: store.destinationsAdded,
            checklistsCompleted: store.checklistsCompleted,
            phrasesViewed: store.phrasesViewed,
            conversionsRun: store.conversionsRun,
            tripsCompleted: store.tripsCompleted
        )
    }

    private func orderIndex(_ achievement: AchievementDefinition) -> Int {
        AchievementDefinition.allCases.firstIndex(of: achievement) ?? 0
    }

    private func unlockedDateSort(_ a: AchievementDefinition, _ b: AchievementDefinition) -> Bool {
        let da = store.achievementUnlockedDate(for: a) ?? .distantPast
        let db = store.achievementUnlockedDate(for: b) ?? .distantPast
        return da > db
    }

    private func passesSearch(_ achievement: AchievementDefinition) -> Bool {
        guard searchQuery.isEmpty == false else { return true }
        let blob = "\(achievement.title) \(achievement.detail)".lowercased()
        return blob.contains(searchQuery)
    }

    private func passesFilter(_ achievement: AchievementDefinition) -> Bool {
        let u = isUnlocked(achievement)
        switch rowFilter {
        case .all: return true
        case .unlocked: return u
        case .locked: return !u
        }
    }
}
