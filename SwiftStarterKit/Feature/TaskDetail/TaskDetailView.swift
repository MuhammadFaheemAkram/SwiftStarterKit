//
//  TaskDetailView.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import SwiftUI

/// Read-only detail for a single task with Edit (reuses the create/edit form) and a
/// confirmed Delete. Pushed into the Tasks navigation stack via `Route.taskDetail`.
struct TaskDetailView: View {
    @Environment(AppEnvironment.self) private var environment
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: TaskDetailViewModel
    @State private var isEditing = false
    @State private var isConfirmingDelete = false

    init(viewModel: TaskDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .loading:
                LoadingView()
            case .notFound:
                EmptyStateView(
                    systemImage: "questionmark.folder",
                    title: "Task Not Found",
                    message: "This task no longer exists."
                )
            case .loaded(let task):
                detail(task)
            }
        }
        .navigationTitle("Task")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if viewModel.currentTask != nil {
                ToolbarItem(placement: .primaryAction) {
                    Button("Edit") { isEditing = true }
                }
            }
        }
        .sheet(isPresented: $isEditing) {
            if let task = viewModel.currentTask {
                CreateTaskView(viewModel: environment.makeCreateTaskViewModel(editing: task))
            }
        }
        .task { await viewModel.start() }
    }

    private func detail(_ task: TaskItem) -> some View {
        List {
            Section {
                Text(task.title)
                    .font(Theme.Typography.title)
                if !task.notes.isEmpty {
                    Text(task.notes)
                        .font(Theme.Typography.body)
                        .foregroundStyle(Theme.Colors.secondaryText)
                }
            }

            Section("Details") {
                LabeledContent("Status") {
                    Label(
                        task.isCompleted ? "Completed" : "Open",
                        systemImage: task.isCompleted ? "checkmark.circle.fill" : "circle"
                    )
                    .foregroundStyle(task.isCompleted ? Theme.Colors.accent : Theme.Colors.secondaryText)
                }
                if let dueDate = task.dueDate {
                    LabeledContent("Due", value: dueDate.formatted(date: .abbreviated, time: .omitted))
                }
                LabeledContent("Created", value: task.createdAt.formatted(date: .abbreviated, time: .shortened))
                LabeledContent("Updated", value: task.updatedAt.formatted(date: .abbreviated, time: .shortened))
            }

            Section {
                Button(role: .destructive) {
                    isConfirmingDelete = true
                } label: {
                    Label("Delete Task", systemImage: "trash")
                }
            }
        }
        .destructiveConfirmation(
            "Delete this task?",
            isPresented: $isConfirmingDelete,
            confirmLabel: "Delete",
            message: "This can't be undone."
        ) {
            Task {
                await viewModel.delete()
                dismiss()
            }
        }
    }
}

#Preview {
    let environment = AppEnvironment.preview()
    return NavigationStack {
        TaskDetailView(viewModel: environment.makeTaskDetailViewModel(taskID: UUID()))
    }
    .environment(environment)
}
