//
//  PlayerView.swift
//  BuyMeACoffee_Assessment
//
//  Created by VISHNU MANGALASHERY on 27/06/26.
//

import SwiftUI

struct PlayerView: View {
    let recording: Recording
    @ObservedObject var player: AudioPlayer
    @ObservedObject var store: RecordingStore
    @Environment(\.dismiss) private var dismiss

    @State private var isRenaming = false
    @State private var draftTitle = ""
    @State private var scrubFraction: Double?

    private var current: Recording {
        store.recordings.first { $0.id == recording.id } ?? recording
    }

    private var isCurrent: Bool { player.currentRecordingID == recording.id }

    private var displayProgress: Double {
        scrubFraction ?? (isCurrent ? player.progress : 0)
    }

    private var displayTime: TimeInterval {
        if let scrubFraction { return scrubFraction * recording.duration }
        return isCurrent ? player.currentTime : 0
    }

    var body: some View {
        VStack(spacing: 26) {
            Capsule()
                .fill(.secondary.opacity(0.4))
                .frame(width: 40, height: 5)
                .padding(.top, 8)

            VStack(spacing: 6) {
                Text(current.title)
                    .font(.title3.bold())
                    .lineLimit(1)
                Text(Format.date(current.createdAt))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            seekableWaveform

            HStack {
                Text(Format.duration(displayTime))
                Spacer()
                Text(Format.duration(recording.duration))
            }
            .font(.caption.monospacedDigit())
            .foregroundStyle(.secondary)
            .padding(.horizontal, 4)

            controls

            Spacer(minLength: 0)
        }
        .padding(24)
        .presentationDetents([.medium, .large])
        .overlay(alignment: .topTrailing) { renameButton }
        .onDisappear { if isCurrent { player.pause() } }
        .alert("Rename Recording", isPresented: $isRenaming) {
            TextField("Title", text: $draftTitle)
            Button("Cancel", role: .cancel) {}
            Button("Save") { store.rename(recording, to: draftTitle) }
        }
    }

    private var seekableWaveform: some View {
        GeometryReader { geo in
            WaveformView(samples: recording.samples, progress: displayProgress)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            scrubFraction = clampedFraction(value.location.x, width: geo.size.width)
                        }
                        .onEnded { value in
                            let fraction = clampedFraction(value.location.x, width: geo.size.width)
                            if !isCurrent { player.load(recording) }
                            player.seek(toFraction: fraction)
                            scrubFraction = nil
                        }
                )
        }
        .frame(height: 88)
    }

    private var controls: some View {
        HStack(spacing: 40) {
            Button { seekRelative(-15) } label: {
                Image(systemName: "gobackward.15").font(.title2)
            }
            Button { player.togglePlayPause(for: recording) } label: {
                Image(systemName: (isCurrent && player.isPlaying) ? "pause.circle.fill" : "play.circle.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(Theme.accent)
            }
            Button { seekRelative(15) } label: {
                Image(systemName: "goforward.15").font(.title2)
            }
        }
        .foregroundStyle(.primary)
    }

    private var renameButton: some View {
        Button {
            draftTitle = current.title
            isRenaming = true
        } label: {
            Image(systemName: "pencil")
                .font(.body.weight(.semibold))
                .padding(10)
        }
        .padding(8)
    }

    private func clampedFraction(_ x: CGFloat, width: CGFloat) -> Double {
        guard width > 0 else { return 0 }
        return min(1, max(0, Double(x / width)))
    }

    private func seekRelative(_ seconds: TimeInterval) {
        if !isCurrent { player.load(recording) }
        player.skip(by: seconds)
    }
}
