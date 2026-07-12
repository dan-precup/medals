//
//  MedalView.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-10.
//

import SwiftUI

/// Cell that renders a medal image with title and subtitle.
struct MedalView: View {
    private struct Constants {
        static let imageHeight: CGFloat = 100
    }

    /// Medal data to render.
    let medal: MedalsGridItem
    var body: some View {
        VStack {
            Image(medal.imageName)
                .resizable()
                .scaledToFit()
                .frame(maxHeight: Constants.imageHeight)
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
    HStack(spacing: .spacingXLarge) {
        MedalView(medal: MedalsGridItem(imageName: "longest_run", title: "Longest Run", subtitle: "12:12:12", reducedOpacity: false))
        MedalView(medal: MedalsGridItem(imageName: "hakone_ekiden", title: "Longest Run", subtitle: "12:12:12", reducedOpacity: true))
        MedalView(medal: MedalsGridItem(imageName: "fastest_marathon", title: "Longest Run", subtitle: "12:12:12", reducedOpacity: true))
    }
}
