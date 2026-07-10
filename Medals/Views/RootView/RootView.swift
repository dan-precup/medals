//
//  RootView.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-10.
//

import SwiftUI

struct RootView: View {
    @Environment(ServiceRegistry.self) var serviceRegistry
    @State private var coordinator = AppCoordinator()
    
    var body: some View {
        NavigationStack(path: $coordinator.path) {
            HomeView()
                .environment(coordinator)
                .navigationDestination(for: Route.self, destination: { route in
                    navigateTo(route)
                })
                .sheet(item: $coordinator.sheet, content: { route in
                    navigateTo(route)
                })
                .fullScreenCover(item: $coordinator.sheet, content: { route in
                    navigateTo(route)
                })
                .navigationTitle("Home")
        }
    }
    
    @ViewBuilder
    private func navigateTo(_ route: Route) -> some View {
        switch route {
        case .medalsGridView:
            MedalsGridView(viewModel: MedalsGridViewModel(medalsService: serviceRegistry.medalsService))
        }
    }
}

#Preview {
    RootView()
}
