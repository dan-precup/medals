//
//  MedalsGridViewSectionTitle.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-10.
//

import SwiftUI

struct MedalsGridViewSectionTitle: View {
    let title: String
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
