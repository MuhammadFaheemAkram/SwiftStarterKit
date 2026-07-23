//
//  Router.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Observation

/// Owns the navigation path for a single `NavigationStack`. Views express navigation as
/// intents (`push`/`pop`) rather than mutating the stack inline, which keeps the view
/// body declarative and makes navigation logic unit-testable.
@MainActor
@Observable
final class Router {
    /// The pushed destinations. Bind this to `NavigationStack(path:)`.
    var path: [Route] = []

    func push(_ route: Route) {
        path.append(route)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() {
        path.removeAll()
    }
}
