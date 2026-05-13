//
//  SettingsView.swift
//  176OrivantaInnerwave
//

import StoreKit
import SwiftUI
import UIKit

struct SettingsView: View {
    @EnvironmentObject private var store: TravelDataStore
    @Environment(\.openURL) private var openURL
    @State private var showResetAlert = false

    private var versionString: String {
        let value = Bundle.main.infoDictionary?["CFBundleShortVersionString"]
        if let string = value as? String {
            return string
        }
        return "1.0"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LayeredBackgroundView()
                ScrollView {
                    VStack(spacing: 16) {
                        statsCard
                        settingsRows
                        Text("Version \(versionString)")
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(Color.appTextSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 8)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 18)
                    .padding(.bottom, 96)
                }
            }
            .navigationTitle("Settings")
            .alert("Reset All Data?", isPresented: $showResetAlert) {
                Button("Cancel", role: .cancel) {
                    HapticFeedback.lightTap()
                }
                Button("Reset", role: .destructive) {
                    HapticFeedback.mediumImpact()
                    store.resetAllData()
                }
            } message: {
                Text("This removes saved trips, lists, preferences, and progress counters from this device.")
            }
        }
    }

    private var statsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Activity")
                .font(.headline.weight(.semibold))
                .foregroundStyle(Color.appTextPrimary)
            HStack {
                statBlock(title: "Entries", value: "\(totalEntries)")
                statBlock(title: "Minutes", value: "\(store.totalMinutesUsed)")
            }
            HStack {
                statBlock(title: "Sessions", value: "\(store.totalSessionsCompleted)")
                statBlock(title: "Streak", value: "\(store.streakDays) days")
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .appSoftElevatedCard(cornerRadius: 18)
    }

    private var totalEntries: Int {
        store.wishlistDestinations.count + store.checklistItems.count + store.favoritePhrases.count
    }

    private func statBlock(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.appTextSecondary)
            Text(value)
                .font(.title3.weight(.bold))
                .foregroundStyle(Color.appAccent)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var settingsRows: some View {
        VStack(spacing: 12) {
            Button {
                HapticFeedback.lightTap()
                rateApp()
            } label: {
                rowLabel(title: "Rate Us", systemImage: "star.fill")
            }
            .buttonStyle(SettingsRowButtonStyle())

            Button {
                HapticFeedback.lightTap()
                openExternalLink(.privacyPolicy)
            } label: {
                rowLabel(title: "Privacy", systemImage: "hand.raised.fill")
            }
            .buttonStyle(SettingsRowButtonStyle())

            Button {
                HapticFeedback.lightTap()
                openExternalLink(.termsOfUse)
            } label: {
                rowLabel(title: "Terms", systemImage: "doc.text.fill")
            }
            .buttonStyle(SettingsRowButtonStyle())

            Button {
                HapticFeedback.lightTap()
                if let url = URL(string: "mailto:support@example.com") {
                    openURL(url)
                }
            } label: {
                rowLabel(title: "Support", systemImage: "envelope.fill")
            }
            .buttonStyle(SettingsRowButtonStyle())

            Button(role: .destructive) {
                HapticFeedback.lightTap()
                showResetAlert = true
            } label: {
                HStack {
                    Image(systemName: "trash.fill")
                    Text("Reset All Data")
                        .font(.headline.weight(.semibold))
                    Spacer()
                }
                .foregroundStyle(Color.red.opacity(0.9))
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .frame(maxWidth: .infinity)
                .appListTileShell(cornerRadius: 16, intensity: 0.82)
            }
            .buttonStyle(ScaleTapButtonStyle())
        }
    }

    private func rowLabel(title: String, systemImage: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .foregroundStyle(Color.appPrimary)
            Text(title)
                .font(.headline.weight(.semibold))
                .foregroundStyle(Color.appTextPrimary)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color.appTextSecondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity)
        .appListTileShell(cornerRadius: 16, intensity: 0.9)
    }

    private func openExternalLink(_ link: AppExternalLink) {
        if let url = link.url {
            UIApplication.shared.open(url)
        }
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}

private struct SettingsRowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeInOut(duration: 0.16), value: configuration.isPressed)
    }
}
