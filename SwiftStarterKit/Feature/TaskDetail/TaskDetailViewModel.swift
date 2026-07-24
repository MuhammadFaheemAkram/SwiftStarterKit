//
//  TaskDetailViewModel.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation
import Observation
import os

/// Drives the Task Detail screen. It observes the store and picks out the task by id, so
/// edits made in the edit sheet appear immediately and a deletion flips the screen to
/// `.notFound`. The task id arrives via the navigation route.
@MainActor
@Observable
final class TaskDetailViewModel {
    private(set) var state: TaskDetailState = .loading

    let taskID: UUID
    private let observeTasks: ObserveTasksUseCase
    private let deleteTask: DeleteTaskUseCase

    init(taskID: UUID, observeTasks: ObserveTasksUseCase, deleteTask: DeleteTaskUseCase) {
        self.taskID = taskID
        self.observeTasks = observeTasks
        self.deleteTask = deleteTask
    }

    /// The loaded task, if any — used to seed the edit sheet.
    var currentTask: TaskItem? {
        if case .loaded(let task) = state { return task }
        return nil
    }

    func start() async {
        for await tasks in observeTasks() {
            if let task = tasks.first(where: { $0.id == taskID }) {
                state = .loaded(task)
            } else {
                state = .notFound
            }
        }
    }

    func delete() async {
        do {
            try await deleteTask(id: taskID)
        } catch {
            AppLog.ui.error("Failed to delete task: \(String(describing: error))")
        }
    }
}
