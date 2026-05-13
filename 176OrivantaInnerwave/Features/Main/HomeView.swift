//
//  HomeView.swift
//  176OrivantaInnerwave
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: TravelDataStore
    @Binding var selectedTab: MainTab

    private let widgetColumns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5 ..< 12: return "Good morning"
        case 12 ..< 17: return "Good afternoon"
        case 17 ..< 22: return "Good evening"
        default: return "Good night"
        }
    }

    private var spotlightDestination: WishlistDestination? {
        let upcoming = store.wishlistDestinations.filter { !$0.visited }
        if let soon = upcoming.min(by: { $0.plannedDate < $1.plannedDate }) { return soon }
        return store.wishlistDestinations.first
    }

    private var selectedTripName: String {
        guard let id = store.selectedTripId,
              let trip = store.trips.first(where: { $0.id == id }) else { return "My Trip" }
        return trip.name
    }

    private var packingCounts: (packed: Int, total: Int) {
        let items = store.currentTripItems
        let packed = items.filter(\.isPacked).count
        return (packed, items.count)
    }

    private var achievementsUnlocked: Int {
        AchievementDefinition.allCases.filter {
            $0.isUnlocked(
                destinationsAdded: store.destinationsAdded,
                checklistsCompleted: store.checklistsCompleted,
                phrasesViewed: store.phrasesViewed,
                conversionsRun: store.conversionsRun,
                tripsCompleted: store.tripsCompleted
            )
        }.count
    }

    private var achievementsTotal: Int { AchievementDefinition.allCases.count }

    private var progressRingRatio: CGFloat {
        guard achievementsTotal > 0 else { return 0 }
        return CGFloat(achievementsUnlocked) / CGFloat(achievementsTotal)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LayeredBackgroundView()
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        heroBanner
                        photoMosaicRow
                        quickStatsRow
                        Text("Your widgets")
                            .font(.title3.weight(.bold))
                            .foregroundStyle(Color.appTextPrimary)
                        LazyVGrid(columns: widgetColumns, spacing: 12) {
                            wishlistWidget
                            packingWidget
                            toolsWidget
                            progressWidget
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 100)
                }
                .scrollIndicators(.hidden)
            }
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                _ = store.syncAchievements()
            }
        }
    }

    // MARK: - Hero

    private var heroBanner: some View {
        ZStack(alignment: .bottomLeading) {
            Image("HomeHeroDecor")
                .resizable()
                .scaledToFill()
                .frame(height: 200)
                .clipped()
                .overlay(
                    LinearGradient(
                        colors: [
                            Color.appBackground.opacity(0.05),
                            Color.appBackground.opacity(0.55),
                            Color.appBackground.opacity(0.92)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))

            VStack(alignment: .leading, spacing: 10) {
                Text(greeting)
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(Color.appTextPrimary)
                Text("Plan trips, pack with confidence, and keep references within reach.")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color.appTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(20)
        }
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(AppVisualChrome.rimStroke, lineWidth: 1)
        )
        .compositingGroup()
        .shadow(color: AppVisualChrome.shadowDeep.color, radius: AppVisualChrome.shadowDeep.radius, y: AppVisualChrome.shadowDeep.y)
    }

    // MARK: - Decorative “photos” row (SF Symbols)

    private var photoMosaicRow: some View {
        HStack(spacing: 10) {
            mosaicGlyph("photo.on.rectangle.angled", caption: "Moments")
            mosaicGlyph("camera.aperture", caption: "Capture")
            mosaicGlyph("airplane", caption: "Fly")
            mosaicGlyph("map.fill", caption: "Explore")
        }
    }

    private func mosaicGlyph(_ systemName: String, caption: String) -> some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(AppVisualChrome.listRowFill(intensity: 1))
                Image(systemName: systemName)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(Color.appPrimary)
                    .symbolRenderingMode(.hierarchical)
            }
            .frame(height: 64)
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(AppVisualChrome.rimStroke.opacity(0.55), lineWidth: 1)
            )
            Text(caption)
                .font(.caption2.weight(.bold))
                .foregroundStyle(Color.appTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Quick stats

    private var quickStatsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                statChip(icon: "flame.fill", title: "Streak", value: "\(store.streakDays)d")
                statChip(icon: "globe.europe.africa.fill", title: "Places", value: "\(store.wishlistDestinations.count)")
                statChip(icon: "airplane", title: "Trips", value: "\(store.tripsCompleted)")
                statChip(icon: "clock.fill", title: "Minutes", value: "\(store.totalMinutesUsed)")
            }
        }
    }

    private func statChip(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption.weight(.bold))
                .foregroundStyle(Color.appPrimary)
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color.appAccent)
                Text(title)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color.appTextSecondary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            Capsule()
                .fill(AppVisualChrome.listRowFill(intensity: 0.92))
        )
        .overlay(
            Capsule()
                .stroke(AppVisualChrome.rimStroke.opacity(0.45), lineWidth: 1)
        )
    }

    // MARK: - Widgets

    private var wishlistWidget: some View {
        Button {
            HapticFeedback.lightTap()
            selectedTab = .wishlist
        } label: {
            widgetTile(
                title: "Wishlist",
                subtitle: wishlistSubtitle,
                artName: "HomeWidgetWishlistArt",
                fallbackIcon: "globe.europe.africa.fill",
                tint: Color.appPrimary
            )
        }
        .buttonStyle(ScaleTapButtonStyle())
    }

    private var wishlistSubtitle: String {
        if let d = spotlightDestination {
            return "\(d.countryFlag) \(d.name)"
        }
        if store.wishlistDestinations.isEmpty {
            return "Add your first dream place"
        }
        return "\(store.wishlistDestinations.count) saved"
    }

    private var packingWidget: some View {
        Button {
            HapticFeedback.lightTap()
            selectedTab = .tools
        } label: {
            packingWidgetLabel
        }
        .buttonStyle(ScaleTapButtonStyle())
    }

    private var packingWidgetLabel: some View {
        let counts = packingCounts
        return VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .topTrailing) {
                Image("HomeWidgetToolsArt")
                    .resizable()
                    .scaledToFill()
                    .frame(height: 72)
                    .clipped()
                    .overlay(Color.appBackground.opacity(0.35))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                Image(systemName: "suitcase.fill")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Color.appAccent)
                    .padding(10)
            }
            Text("Packing")
                .font(.headline.weight(.bold))
                .foregroundStyle(Color.appTextPrimary)
            Text(selectedTripName)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.appTextSecondary)
                .lineLimit(1)
            if counts.total > 0 {
                ProgressView(value: Double(counts.packed), total: Double(counts.total))
                    .tint(Color.appPrimary)
                Text("\(counts.packed) of \(counts.total) packed")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Color.appTextSecondary)
            } else {
                Text("Open Tools → Packing to add items")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color.appTextSecondary)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .appSoftElevatedCard(cornerRadius: 20)
    }

    private var toolsWidget: some View {
        Button {
            HapticFeedback.lightTap()
            selectedTab = .tools
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    widgetIconCluster
                    Spacer(minLength: 0)
                }
                Text("Travel tools")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(Color.appTextPrimary)
                Text("Packing lists, currency, phrases, world clocks")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.appTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 140, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.appSurface.opacity(0.95), Color.appPrimary.opacity(0.22)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(AppVisualChrome.rimStroke.opacity(0.75), lineWidth: 1)
            )
            .compositingGroup()
            .shadow(color: AppVisualChrome.shadowAmbient.color, radius: AppVisualChrome.shadowAmbient.radius, y: AppVisualChrome.shadowAmbient.y)
        }
        .buttonStyle(ScaleTapButtonStyle())
    }

    private var widgetIconCluster: some View {
        HStack(spacing: -6) {
            clusterSymbol(systemName: "dollarsign.circle.fill", offset: 0)
            clusterSymbol(systemName: "text.bubble.fill", offset: 8)
            clusterSymbol(moji: "🕐", offset: 16)
        }
    }

    private func clusterSymbol(systemName: String? = nil, moji: String? = nil, offset: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(Color.appBackground.opacity(0.92))
                .frame(width: 40, height: 40)
                .overlay(Circle().stroke(Color.appAccent.opacity(0.3), lineWidth: 1))
            if let systemName {
                Image(systemName: systemName)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color.appPrimary)
            } else if let moji, moji.isEmpty == false {
                Text(moji)
                    .font(.title3)
            }
        }
        .offset(x: offset)
    }

    private var progressWidget: some View {
        Button {
            HapticFeedback.lightTap()
            selectedTab = .achievements
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .stroke(Color.appBackground.opacity(0.45), lineWidth: 7)
                        Circle()
                            .trim(from: 0, to: progressRingRatio)
                            .stroke(
                                AngularGradient(
                                    colors: [Color.appAccent, Color.appPrimary, Color.appAccent],
                                    center: .center
                                ),
                                style: StrokeStyle(lineWidth: 7, lineCap: .round)
                            )
                            .rotationEffect(.degrees(-90))
                        Text("\(achievementsUnlocked)")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(Color.appTextPrimary)
                    }
                    .frame(width: 72, height: 72)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Progress")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(Color.appTextPrimary)
                        Text("\(achievementsUnlocked) of \(achievementsTotal) achievements")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.appTextSecondary)
                        if let next = nextClosestAchievement {
                            Text("Next: \(next.title)")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(Color.appPrimary)
                                .lineLimit(2)
                        }
                    }
                    Spacer(minLength: 0)
                }
                Image(systemName: "trophy.fill")
                    .font(.title.weight(.semibold))
                    .foregroundStyle(Color.appAccent.opacity(0.9))
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 140, alignment: .leading)
            .appSoftElevatedCard(cornerRadius: 20)
        }
        .buttonStyle(ScaleTapButtonStyle())
    }

    private var nextClosestAchievement: AchievementDefinition? {
        let locked = AchievementDefinition.allCases.filter {
            !$0.isUnlocked(
                destinationsAdded: store.destinationsAdded,
                checklistsCompleted: store.checklistsCompleted,
                phrasesViewed: store.phrasesViewed,
                conversionsRun: store.conversionsRun,
                tripsCompleted: store.tripsCompleted
            )
        }
        return locked.max(by: {
            $0.progressFraction(
                destinationsAdded: store.destinationsAdded,
                checklistsCompleted: store.checklistsCompleted,
                phrasesViewed: store.phrasesViewed,
                conversionsRun: store.conversionsRun,
                tripsCompleted: store.tripsCompleted
            )
            <
                $1.progressFraction(
                    destinationsAdded: store.destinationsAdded,
                    checklistsCompleted: store.checklistsCompleted,
                    phrasesViewed: store.phrasesViewed,
                    conversionsRun: store.conversionsRun,
                    tripsCompleted: store.tripsCompleted
                )
        })
    }

    // MARK: - Shared widget tile with art

    private func widgetTile(
        title: String,
        subtitle: String,
        artName: String,
        fallbackIcon: String,
        tint: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .bottomLeading) {
                Image(artName)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 88)
                    .clipped()
                    .overlay(
                        LinearGradient(
                            colors: [Color.clear, Color.appBackground.opacity(0.65)],
                            startPoint: .center,
                            endPoint: .bottom
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                Image(systemName: fallbackIcon)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(tint)
                    .padding(10)
            }
            Text(title)
                .font(.headline.weight(.bold))
                .foregroundStyle(Color.appTextPrimary)
            Text(subtitle)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.appTextSecondary)
                .lineLimit(2)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 160, alignment: .leading)
        .appSoftElevatedCard(cornerRadius: 20)
    }
}
