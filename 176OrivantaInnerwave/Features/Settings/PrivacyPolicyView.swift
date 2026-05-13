//
//  PrivacyPolicyView.swift
//  176OrivantaInnerwave
//

import SwiftUI

enum PrivacyPolicyLoader {
    static func bundledMarkdown() -> String {
        guard let url = Bundle.main.url(forResource: "privacy_policy", withExtension: "md"),
              let data = try? Data(contentsOf: url),
              let text = String(data: data, encoding: .utf8) else {
            return "# Privacy Policy\nBundled policy file is missing."
        }
        return text
    }
}

struct PrivacyPolicyView: View {
    let markdown: String

    var body: some View {
        ScrollView {
            Group {
                if let attributed = try? AttributedString(
                    markdown: markdown,
                    options: AttributedString.MarkdownParsingOptions(interpretedSyntax: .full)
                ) {
                    Text(attributed)
                        .foregroundStyle(Color.appTextPrimary)
                        .tint(Color.appPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    Text("Unable to display the privacy policy.")
                        .foregroundStyle(Color.appTextSecondary)
                }
            }
            .padding(16)
        }
        .background(Color.appBackground)
    }
}

struct PrivacyPolicyContainerView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            PrivacyPolicyView(markdown: PrivacyPolicyLoader.bundledMarkdown())
                .navigationTitle("Privacy Policy")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Close") {
                            HapticFeedback.lightTap()
                            dismiss()
                        }
                        .foregroundStyle(Color.appPrimary)
                    }
                }
        }
    }
}
