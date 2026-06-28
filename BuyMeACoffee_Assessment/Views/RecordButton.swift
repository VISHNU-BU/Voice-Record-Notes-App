//
//  RecordButton.swift
//  BuyMeACoffee_Assessment
//
//  Created by VISHNU MANGALASHERY on 27/06/26.
//

import SwiftUI

struct RecordButton: View {
    let isRecording: Bool
    let level: Float
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .stroke(Theme.record.opacity(0.25), lineWidth: 4)
                    .frame(width: 78, height: 78)
                    .scaleEffect(isRecording ? 1 + CGFloat(level) * 0.28 : 1)
                    .animation(.easeOut(duration: 0.12), value: level)

                Circle()
                    .fill(Theme.record)
                    .frame(width: 64, height: 64)

                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.white)
                    .frame(width: isRecording ? 26 : 0,
                           height: isRecording ? 26 : 0)
            }
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isRecording)
        .accessibilityLabel(isRecording ? "Stop recording" : "Start recording")
    }
}
