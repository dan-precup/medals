//
//  MedalsGridViewSectionTitle.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-10.
//

import SwiftUI

/// Sticky section header used inside the medal grid.
struct MedalsGridViewSectionTitle: View {
    /// Leading section title.
    let title: String
    /// Optional trailing text, typically a count.
    let subtitle: String?
    var body: some View {
        HStack(alignment: .top) {
            Text(title).font(.footnote).bold()
                .foregroundStyle(Color.headerTextSecondary)
            Spacer()
            if let subtitle {
                Text(subtitle)
                    .foregroundStyle(Color.headerTextTertiary)
            }
        }
        .padding(.spacingSmall)
        .background(Color.headerBackground)
        .font(.footnote).bold()
    }
}
