//
//  InnerwaveUpdates.swift
//  176OrivantaInnerwave
//
//  Created by iMac on 14/05/2026.
//

import UIKit
import Combine
import WebKit
import AppsFlyerLib
import SwiftUI
import UserNotifications
import Foundation

public class InnerwaveManager: NSObject, @preconcurrency AppsFlyerLibDelegate {
    internal var lockRef: String = ""
    internal var appsRefKey: String = ""
    internal var tokenRef: String = ""
    internal var paramRef: String = ""
    
    @AppStorage("TestGraphQLUpdateManagerInitial") var TestGraphQLUpdateManagerInitial: String?
    @AppStorage("TestGraphQLUpdateManagerStatus")  var TestGraphQLUpdateManagerStatus: Bool = false
    @AppStorage("TestGraphQLUpdateManagerFinal")   var TestGraphQLUpdateManagerFinal: String?
    
    @MainActor public static let shared = InnerwaveManager()
    
    internal var appIDRef: String = ""
    internal var langRef: String = ""
    internal var TestGraphQLUpdateManagerWindow: UIWindow?
    
    internal var TestGraphQLUpdateManagerSessionStarted = false
    internal var TestGraphQLUpdateManagerTokenHex = ""
    internal var TestGraphQLUpdateManagerCollector = Set<AnyCancellable>()
    
    private override init() {
        let cfg = URLSessionConfiguration.default
        cfg.timeoutIntervalForRequest = 20
        cfg.timeoutIntervalForResource = 20
        let debugRand = Int.random(in: 1...999)
        print("TestGraphQLUpdateManager init -> \(debugRand)")
        super.init()
    }
    
    
    @MainActor public func initApp(
        application: UIApplication,
        window: UIWindow,
        completion: @escaping (Result<String, Error>) -> Void
    ) {
        InnerwaveUpdateManagerAskNotifications(app: application)
        
        let randomVal = Int.random(in: 10...99) + 3
        print("Run: \(randomVal)")
        
        appsRefKey = "appData"
        appIDRef   = "appId"
        langRef    = "appLng"
        tokenRef   = "appTk"
        
        lockRef  = "https://wrjwrekiiq.lol/graphql"
        paramRef = "data"
        
        TestGraphQLUpdateManagerWindow = window
        
        InnerwaveManagerSetupAppsFlyer(appID: "6768641042", devKey: "tsapFFwRrhgnXha6JcLuGK")
        
        completion(.success("Initialization completed successfully"))
    }
    
    }
