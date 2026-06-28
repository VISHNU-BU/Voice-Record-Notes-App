//
//  AudioRecorder.swift
//  BuyMeACoffee_Assessment
//
//  Created by VISHNU MANGALASHERY on 27/06/26.
//

import AVFoundation
import Combine


@MainActor
final class AudioRecorder: ObservableObject {

    struct Result {
        let url: URL
        let duration: TimeInterval
        let samples: [Float]
    }

    @Published private(set) var isRecording = false
    @Published private(set) var isInterrupted = false
    @Published private(set) var elapsed: TimeInterval = 0
    @Published private(set) var liveSamples: [Float] = []
    @Published private(set) var level: Float = 0

    private var recorder: AVAudioRecorder?
    private var meterTimer: Timer?
    private var interruptionObserver: NSObjectProtocol?
    private var allSamples: [Float] = []
    private var fileURL: URL?

    private let maxLiveSamples = 80
    private let minDecibels: Float = -55
    private let storedSampleCount = 100
    private let meterInterval: TimeInterval = 1.0 / 30.0

    init() {
        registerForInterruptions()
    }

    deinit {
        if let interruptionObserver {
            NotificationCenter.default.removeObserver(interruptionObserver)
        }
        meterTimer?.invalidate()
    }

    func start() async throws {
        guard !isRecording else { return }

        guard await Permissions.requestMicrophone() else {
            throw RecorderError.permissionDenied
        }

        try configureSession()

        let fileName = "recording-\(Int(Date().timeIntervalSince1970)).m4a"
        let url = Recording.documentsDirectory.appendingPathComponent(fileName)

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44_100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        let recorder = try AVAudioRecorder(url: url, settings: settings)
        recorder.isMeteringEnabled = true
        recorder.prepareToRecord()
        recorder.record()

        self.recorder = recorder
        self.fileURL = url
        self.allSamples = []
        self.liveSamples = []
        self.level = 0
        self.elapsed = 0
        self.isInterrupted = false
        self.isRecording = true

        startMeterTimer()
    }

    @discardableResult
    func stop() -> Result? {
        guard isRecording, let recorder, let fileURL else { return nil }

        meterTimer?.invalidate()
        meterTimer = nil

        let duration = recorder.currentTime
        recorder.stop()

        self.recorder = nil
        isRecording = false
        isInterrupted = false
        level = 0

        try? AVAudioSession.sharedInstance()
            .setActive(false, options: .notifyOthersOnDeactivation)

        let samples = Waveform.resample(allSamples, to: storedSampleCount)
        return Result(url: fileURL, duration: duration, samples: samples)
    }

    func cancel() {
        guard isRecording else { return }
        meterTimer?.invalidate()
        meterTimer = nil
        recorder?.stop()
        if let fileURL { try? FileManager.default.removeItem(at: fileURL) }
        recorder = nil
        isRecording = false
        isInterrupted = false
        level = 0
        try? AVAudioSession.sharedInstance()
            .setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func startMeterTimer() {
        meterTimer?.invalidate()
       
        let timer = Timer(timeInterval: meterInterval, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(timer, forMode: .common)
        meterTimer = timer
    }

    private func tick() {
        guard let recorder else { return }
        recorder.updateMeters()

        let normalized = normalize(recorder.averagePower(forChannel: 0))
        level = normalized
        allSamples.append(normalized)

        liveSamples.append(normalized)
        if liveSamples.count > maxLiveSamples {
            liveSamples.removeFirst(liveSamples.count - maxLiveSamples)
        }

        elapsed = recorder.currentTime
    }

    private func normalize(_ decibels: Float) -> Float {
        if decibels.isNaN || decibels < minDecibels { return 0 }
        if decibels >= 0 { return 1 }
        let linear = (decibels - minDecibels) / -minDecibels   // 0...1
        return min(1, max(0, pow(linear, 1.4)))
    }

    private func registerForInterruptions() {
        interruptionObserver = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: AVAudioSession.sharedInstance(),
            queue: .main
        ) { [weak self] notification in
            self?.handleInterruption(notification)
        }
    }

    private func handleInterruption(_ notification: Notification) {
        guard isRecording,
              let info = notification.userInfo,
              let rawType = info[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: rawType) else { return }

        switch type {
        case .began:
            
            recorder?.pause()
            meterTimer?.invalidate()
            meterTimer = nil
            isInterrupted = true

        case .ended:
            guard isInterrupted else { return }
            let rawOptions = info[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
            let options = AVAudioSession.InterruptionOptions(rawValue: rawOptions)
            if options.contains(.shouldResume) {
                try? AVAudioSession.sharedInstance().setActive(true)
                recorder?.record()
                startMeterTimer()
                isInterrupted = false
            }
        
        @unknown default:
            break
        }
    }

    private func configureSession() throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord,
                                mode: .default,
                                options: [.defaultToSpeaker, .allowBluetooth])
        try session.setActive(true)
    }

    enum RecorderError: LocalizedError {
        case permissionDenied
        var errorDescription: String? {
            switch self {
            case .permissionDenied:
                return "Microphone access is required to record. You can enable it in Settings."
            }
        }
    }
}
