//
//  AppCoordinator.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-10.
//

import Foundation
import SwiftUI

/// Routes to be navigated.
enum Route: String, Hashable, Identifiable {
    var id: String { rawValue }
    
    /// The medals grid view, navigates from the HomeView to MedalsGridView
    case medalsGridView
}

/// A generic AppCoordinator, but could be specialized on flows, like AuthenticationCoordinator
@Observable
@MainActor
final class AppCoordinator {
    
    /// Navigation path to be plugged into the NavigatinStack
    var path = NavigationPath()
    
    /// Navigate via push
    /// - Parameter route: Route to navigate to
    func push(_ route: Route) {
        path.append(route)
    }
}
