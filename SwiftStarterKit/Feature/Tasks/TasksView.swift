//
//  TasksView.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import SwiftUI

/// The Tasks list screen. It renders whichever `TasksState` the view model publishes and
/// forwards user intents (toggle, delete, refresh) back to it. The view model is built
/// from the environment's composition root and lives for the screen's lifetime.
struct TasksView: View {
    @Environment(AppEnvironment.self) private var environment
    @State private var viewModel: TasksViewModel?
    @State private var router = Router()

    var body: some View {
        NavigationStack(path: $router.path) {
            Group {
                if let viewModel {
                    content(for: viewModel)
                } else {
                    LoadingView()
                }
            }
            .navigationTitle("Tasks")
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .taskDetail:
                    EmptyStateView(
                        systemImage: "doc.text",
                        title: "Task Detail",
                        message: "The detail screen is implemented in Phase 4."
                    )
                    .navigationTitle("Detail")
                    .navigationBarTitleDisplayMode(.inline)
                }
            }
        }
        .task {
            let model = viewModel ?? environment.makeTasksViewModel()
            if viewModel == nil { viewModel = model }
            await model.start()
        }
    }

    @ViewBuilder
    private func content(for viewModel: TasksViewModel) -> some View {
        switch viewModel.state {
        case .loading:
            LoadingView()

        case .empty:
            taskList(tasks: [], viewModel: viewModel)
                .overlay {
                    EmptyStateView(
                        systemImage: "checklist",
                        title: "No Tasks Yet",
                        message: "Pull down to restore the sample tasks."
                    )
                }

        case .loaded(let tasks):
            taskList(tasks: tasks, viewModel: viewModel)

        case .error(let message):
            ErrorView(message: message) {
                Task { await viewModel.refresh() }
            }
        }
    }

    private func taskList(tasks: [TaskItem], viewModel: TasksViewModel) -> some View {
        List {
            ForEach(tasks) { task in
                NavigationLink(value: Route.taskDetail(id: task.id)) {
                    TaskRow(task: task) {
                        Task { await viewModel.toggleCompletion(task) }
                    }
                }
                .swipeActions(edge: .trailing) {
                    Button(role: .destructive) {
                        Task { await viewModel.delete(task) }
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.plain)
        .refreshable {
            await viewModel.refresh()
        }
    }
}

#Preview {
    TasksView()
        .environment(AppEnvironment.preview())
}
