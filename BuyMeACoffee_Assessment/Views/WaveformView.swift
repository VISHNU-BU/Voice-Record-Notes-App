//
//  WaveformView.swift
//  BuyMeACoffee_Assessment
//
//  Created by VISHNU MANGALASHERY on 27/06/26.
//

import SwiftUI

struct WaveformView: View {
    let samples: [Float]
    var progress: Double = 0
    var activeColor: Color = Theme.waveformActive
    var inactiveColor: Color = Theme.waveformInactive
    var barWidth: CGFloat = 3
    var spacing: CGFloat = 2

    var body: some View {
        Canvas { context, size in
            guard size.width > 0, size.height > 0 else { return }
            let step = barWidth + spacing
            let barCount = max(1, Int(size.width / step))
            let bars = Waveform.resample(samples, to: barCount)
            let midY = size.height / 2
            let progressX = size.width * progress

            for (index, value) in bars.enumerated() {
                let x = CGFloat(index) * step
                let height = max(2, CGFloat(value) * size.height)
                let rect = CGRect(x: x, y: midY - height / 2, width: barWidth, height: height)
                let path = Path(roundedRect: rect, cornerRadius: barWidth / 2)
                context.fill(path, with: .color(x <= progressX ? activeColor : inactiveColor))
            }
        }
    }
}
