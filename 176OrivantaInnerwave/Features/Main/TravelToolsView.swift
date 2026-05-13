//
//  TravelToolsView.swift
//  176OrivantaInnerwave
//

import SwiftUI

struct TravelToolsView: View {
    private enum Panel: Int, CaseIterable, Identifiable {
        case packing
        case reference

        var id: Int { rawValue }

        var title: String {
            switch self {
            case .packing: return "Packing"
            case .reference: return "Reference"
            }
        }

        var subtitle: String {
            switch self {
            case .packing: return "Trip checklists"
            case .reference: return "Rates & phrases"
            }
        }

        var icon: String {
            switch self {
            case .packing: return "suitcase.fill"
            case .reference: return "books.vertical.fill"
            }
        }

        var accentGlyph: String {
            switch self {
            case .packing: return "checklist"
            case .reference: return "globe"
            }
        }
    }

    @State private var panel: Panel = .packing

    var body: some View {
        ZStack {
            LayeredBackgroundView()
            VStack(spacing: 0) {
                toolsChrome
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 6)

                Group {
                    switch panel {
                    case .packing:
                        PackingView()
                            .transition(.opacity.combined(with: .scale(scale: 0.985)))
                    case .reference:
                        ReferenceView()
                            .transition(.opacity.combined(with: .scale(scale: 0.985)))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .animation(.spring(response: 0.38, dampingFraction: 0.86), value: panel)
            }
        }
    }

    private var toolsChrome: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.appPrimary.opacity(0.35),
                                    Color.appAccent.opacity(0.28)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 44, height: 44)
                    Image(systemName: panel.accentGlyph)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Color.appPrimary)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("Travel utilities")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(Color.appTextPrimary)
                    Text("Pack with clarity and keep references ready offline.")
                        .font(.subheadline)
                        .foregroundStyle(Color.appTextSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }

            HStack(spacing: 10) {
                ForEach(Panel.allCases) { item in
                    panelChip(item, selected: panel == item)
                }
            }
        }
        .padding(18)
        .appSoftElevatedCard(cornerRadius: 22)
    }

    private func panelChip(_ item: Panel, selected: Bool) -> some View {
        Button {
            guard panel != item else { return }
            HapticFeedback.lightTap()
            withAnimation(.spring(response: 0.38, dampingFraction: 0.86)) {
                panel = item
            }
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Image(systemName: item.icon)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(selected ? Color.appBackground : Color.appPrimary)
                    Text(item.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(selected ? Color.appBackground : Color.appTextPrimary)
                }
                Text(item.subtitle)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(selected ? Color.appBackground.opacity(0.88) : Color.appTextSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(selected ? Color.appPrimary : Color.appBackground.opacity(0.38))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        selected ? Color.appAccent.opacity(0.45) : Color.appAccent.opacity(0.14),
                        lineWidth: selected ? 1.5 : 1
                    )
            )
        }
        .buttonStyle(ScaleTapButtonStyle())
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
