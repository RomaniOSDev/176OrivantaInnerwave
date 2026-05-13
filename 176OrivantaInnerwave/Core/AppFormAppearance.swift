//
//  AppFormAppearance.swift
//  176OrivantaInnerwave
//

import SwiftUI

extension View {
    /// Fills `Form` / `List` rows with app surface color so system white grouped cards do not show.
    func appFormRowSurface() -> some View {
        listRowBackground(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(AppVisualChrome.listRowFill(intensity: 0.95))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(AppVisualChrome.rimStroke.opacity(0.45), lineWidth: 1)
                )
        )
    }
}

extension View {
    /// Inset field styling for custom editor screens (outside `Form` lists).
    func editorFieldShell() -> some View {
        padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.appBackground.opacity(0.52),
                                Color.appSurface.opacity(0.32)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(AppVisualChrome.rimStroke.opacity(0.55), lineWidth: 1)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(AppVisualChrome.topBevelStroke, lineWidth: 1)
                    .blendMode(.screen)
                    .opacity(0.35)
            )
    }
}

extension View {
    /// Sheet / form stack: hide default chrome, match navigation bar to app background.
    func appThemedNavigationChrome() -> some View {
        toolbarBackground(Color.appBackground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
    }
}
