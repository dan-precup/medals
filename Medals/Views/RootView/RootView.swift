//
//  RootView.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-10.
//

import SwiftUI

/// Root of the app's view hierarchy, owning the navigation coordinator.
struct RootView: View {
    @Environment(ServiceRegistry.self) var serviceRegistry
    @State private var coordinator = AppCoordinator()
    /// Currently surfaced error message, if any.
    @State var errorMessage: String?
    var body: some View {
        NavigationStack(path: $coordinator.path) {
            HomeView(viewModel: HomeViewModel(healthkitService: serviceRegistry.healthKitService,
                                              medalsService: serviceRegistry.medalsService))
                .environment(coordinator)
                .navigationDestination(for: Route.self, destination: { route in
                    navigateTo(route)
                })
        }
    }
    
    /// Resolves a ``Route`` into the destination view.
    /// - Parameter route: The route to render.
    /// - Returns: The view for the route.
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
