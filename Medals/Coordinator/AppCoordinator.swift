//
//  AppCoordinator.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-10.
//

import Foundation
import SwiftUI

enum Route: String, Hashable, Identifiable {
    var id: String { rawValue }
    case medalsGridView
}

enum PresentationStyle {
    case sheet, fullScreen
}

@Observable
@MainActor
final class AppCoordinator {
    var path = NavigationPath()
    var sheet: Route?
    var fullScreenPresentation: Route?
    
    func push(_ route: Route) {
        path.append(route)
    }
    
    func present(_ route: Route, presentationStyle: PresentationStyle) {
        switch presentationStyle {
        case .sheet:
            sheet = route
        case .fullScreen:
            fullScreenPresentation = route
        }
        
    }
}
