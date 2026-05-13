//
//  MainTabView.swift
//  176OrivantaInnerwave
//

import SwiftUI

enum MainTab: Int, CaseIterable, Identifiable {
    case home
    case wishlist
    case tools
    case achievements
    case settings

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .home: return "Home"
        case .wishlist: return "Wishlist"
        case .tools: return "Tools"
        case .achievements: return "Progress"
        case .settings: return "Settings"
        }
    }

    var systemImage: String {
        switch self {
        case .home: return "house.fill"
        case .wishlist: return "globe.europe.africa.fill"
        case .tools: return "shippingbox.fill"
        case .achievements: return "trophy.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

struct MainTabView: View {
    @Binding var selected: MainTab

    var body: some View {
        ZStack {
            Group {
                switch selected {
                case .home:
                    HomeView(selectedTab: $selected)
                case .wishlist:
                    WishlistView()
                case .tools:
                    TravelToolsView()
                case .achievements:
                    AchievementsView()
                case .settings:
                    SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.bottom, 96)

            VStack {
                Spacer()
                CustomTabBar(selected: $selected)
            }
        }
    }
}

struct CustomTabBar: View {
    @Binding var selected: MainTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(MainTab.allCases) { tab in
                let isSelected = tab == selected
                Button {
                    HapticFeedback.lightTap()
                    SystemSounds.play(SystemSounds.tick)
                    withAnimation(.easeInOut(duration: 0.25)) {
                        selected = tab
                    }
                } label: {
                    VStack(spacing: 6) {
                        Image(systemName: tab.systemImage)
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(isSelected ? Color.appBackground : Color.appTextSecondary)
                        Text(tab.title)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(isSelected ? Color.appBackground : Color.appTextSecondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(isSelected ? Color.appPrimary : Color.clear)
                    )
                    .scaleEffect(isSelected ? 1 : 0.98)
                }
                .buttonStyle(ScaleTapButtonStyle())
                .frame(minHeight: 44)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(AppVisualChrome.panelFill)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(AppVisualChrome.rimStroke.opacity(0.65), lineWidth: 1)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(AppVisualChrome.topBevelStroke, lineWidth: 1)
                .blendMode(.screen)
        )
        .compositingGroup()
        .shadow(color: AppVisualChrome.shadowDeep.color, radius: AppVisualChrome.shadowDeep.radius, y: AppVisualChrome.shadowDeep.y)
        .padding(.horizontal, 16)
        .padding(.bottom, 10)
    }
}
