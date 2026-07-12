//
//  HomeViewHeader.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-12.
//

import SwiftUI

/// Section header with a bold title and a secondary subtitle.
struct HomeViewHeader: View {
    /// Section title.
    let title: String
    /// Section subtitle.
    let subtitle: String
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .foregroundStyle(Color(uiColor: .label))
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(subtitle)
                .foregroundStyle(Color(uiColor: .secondaryLabel))
                .font(.footnote)
        }
        
    }
}

#Preview {
    HomeViewHeader(title: "Some tile", subtitle: "Some subtitle")
}
