//
//  Waveform.swift
//  BuyMeACoffee_Assessment
//
//  Created by VISHNU MANGALASHERY on 27/06/26.
//

import Foundation

enum Waveform {
    
    static func resample(_ samples: [Float], to count: Int) -> [Float] {
        guard count > 0 else { return [] }
        guard samples.count > count else {
            return samples + Array(repeating: 0, count: count - samples.count)
        }
        let bucketSize = Double(samples.count) / Double(count)
        return (0..<count).map { index in
            let start = Int(Double(index) * bucketSize)
            let end = min(samples.count, Int(Double(index + 1) * bucketSize))
            let slice = samples[start..<max(start + 1, end)]
            return slice.reduce(0, +) / Float(slice.count)
        }
    }
}
