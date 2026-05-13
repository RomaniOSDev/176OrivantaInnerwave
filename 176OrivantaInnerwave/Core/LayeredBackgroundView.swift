//
//  LayeredBackgroundView.swift
//  176OrivantaInnerwave
//

import SwiftUI

struct LayeredBackgroundView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.appBackground, Color.appSurface],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            RadialGradient(
                colors: [Color.appPrimary.opacity(0.13), Color.clear],
                center: UnitPoint(x: 0.9, y: 0.08),
                startRadius: 0,
                endRadius: 320
            )
            .allowsHitTesting(false)

            RadialGradient(
                colors: [Color.appAccent.opacity(0.1), Color.clear],
                center: UnitPoint(x: 0.12, y: 0.88),
                startRadius: 0,
                endRadius: 280
            )
            .allowsHitTesting(false)

            DiagonalLinesShape(step: 38)
                .stroke(Color.appAccent, lineWidth: 1)
                .opacity(0.055)
                .allowsHitTesting(false)
        }
        .ignoresSafeArea()
    }
}

private struct DiagonalLinesShape: Shape {
    var step: CGFloat = 38

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        var x: CGFloat = 0
        while x <= width + height {
            path.move(to: CGPoint(x: x, y: 0))
            path.addLine(to: CGPoint(x: x + height, y: height))
            x += step
        }
        return path
    }
}
