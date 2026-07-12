//
//  Loadable.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-12.
//

import SwiftUI

/// Renders a shimmering placeholder while loading and swaps to `content` when done.
/// This is especially usefull when dealing with empty containers
struct Loadable<Content: View>: View {
    private let minHeight: CGFloat = 150
    private let animationDuration: TimeInterval = 0.2

    /// Whether to show the placeholder.
    let isLoading: Bool
    /// The real content to show once loading finishes.
    @ViewBuilder var content: () -> Content
 
     var body: some View {
         Group {
             if isLoading {
                 RoundedRectangle(cornerRadius: .radiusLarge)
                     .fill(Color.headerBackground)
                     .frame(minHeight: minHeight)
                     .padding()
                     .shimmer(isActive: true)
             } else {
                 content()
             }
         }
         .animation(.easeOut(duration: animationDuration), value: isLoading)
     }
 }
