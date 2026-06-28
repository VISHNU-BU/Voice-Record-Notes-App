//
//  Recording.swift
//  BuyMeACoffee_Assessment
//
//  Created by VISHNU MANGALASHERY on 27/06/26.
//

import Foundation


struct Recording: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    let fileName: String
    let createdAt: Date
    let duration: TimeInterval
    let samples: [Float]

    init(id: UUID = UUID(),
         title: String,
         fileName: String,
         createdAt: Date = .now,
         duration: TimeInterval,
         samples: [Float]) {
        self.id = id
        self.title = title
        self.fileName = fileName
        self.createdAt = createdAt
        self.duration = duration
        self.samples = samples
    }

    var url: URL {
        Self.documentsDirectory.appendingPathComponent(fileName)
    }

    static var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}
