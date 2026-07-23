//
//  ModelContainerFactory.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation
import SwiftData

/// Builds the SwiftData `ModelContainer`. `live()` persists to disk; `inMemory()` backs
/// a container with an ephemeral store for SwiftUI previews and unit tests, so tests
/// never touch the on-disk database.
enum ModelContainerFactory {
    /// The schema shared by every container. Add new `@Model` types here.
    static let schema = Schema([TaskEntity.self])

    static func live() -> ModelContainer {
        make(inMemory: false)
    }

    static func inMemory() -> ModelContainer {
        make(inMemory: true)
    }

    private static func make(inMemory: Bool) -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            // A failure here means the schema/store is misconfigured — unrecoverable at
            // launch, so fail fast with a clear message rather than limping along.
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }
}
