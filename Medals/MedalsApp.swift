//
//  MedalsApp.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-10.
//

import SwiftUI

@main
struct MedalsApp: App {
    @State private var serviceRegistry = ServiceRegistry.start()
    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(serviceRegistry)
        }
    }
}
