//
//  Permissions.swift
//  BuyMeACoffee_Assessment
//
//  Created by VISHNU MANGALASHERY on 27/06/26.
//

import AVFoundation

enum Permissions {
    
    static func requestMicrophone() async -> Bool {
        await withCheckedContinuation { continuation in
            if #available(iOS 17.0, *) {
                AVAudioApplication.requestRecordPermission { granted in
                    continuation.resume(returning: granted)
                }
            } else {
                AVAudioSession.sharedInstance().requestRecordPermission { granted in
                    continuation.resume(returning: granted)
                }
            }
        }
    }
}
