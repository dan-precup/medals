//
//  ServiceRegistry.swift
//  Medals
//
//  Created by Dan Precup on 2026-07-10.
//

import Foundation
import Observation

/// Container that owns the shared service instances used across the app.
@Observable
@MainActor
final class ServiceRegistry {
    /// Service that vends medals data.
    let medalsService: any MedalsService
    /// Service that reads HealthKit data.
    let healthKitService: any HealthkitService

    private init() {
        self.medalsService = MedalsServiceImpl()
        self.healthKitService = HealthkitServiceImpl()
    }

    /// Creates and returns a new registry with default service implementations.
    /// - Returns: A newly constructed ``ServiceRegistry``.
    static func start() -> ServiceRegistry {
        ServiceRegistry()
    }
}
