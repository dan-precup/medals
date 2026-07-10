//
//  ContentView.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-10.
//

import SwiftUI

struct HomeView: View {
    @Environment(AppCoordinator.self) var coordinator
    var body: some View {
        VStack {
            Button("Grid") {
                coordinator.push(.medalsGridView)
            }
        }
        .padding()
    }
}

#Preview {
    HomeView()
}
