//
//  ContentView.swift
//  176OrivantaInnerwave
//
//  Created by Roman on 5/13/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var travelStore = TravelDataStore()
    @StateObject private var achievementBanners = AchievementBannerController()
    @Environment(\.scenePhase) private var scenePhase
    @State private var sessionAnchor: Date?
    @State private var selectedTab: MainTab = .home

    var body: some View {
        ZStack {
            LayeredBackgroundView()
            if travelStore.hasSeenOnboarding {
                MainTabView(selected: $selectedTab)
            } else {
                OnboardingView()
            }
            AchievementBannerOverlay(controller: achievementBanners)
        }
        .environmentObject(travelStore)
        .environmentObject(achievementBanners)
        .onReceive(NotificationCenter.default.publisher(for: .dataReset)) { _ in
            travelStore.handleDataResetNotification()
        }
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .active {
                sessionAnchor = Date()
            } else if newPhase == .background {
                if let anchor = sessionAnchor {
                    let minutes = max(0, Int(Date().timeIntervalSince(anchor) / 60))
                    travelStore.addForegroundMinutes(minutes)
                }
                sessionAnchor = nil
                travelStore.recordSessionCompleted()
            }
        }
    }
}

struct InnerwaveLoadingView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack {
                Image("AppIconImage")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                    .cornerRadius(20)
                
                ProgressView()
                    .progressViewStyle(.circular)
                    .tint(.white)
                    .scaleEffect(1.8)
                    .padding(.top, 30)
            }
        }
    }
}


#Preview {
    ContentView()
}
