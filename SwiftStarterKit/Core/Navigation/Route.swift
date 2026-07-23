//
//  Route.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation

/// Type-safe navigation destinations pushed onto a `NavigationStack`. Using an enum
/// (instead of stringly-typed routes) lets the compiler guarantee that every
/// destination is handled in `navigationDestination(for:)`.
///
/// The sample Tasks feature only pushes `taskDetail`; create/edit are presented as a
/// sheet (wired in Phase 4). Add new destinations here as the app grows.
enum Route: Hashable, Sendable {
    case taskDetail(id: UUID)
}
