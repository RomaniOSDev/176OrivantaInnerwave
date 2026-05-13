//
//  AchievementBannerController.swift
//  176OrivantaInnerwave
//

import Combine
import SwiftUI

@MainActor
final class AchievementBannerController: ObservableObject {
    @Published private(set) var bannerTitle: String?
    @Published private(set) var bannerVisible: Bool = false

    private var queue: [String] = []
    private var running = false

    func enqueue(_ titles: [String]) {
        guard titles.isEmpty == false else { return }
        queue.append(contentsOf: titles)
        guard running == false else { return }
        running = true
        Task {
            await process()
        }
    }

    private func process() async {
        while queue.isEmpty == false {
            let next = queue.removeFirst()
            bannerTitle = next
            withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) {
                bannerVisible = true
            }
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            withAnimation(.easeInOut(duration: 0.3)) {
                bannerVisible = false
            }
            try? await Task.sleep(nanoseconds: 350_000_000)
            bannerTitle = nil
        }
        running = false
    }
}

struct AchievementBannerOverlay: View {
    @ObservedObject var controller: AchievementBannerController

    var body: some View {
        VStack {
            if let title = controller.bannerTitle {
                HStack(spacing: 10) {
                    Image(systemName: "star.circle.fill")
                        .foregroundStyle(Color.appPrimary)
                    Text("Achievement Unlocked")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.appTextSecondary)
                    Spacer(minLength: 0)
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.appTextPrimary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(AppVisualChrome.panelFillLifted)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(AppVisualChrome.rimStroke.opacity(0.8), lineWidth: 1)
                )
                .compositingGroup()
                .shadow(color: AppVisualChrome.shadowAmbient.color, radius: AppVisualChrome.shadowAmbient.radius, y: AppVisualChrome.shadowAmbient.y)
                .padding(.horizontal, 16)
                .offset(y: controller.bannerVisible ? 0 : -140)
                .opacity(controller.bannerVisible ? 1 : 0)
                .accessibilityElement(children: .combine)
            }
            Spacer()
        }
        .padding(.top, 12)
        .allowsHitTesting(false)
    }
}
