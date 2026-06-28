//
//  Theme.swift
//  BuyMeACoffee_Assessment
//
//  Created by VISHNU MANGALASHERY on 27/06/26.
//

import Foundation
import SwiftUI

enum Theme {
    static let accent = Color(red: 0.45, green: 0.40, blue: 0.95)
    static let record = Color(red: 0.95, green: 0.27, blue: 0.33)

    static let waveformActive = accent
    static let waveformInactive = Color.secondary.opacity(0.30)

    static let cornerRadius: CGFloat = 16
}
