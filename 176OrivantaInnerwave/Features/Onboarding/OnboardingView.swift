//
//  OnboardingView.swift
//  176OrivantaInnerwave
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var store: TravelDataStore
    @State private var pageIndex = 0

   private let pages: [(title: String, subtitle: String, icon: String)] = [
        (
            "Plan Your Trip",
            "Wishlist, packing lists, and offline references in one calm workspace.",
            "calendar.badge.clock"
        ),
        (
            "Dream Destinations",
            "Save places with dates, notes, and flags — then jump back anytime from Home.",
            "globe.europe.africa.fill"
        ),
        (
            "You’re Ready",
            "Explore Tools for packing and Reference, and track Progress as you travel.",
            "airplane.departure"
        )
    ]

    var body: some View {
        ZStack {
            LayeredBackgroundView()
            VStack(spacing: 0) {
                TabView(selection: $pageIndex) {
                    ForEach(pages.indices, id: \.self) { index in
                        page(for: index)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.28), value: pageIndex)

                bottomChrome
            }
        }
    }

    // MARK: - Page

    @ViewBuilder
    private func page(for index: Int) -> some View {
        VStack(spacing: 18) {
            OnboardingIllustrationView(index: index)
                .padding(.horizontal, 20)
                .padding(.top, 28)

            VStack(spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: pages[index].icon)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(Color.appPrimary)
                    Text(pages[index].title)
                        .font(.title.weight(.bold))
                        .foregroundStyle(Color.appTextPrimary)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                }

                Text(pages[index].subtitle)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color.appTextSecondary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .appElevatedCard(cornerRadius: 20, deepShadow: false)
            .padding(.horizontal, 20)

            Spacer(minLength: 12)
        }
        .transition(.asymmetric(insertion: .opacity.combined(with: .move(edge: .trailing)), removal: .opacity.combined(with: .move(edge: .leading))))
    }

    // MARK: - Bottom

    private var bottomChrome: some View {
        VStack(spacing: 16) {
            pageIndicators

            Button(action: advance) {
                HStack(spacing: 10) {
                    Text(pageIndex == pages.count - 1 ? "Get Started" : "Next")
                        .font(.headline.weight(.semibold))
                    Image(systemName: pageIndex == pages.count - 1 ? "checkmark.circle.fill" : "arrow.right.circle.fill")
                        .font(.title3.weight(.semibold))
                }
                .foregroundStyle(Color.appBackground)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(AppVisualChrome.primaryButtonFill))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.appAccent.opacity(0.45), lineWidth: 1)
                )
                .compositingGroup()
                .shadow(
                    color: AppVisualChrome.shadowGlowPrimary.color,
                    radius: AppVisualChrome.shadowGlowPrimary.radius,
                    y: AppVisualChrome.shadowGlowPrimary.y
                )
            }
            .buttonStyle(ScaleTapButtonStyle())
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 20)
        .appSoftElevatedCard(cornerRadius: 26)
        .padding(.horizontal, 16)
        .padding(.bottom, 20)
    }

    private var pageIndicators: some View {
        HStack(spacing: 8) {
            ForEach(pages.indices, id: \.self) { index in
                Capsule()
                    .fill(index == pageIndex ? AppVisualChrome.primaryButtonFill : AppVisualChrome.listRowFill(intensity: 0.55))
                    .frame(width: index == pageIndex ? 32 : 9, height: 9)
                    .overlay(
                        Capsule()
                            .stroke(AppVisualChrome.rimStroke.opacity(index == pageIndex ? 0.3 : 0.55), lineWidth: 1)
                    )
                    .animation(.spring(response: 0.38, dampingFraction: 0.78), value: pageIndex)
            }
        }
    }

    private func advance() {
        HapticFeedback.lightTap()
        SystemSounds.play(SystemSounds.tick)
        if pageIndex < pages.count - 1 {
            withAnimation(.easeInOut(duration: 0.28)) {
                pageIndex += 1
            }
        } else {
            store.finishOnboarding()
        }
    }
}

// MARK: - Illustrations

private struct OnboardingIllustrationView: View {
    let index: Int
    @State private var appeared = false

    var body: some View {
        Group {
            switch index {
            case 0:
                calendarIllustration
            case 1:
                pinIllustration
            default:
                routeIllustration
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 200)
        .padding(16)
        .appSoftElevatedCard(cornerRadius: 22)
        .scaleEffect(appeared ? 1 : 0.92)
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.45, dampingFraction: 0.82), value: appeared)
        .onAppear {
            appeared = true
        }
        .onChange(of: index) { _ in
            appeared = false
            DispatchQueue.main.async {
                appeared = true
            }
        }
    }

    private var calendarIllustration: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(AppVisualChrome.listRowFill(intensity: 0.85))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(AppVisualChrome.rimStroke.opacity(0.5), lineWidth: 1)
                )

            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Image(systemName: "calendar")
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(Color.appPrimary)
                    Spacer()
                    Capsule()
                        .fill(AppVisualChrome.primaryButtonFill)
                        .frame(width: 56, height: 8)
                }

                Capsule()
                    .fill(AppVisualChrome.primaryButtonFill)
                    .frame(height: 10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.trailing, 36)

                HStack(spacing: 8) {
                    ForEach(0..<5, id: \.self) { idx in
                        Group {
                            if idx == 2 {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(Color.appAccent.opacity(0.55))
                            } else {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(AppVisualChrome.listRowFill(intensity: 0.65))
                            }
                        }
                        .frame(height: 36)
                        .frame(maxWidth: .infinity)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(
                                    AppVisualChrome.rimStroke.opacity(idx == 2 ? 0.65 : 0.35),
                                    lineWidth: 1
                                )
                        )
                    }
                }
            }
            .padding(18)
        }
    }

    private var pinIllustration: some View {
        ZStack {
            Circle()
                .stroke(Color.appBackground.opacity(0.42), lineWidth: 10)
                .frame(width: 178, height: 178)
            Circle()
                .trim(from: 0, to: 0.72)
                .stroke(
                    AngularGradient(
                        colors: [Color.appAccent, Color.appPrimary, Color.appAccent],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 10, lineCap: .round)
                )
                .frame(width: 178, height: 178)
                .rotationEffect(.degrees(-96))

            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(AppVisualChrome.primaryButtonFill)
                    .frame(width: 72, height: 72)
                    .rotationEffect(.degrees(12))
                    .shadow(color: AppVisualChrome.shadowAmbient.color, radius: 8, y: 4)
                Image(systemName: "mappin.and.ellipse")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(Color.appBackground)
            }
            .offset(y: 8)
        }
    }

    private var routeIllustration: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(AppVisualChrome.listRowFill(intensity: 0.75))
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(AppVisualChrome.rimStroke, lineWidth: 2)

            Path { path in
                path.move(to: CGPoint(x: 36, y: 100))
                path.addQuadCurve(to: CGPoint(x: 220, y: 52), control: CGPoint(x: 130, y: 130))
            }
            .stroke(
                LinearGradient(colors: [Color.appPrimary, Color.appAccent], startPoint: .leading, endPoint: .trailing),
                style: StrokeStyle(lineWidth: 5, lineCap: .round, dash: [12, 8])
            )

            ZStack {
                Circle()
                    .fill(AppVisualChrome.panelFillLifted)
                    .frame(width: 56, height: 56)
                Circle()
                    .stroke(AppVisualChrome.rimStroke.opacity(0.7), lineWidth: 1)
                Image(systemName: "airplane")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(Color.appPrimary)
            }
            .offset(x: 62, y: -18)
        }
        .padding(14)
    }
}

struct ScaleTapButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.easeInOut(duration: 0.18), value: configuration.isPressed)
    }
}
