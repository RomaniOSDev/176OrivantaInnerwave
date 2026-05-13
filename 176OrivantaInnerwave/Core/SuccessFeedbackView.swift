//
//  SuccessFeedbackView.swift
//  176OrivantaInnerwave
//

import SwiftUI

struct SuccessCheckmarkBadge: View {
    @Binding var isVisible: Bool

    var body: some View {
        ZStack {
            if isVisible {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 56, weight: .semibold))
                    .foregroundStyle(Color.appAccent)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.65), value: isVisible)
    }
}

enum SuccessFeedback {
    @MainActor
    static func playStandardSuccess() {
        HapticFeedback.success()
        SystemSounds.play(SystemSounds.successPing)
    }
}
