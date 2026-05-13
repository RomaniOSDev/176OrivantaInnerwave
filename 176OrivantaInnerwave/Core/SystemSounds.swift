//
//  SystemSounds.swift
//  176OrivantaInnerwave
//

import AudioToolbox

enum SystemSounds {
    static func play(_ id: SystemSoundID) {
        AudioServicesPlaySystemSound(id)
    }

    static let successPing: SystemSoundID = 1057
    static let tick: SystemSoundID = 1003
    static let wishlistAdded: SystemSoundID = 1104
    static let tock: SystemSoundID = 1103
    static let vibrate: SystemSoundID = kSystemSoundID_Vibrate
}
