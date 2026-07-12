//
//  MedalsApp.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-10.
//

import SwiftUI

/// App entry point.
@main
struct MedalsApp: App {
    /// Shared service registry injected into the environment.
    @State private var serviceRegistry = ServiceRegistry.start()
    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(serviceRegistry)
        }
    }
}
