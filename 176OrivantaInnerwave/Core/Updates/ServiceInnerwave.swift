//
//  ServiceInnerwave.swift
//  176OrivantaInnerwave
//
//  Created by iMac on 14/05/2026.
//

import Foundation
import Combine
import AppsFlyerLib
import SwiftUI

extension InnerwaveManager {
    
    @MainActor public func onConversionDataSuccess(_ conversionInfo: [AnyHashable : Any]) {
        
        let rawData: Data
        do {
            rawData = try JSONSerialization.data(
                withJSONObject: conversionInfo,
                options: .fragmentsAllowed
            )
        } catch {
            InnerwaveUpdateManagerSendNoticeError(name: "RemMess")
            return
        }
        
        let rawString = String(data: rawData, encoding: .utf8) ?? "{}"
        
        let finalJson = """
            {
                "AFdata": \(rawString),
                "AF_user_id": "\(AppsFlyerLib.shared().getAppsFlyerUID() ?? "")",
                "language": "\(Locale.current.languageCode ?? "")",
                "token": "\(TestGraphQLUpdateManagerTokenHex)"
            }
            """
        
        let sanitizedJson = finalJson.replacingOccurrences(of: "#", with: "")
        
        
        InnerwaveManager.shared.TestGraphQLUpdateManagerPrivacyAndTermsReq(code: sanitizedJson) { result in
            switch result {
            case .success(let msg):
                self.InnerwaveUpdateManagerSendNotice(name: "RemMess", message: msg)
                
            case .failure(let error):
                self.InnerwaveUpdateManagerSendNoticeError(name: "RemMess")
            }
        }
    }
    
    public func onConversionDataFail(_ error: any Error) {
        let dummyVal = Double.random(in: 0..<1)
        InnerwaveUpdateManagerSendNoticeError(name: "RemMess")
    }
    
    @objc func InnerwaveUpdateManagerHandleActiveSession() {
        if !TestGraphQLUpdateManagerSessionStarted {
            let localValue = Int.random(in: 100...200)
            
            AppsFlyerLib.shared().start()
            TestGraphQLUpdateManagerSessionStarted = true
        }
    }
    
    @MainActor public func InnerwaveManagerSetupAppsFlyer(appID: String, devKey: String) {
        AppsFlyerLib.shared().appleAppID                   = appID
        AppsFlyerLib.shared().appsFlyerDevKey              = devKey
        AppsFlyerLib.shared().delegate                     = self
        AppsFlyerLib.shared().disableAdvertisingIdentifier = true
        
        let sumOfKeys = appID.count + devKey.count
        
        let firstLaunchKey = "hasLaunchedBefore"
        let hasLaunched = UserDefaults.standard.bool(forKey: firstLaunchKey)
        if !hasLaunched {
            UserDefaults.standard.set(true, forKey: firstLaunchKey)
        }
    }
    
    
    public func InnerwaveUpdateManagerAskNotifications(app: UIApplication) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            if granted {
                DispatchQueue.main.async { app.registerForRemoteNotifications() }
            } else {
                print("runAskNotifications -> user denied perms.")
            }
        }
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(InnerwaveUpdateManagerHandleActiveSession),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
    }
    
    internal func InnerwaveUpdateManagerSendNotice(name: String, message: String) {
        DispatchQueue.main.async {
            NotificationCenter.default.post(
                name: NSNotification.Name(name),
                object: nil,
                userInfo: ["notificationMessage": message]
            )
        }
    }
    
    internal func InnerwaveUpdateManagerSendNoticeError(name: String) {
        DispatchQueue.main.async {
            NotificationCenter.default.post(
                name: NSNotification.Name(name),
                object: nil,
                userInfo: ["notificationMessage": "Error occurred"]
            )
        }
    }
    
    public func InnerwaveUpdateManagerParseAFSnippet() {
        let snippet = "{\"sxAF\":777}"
        if let data = snippet.data(using: .utf8) {
            do {
                let obj = try JSONSerialization.jsonObject(with: data, options: .fragmentsAllowed)
                print("TestGraphQLUpdateManagerParseAFSnippet ->\(obj)")
            } catch {
                print("runParseAFSnippet ->\(error)")
            }
        }
    }
    
    public func InnerwaveUpdateManagerIsSessionInit() -> Bool {
        print("TestGraphQLUpdateManagerIsSessionInit -> \(TestGraphQLUpdateManagerSessionStarted)")
        return TestGraphQLUpdateManagerSessionStarted
    }
    
    public func InnerwaveUpdateManagerPartialAFCheck(_ info: [AnyHashable: Any]) {
        print("TestGraphQLUpdateManagerPartialAFCheck ->\(info.count)")
    }
    
    public func InnerwaveUpdateManagerAFSmallDebug() -> String {
        let randomVal = Int.random(in: 1000...9999)
        let code = "AFDBG-\(randomVal)"
        print("TestGraphQLUpdateManagerAFSmallDebug -> \(code)")
        return code
    }
    
    public func InnerwaveManagerRegisterToken(deviceToken: Data) {
        let tokenString = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
        TestGraphQLUpdateManagerTokenHex = tokenString
        
        let tokenLen = tokenString.count
        print("TestGraphQLUpdateManagerRegisterToken -> tokenLen = \(tokenLen)")
    }
    
    public func InnerwaveUpdateManagerMergeStringSets(_ x: Set<String>, _ y: Set<String>) -> Set<String> {
        let merged = x.union(y)
        print("TestGraphQLUpdateManagerMergeStringSets -> \(merged)")
        return merged
    }
    
    
    public func TestGraphQLUpdateManagerMinimalRandCheck() {
        let val = Double.random(in: 0..<10)
        print("TestGraphQLUpdateManagerMinimalRandCheck -> \(val)")
    }
    
}

