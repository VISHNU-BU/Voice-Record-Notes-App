//
//  LiveWaveformView.swift
//  BuyMeACoffee_Assessment
//
//  Created by VISHNU MANGALASHERY on 27/06/26.
//

import SwiftUI


struct LiveWaveformView: View {
    let samples: [Float]
    var color: Color = Theme.accent
    var barWidth: CGFloat = 3
    var spacing: CGFloat = 2

    var body: some View {
        Canvas { context, size in
            guard size.width > 0, size.height > 0 else { return }
            let step = barWidth + spacing
            let visibleCount = max(1, Int(size.width / step))
            let visible = Array(samples.suffix(visibleCount))
            let midY = size.height / 2

            for (index, value) in visible.enumerated() {
                let x = size.width - CGFloat(visible.count - index) * step
                let height = max(3, CGFloat(value) * size.height)
                let rect = CGRect(x: x, y: midY - height / 2, width: barWidth, height: height)
                context.fill(Path(roundedRect: rect, cornerRadius: barWidth / 2),
                             with: .color(color))
            }
        }
    }
}
