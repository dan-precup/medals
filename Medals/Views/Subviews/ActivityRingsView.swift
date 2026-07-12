//
//  ActivityRingsView.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-12.
//

import SwiftUI

/// Nested concentric activity rings, one per entry in ``viewData``.
struct ActivityRingsView: View {

    /// Ring entries, rendered outermost first.
    let viewData: [ActivityRing.ViewData]
    private struct Constants {
        static let maxWidth: CGFloat = 250
        static let frameDelta: CGFloat = 45
    }

    var body: some View {
        ZStack {
            ForEach(viewData.enumerated(), id: \.offset) { index, item in
                ActivityRing(viewData: item).frame(
                    width: Constants.maxWidth - Constants.frameDelta * CGFloat(index),
                    height: Constants.maxWidth - Constants.frameDelta * CGFloat(index)
                )
            }
        }
    }
}
