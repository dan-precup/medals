//
//  ActivityRing.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-12.
//

import SwiftUI

/// A single circular progress ring.
struct ActivityRing: View {
    /// Rendering data for an ``ActivityRing``.
    struct ViewData {
        /// Stroke width of the ring.
        let lineWidth: CGFloat
        /// Progress in `0...1`.
        let value: CGFloat
        /// Ring color.
        let color: Color
    }
    /// Ring rendering data.
    let viewData: ViewData
    @State private var progress: CGFloat = 0

    var body: some View {
        ZStack {
            Circle()
                .stroke(viewData.color.opacity(0.3), lineWidth: viewData.lineWidth)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(viewData.color,
                        style: StrokeStyle(lineWidth: viewData.lineWidth, lineCap: .round)

                ).rotationEffect(.degrees(-90))
                .animation(.easeOut, value: progress)

                .onAppear {
                    progress = viewData.value
                }
                .onChange(of: viewData.value) { _, newValue in
                    progress = newValue
                }
        }
    }
}

#Preview {
    ActivityRing(viewData: ActivityRing.ViewData(lineWidth: 20, value: 0.5, color: .red))
}
