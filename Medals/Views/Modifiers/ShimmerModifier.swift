//
//  ShimmerModifier.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-12.
//

import Foundation
import SwiftUI

/// A view modifier that overlays a sweeping highlight to signal loading.
struct ShimmerModifier: ViewModifier {
    private struct Constants {

    }
    @State private var phase: CGFloat = -1
    /// Whether the shimmer animation is running.
    let isActive: Bool
    func body(content: Content) -> some View {
        content.overlay {
            if isActive {
                GeometryReader { proxy in
                    Rectangle()
                        .fill(LinearGradient(colors: [.clear, .white.opacity(0.2), .clear], startPoint: .leading, endPoint: .trailing))
                        .frame(width: proxy.size.width / 2, height: proxy.size.height * 2)
                        .offset(x: proxy.size.width * phase, y: -proxy.size.height/2)
                        .rotationEffect(.degrees(10))
                }
                .mask(content)
                .allowsHitTesting(false)
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 1.4)
                .repeatForever(autoreverses: false)) {
                    phase = 1
                }
        }
        
    }
    
}

extension View {
    /// Adds a shimmer highlight over the view.
    /// - Parameter isActive: Whether the shimmer animation is running.
    /// - Returns: The modified view.
    func shimmer(isActive: Bool) -> some View { modifier(ShimmerModifier(isActive: isActive)) }
}

#Preview {
    VStack {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color.red)
            .frame(width: 100, height: 50)
            .shimmer(isActive: true)
        
        Circle().fill(Color.blue)
            .frame(width: 100)
            .shimmer(isActive: true)
        
        RoundedRectangle(cornerRadius: 8)
            .fill(Color.green)
            .frame(width: 300, height: 300)
            .shimmer(isActive: true)
        
        Loadable(isLoading: true) {
            VStack {
                
            }
        }
    }
}
