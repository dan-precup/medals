//
//  MedalView.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-10.
//

import SwiftUI

struct MedalView: View {
    let medal: MedalsGridItem
    var body: some View {
        VStack {
            Image(medal.imageName)
            VStack {
                Text(medal.title).font(.footnote)
                    .bold()
                Text(medal.subtitle).font(.caption)
            }
        }.padding(.horizontal)
            .opacity(medal.reducedOpacity ? 0.5 : 1)
    }
}


#Preview {
    VStack(spacing: .spacingXLarge) {
        MedalView(medal: MedalsGridItem(imageName: "longest_run", title: "Longest Run", subtitle: "12:12:12", reducedOpacity: false))
        MedalView(medal: MedalsGridItem(imageName: "longest_run", title: "Longest Run", subtitle: "12:12:12", reducedOpacity: true))
    }
}
