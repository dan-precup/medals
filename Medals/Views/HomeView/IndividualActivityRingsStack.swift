//
//  IndividualActivityRingsStack.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-12.
//

import SwiftUI

/// A horizontal row of small activity rings with matching label, value and goal text.
struct IndividualActivityRingsStack: View {
    struct Constants {
        static let horizontalSpacing: CGFloat = .spacingXLarge
        static let ringMaxWidth: CGFloat = 30
    }

    /// View data for one ring entry in the stack.
    struct ViewData: Identifiable {
        var id: String { label + value + goal }
        /// View data for the small ring.
        let ringViewData: ActivityRing.ViewData
        /// Metric label (e.g. `"Calories"`).
        let label: String
        /// Current value text.
        let value: String
        /// Goal text.
        let goal: String
    }

    /// Ring entries to render.
    let viewData: [ViewData]
    
    var body: some View {
        
        HStack(spacing: Constants.horizontalSpacing) {
            
            ForEach(viewData) { ringData in
                HStack {
                    ActivityRing(viewData: ringData.ringViewData
                    ).frame(maxWidth: Constants.ringMaxWidth)
                    VStack(alignment: .leading) {
                      
                        Text(ringData.label).font(.footnote).fontWeight(.semibold)
                        Text(ringData.value + " / " + ringData.goal)
                            .foregroundStyle(.secondary)
                            .font(.caption)
                    }
                }
            }
           
        }
    }
}
