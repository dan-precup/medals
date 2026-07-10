//
//  ServiceRegistry.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-10.
//

import Foundation
import Observation

@Observable
@MainActor
final class ServiceRegistry {
    let medalsService: any MedalsService
    
    private init() {
        self.medalsService = MedalsServiceImpl()
    }
    
    static func start() -> ServiceRegistry {
        ServiceRegistry()
    }
}
