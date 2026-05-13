//
//  AppExternalLinks.swift
//  176OrivantaInnerwave
//

import Foundation

enum AppExternalLink: String, CaseIterable {
    case privacyPolicy = "https://orivanta176innerwave.site/privacy/181"
    case termsOfUse = "https://orivanta176innerwave.site/terms/181"

    var url: URL? {
        URL(string: rawValue)
    }
}
