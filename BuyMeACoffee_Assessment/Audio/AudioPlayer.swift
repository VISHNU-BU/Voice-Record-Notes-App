//
//  AudioPlayer.swift
//  BuyMeACoffee_Assessment
//
//  Created by VISHNU MANGALASHERY on 27/06/26.
//

import AVFoundation
import Combine

@MainActor
final class AudioPlayer: NSObject, ObservableObject {

    @Published private(set) var isPlaying = false
    @Published private(set) var currentTime: TimeInterval = 0
    @Published private(set) var duration: TimeInterval = 0
    @Published private(set) var currentRecordingID: UUID?

    private var player: AVAudioPlayer?
    private var displayLink: DisplayLink?

    var progress: Double {
        guard duration > 0 else { return 0 }
        return min(1, max(0, currentTime / duration))
    }

    func load(_ recording: Recording) {
        guard currentRecordingID != recording.id else { return }
        stop()
        do {
            try configureSession()
            let player = try AVAudioPlayer(contentsOf: recording.url)
            player.delegate = self
            player.prepareToPlay()
            self.player = player
            self.duration = player.duration
            self.currentTime = 0
            self.currentRecordingID = recording.id
        } catch {
            print("AudioPlayer load failed: \(error)")
        }
    }

    func play(_ recording: Recording) {
        load(recording)
        play()
    }

    func togglePlayPause(for recording: Recording) {
        if currentRecordingID == recording.id, isPlaying {
            pause()
        } else {
            play(recording)
        }
    }

    private func play() {
        guard let player else { return }
        player.play()
        isPlaying = true
        startTicking()
    }

    func pause() {
        player?.pause()
        isPlaying = false
        displayLink?.stop()
        displayLink = nil
    }

    func seek(toFraction fraction: Double) {
        guard let player else { return }
        let time = max(0, min(duration, duration * fraction))
        player.currentTime = time
        currentTime = time
    }

    func skip(by seconds: TimeInterval) {
        guard let player else { return }
        let time = max(0, min(duration, player.currentTime + seconds))
        player.currentTime = time
        currentTime = time
    }

    func stop() {
        displayLink?.stop()
        displayLink = nil
        player?.stop()
        player = nil
        isPlaying = false
        currentTime = 0
        duration = 0
        currentRecordingID = nil
    }

    private func startTicking() {
        let link = DisplayLink { [weak self] in self?.tick() }
        link.start()
        displayLink = link
    }

    private func tick() {
        guard let player, player.isPlaying else { return }
        currentTime = player.currentTime
    }

    private func configureSession() throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playback, mode: .default)
        try session.setActive(true)
    }
}

extension AudioPlayer: AVAudioPlayerDelegate {
    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in
            self.isPlaying = false
            self.currentTime = 0
            self.player?.currentTime = 0
            self.displayLink?.stop()
            self.displayLink = nil
        }
    }
}
