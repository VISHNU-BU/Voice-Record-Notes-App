//
//  RecordingRow.swift
//  BuyMeACoffee_Assessment
//
//  Created by VISHNU MANGALASHERY on 27/06/26.
//

import SwiftUI

struct RecordingRow: View {
    let recording: Recording
    let isPlaying: Bool

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Theme.accent.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: isPlaying ? "waveform" : "play.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Theme.accent)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(recording.title)
                    .font(.body.weight(.semibold))
                    .lineLimit(1)
                Text(Format.date(recording.createdAt))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            WaveformView(samples: recording.samples,
                         activeColor: Theme.accent.opacity(0.55),
                         inactiveColor: Theme.accent.opacity(0.55))
                .frame(width: 54, height: 26)

            Text(Format.duration(recording.duration))
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }
}
