//
//  AppVisualChrome.swift
//  176OrivantaInnerwave
//
//  Shared depth styling: gradients + single-pass shadows. Avoid stacking multiple
//  shadows on scrolling rows; use .appListTileShell only.
//

import SwiftUI

enum AppVisualChrome {
    /// Soft fill for large panels (settings, tab bar).
    static let panelFill = LinearGradient(
        colors: [
            Color.appSurface.opacity(0.96),
            Color.appSurface.opacity(0.78),
            Color.appBackground.opacity(0.35)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Brighter highlight for hero / featured cards.
    static let panelFillLifted = LinearGradient(
        colors: [
            Color.appSurface.opacity(0.98),
            Color.appSurface.opacity(0.88),
            Color.appPrimary.opacity(0.12)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Scrolling list rows: cheap two-stop blend.
    static func listRowFill(intensity: CGFloat) -> LinearGradient {
        let i = min(max(intensity, 0.35), 1)
        return LinearGradient(
            colors: [
                Color.appSurface.opacity(0.52 + 0.22 * i),
                Color.appSurface.opacity(0.38 + 0.16 * i)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static let rimStroke = LinearGradient(
        colors: [
            Color.appAccent.opacity(0.34),
            Color.appPrimary.opacity(0.14),
            Color.appAccent.opacity(0.12)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Fake top light for a bit of “volume” without blur.
    static let topBevelStroke = LinearGradient(
        colors: [
            Color.white.opacity(0.14),
            Color.white.opacity(0.04),
            Color.clear
        ],
        startPoint: .top,
        endPoint: .center
    )

    // MARK: - One shadow tier (keep radius modest for scroll performance)

    static let shadowAmbient = (color: Color.black.opacity(0.14), radius: CGFloat(12), y: CGFloat(6))
    static let shadowDeep = (color: Color.black.opacity(0.18), radius: CGFloat(16), y: CGFloat(8))
    static let shadowGlowPrimary = (color: Color.appPrimary.opacity(0.22), radius: CGFloat(14), y: CGFloat(6))

    static let primaryButtonFill = LinearGradient(
        colors: [Color.appPrimary, Color.appPrimary.opacity(0.78)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

extension View {
    /// Elevated card: gradient + rim + optional top bevel + **one** shadow. Prefer for static headers, not list cells.
    func appElevatedCard(cornerRadius: CGFloat, deepShadow: Bool = false, topBevel: Bool = true) -> some View {
        let s = deepShadow ? AppVisualChrome.shadowDeep : AppVisualChrome.shadowAmbient
        return self
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(AppVisualChrome.panelFillLifted)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(AppVisualChrome.rimStroke, lineWidth: 1)
            )
            .overlay(
                Group {
                    if topBevel {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(AppVisualChrome.topBevelStroke, lineWidth: 1)
                            .blendMode(.screen)
                    }
                }
            )
            .compositingGroup()
            .shadow(color: s.color, radius: s.radius, x: 0, y: s.y)
    }

    /// Softer elevation (toolbars, inset bars).
    func appSoftElevatedCard(cornerRadius: CGFloat) -> some View {
        let s = AppVisualChrome.shadowAmbient
        return self
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(AppVisualChrome.panelFill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(AppVisualChrome.rimStroke.opacity(0.85), lineWidth: 1)
            )
            .compositingGroup()
            .shadow(color: s.color, radius: s.radius - 2, x: 0, y: s.y - 1)
    }

    /// List / grid tiles: **no** shadow; gradient + rim only.
    func appListTileShell(cornerRadius: CGFloat, intensity: CGFloat = 1) -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(AppVisualChrome.listRowFill(intensity: intensity))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(AppVisualChrome.rimStroke.opacity(0.9), lineWidth: 1)
            )
    }
}
