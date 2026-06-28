//
//  ContentView.swift
//  BuyMeACoffee_Assessment
//
//  Created by VISHNU MANGALASHERY on 27/06/26.
//

import SwiftUI
import UIKit

struct ContentView: View {
    @StateObject private var store = RecordingStore()
    @StateObject private var recorder = AudioRecorder()
    @StateObject private var player = AudioPlayer()

    @State private var selected: Recording?
    @State private var errorMessage: String?
    @State private var showError = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                content
                recordBar
            }
            .navigationTitle("Voice Notes")
            .background(Color(uiColor: .systemGroupedBackground))
        }
        .sheet(item: $selected) { recording in
            PlayerView(recording: recording, player: player, store: store)
        }
        .alert("Recording Error", isPresented: $showError, presenting: errorMessage) { _ in
            Button("OK", role: .cancel) {}
        } message: { message in
            Text(message)
        }
    }

    @ViewBuilder private var content: some View {
        if store.recordings.isEmpty {
            EmptyStateView()
        } else {
            List {
                ForEach(store.recordings) { recording in
                    Button { selected = recording } label: {
                        RecordingRow(
                            recording: recording,
                            isPlaying: player.currentRecordingID == recording.id && player.isPlaying
                        )
                    }
                    .buttonStyle(.plain)
                    .listRowBackground(Color(uiColor: .secondarySystemGroupedBackground))
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) { store.delete(recording) } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                    .contextMenu {
                        Button { selected = recording } label: { Label("Play", systemImage: "play") }
                        Button(role: .destructive) { store.delete(recording) } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .safeAreaInset(edge: .bottom) {
                Color.clear.frame(height: recorder.isRecording ? 190 : 130)
            }
        }
    }

    private var recordBar: some View {
        VStack(spacing: 14) {
            if recorder.isRecording {
                HStack(spacing: 8) {
                    Circle()
                        .fill(recorder.isInterrupted ? Color.secondary : Theme.record)
                        .frame(width: 9, height: 9)
                    Text(Format.duration(recorder.elapsed))
                        .font(.headline.monospacedDigit())
                    Spacer()
                    Text(recorder.isInterrupted ? "Paused" : "Recording…")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                LiveWaveformView(samples: recorder.liveSamples)
                    .frame(height: 56)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }

            RecordButton(isRecording: recorder.isRecording, level: recorder.level) {
                toggleRecording()
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
        .shadow(color: .black.opacity(0.10), radius: 14, y: 4)
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: recorder.isRecording)
    }

    private func toggleRecording() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        if recorder.isRecording {
            if let result = recorder.stop() {
                store.add(title: defaultTitle(), result: result)
            }
        } else {
            Task {
                do {
                    try await recorder.start()
                } catch {
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        }
    }

    private func defaultTitle() -> String {
        "Recording \(store.recordings.count + 1)"
    }
}

#Preview {
    ContentView()
}
