//
//  RecordingStore.swift
//  BuyMeACoffee_Assessment
//
//  Created by VISHNU MANGALASHERY on 27/06/26.
//

import Foundation
import Combine
import SwiftUI

@MainActor
final class RecordingStore: ObservableObject {
    @Published private(set) var recordings: [Recording] = []

    private let metadataURL: URL

    init() {
        metadataURL = Recording.documentsDirectory.appendingPathComponent("recordings.json")
        load()
    }

    func add(title: String, result: AudioRecorder.Result) {
        let recording = Recording(
            title: title,
            fileName: result.url.lastPathComponent,
            duration: result.duration,
            samples: result.samples
        )
        recordings.insert(recording, at: 0)
        persist()
    }

    func rename(_ recording: Recording, to newTitle: String) {
        guard let index = recordings.firstIndex(where: { $0.id == recording.id }) else { return }
        let trimmed = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        recordings[index].title = trimmed
        persist()
    }

    func delete(_ recording: Recording) {
        try? FileManager.default.removeItem(at: recording.url)
        recordings.removeAll { $0.id == recording.id }
        persist()
    }

    func delete(at offsets: IndexSet) {
        offsets.map { recordings[$0] }.forEach { try? FileManager.default.removeItem(at: $0.url) }
        recordings.remove(atOffsets: offsets)
        persist()
    }

    private func load() {
        guard let data = try? Data(contentsOf: metadataURL) else { return }
        do {
            let decoded = try JSONDecoder().decode([Recording].self, from: data)
            recordings = decoded
                .filter { FileManager.default.fileExists(atPath: $0.url.path) }
                .sorted { $0.createdAt > $1.createdAt }
        } catch {
            print("RecordingStore load failed: \(error)")
        }
    }

    private func persist() {
        do {
            let data = try JSONEncoder().encode(recordings)
            try data.write(to: metadataURL, options: .atomic)
        } catch {
            print("RecordingStore save failed: \(error)")
        }
    }
}
