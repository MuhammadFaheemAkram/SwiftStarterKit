//
//  TasksView.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import SwiftUI

/// Placeholder for the Tasks feature. The list, view model, and state are implemented in
/// Phase 3. The navigation scaffolding — a `NavigationStack` driven by `Router` plus a
/// type-safe `navigationDestination` — is wired here now so the pattern is visible from
/// the start.
struct TasksView: View {
    @State private var router = Router()

    var body: some View {
        NavigationStack(path: $router.path) {
            EmptyStateView(
                systemImage: "checklist",
                title: "Tasks",
                message: "The Tasks list is implemented in a later phase."
            )
            .navigationTitle("Tasks")
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .taskDetail(let id):
                    Text(verbatim: "Task \(id)")
                }
            }
        }
    }
}

#Preview {
    TasksView()
        .environment(AppEnvironment.preview())
}
