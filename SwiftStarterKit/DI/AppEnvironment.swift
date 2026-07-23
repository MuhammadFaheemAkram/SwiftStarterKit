//
//  AppEnvironment.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Observation

/// Composition root — the single place that constructs and wires the app's dependencies
/// (services, repositories, stores) and hands each feature the collaborators it needs.
/// Features receive it through the SwiftUI environment and use it to build their view
/// models, so no view has to know how a dependency is created.
///
/// Phase 1 establishes the shape and injection. Later phases add the SwiftData
/// `ModelContainer`, the fake/real services, the repositories, and per-feature
/// view-model factories. Because everything is created here, swapping a fake service
/// for a real one is a one-line change in `live()`.
@Observable
final class AppEnvironment {

    private init() {}

    /// The composition used by the running app.
    static func live() -> AppEnvironment {
        AppEnvironment()
    }

    /// A lightweight composition for SwiftUI previews and tests (fakes / in-memory data).
    static func preview() -> AppEnvironment {
        AppEnvironment()
    }
}
