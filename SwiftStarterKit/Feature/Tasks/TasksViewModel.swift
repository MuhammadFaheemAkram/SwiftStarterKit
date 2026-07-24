//
//  TasksViewModel.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation
import Observation
import os

/// Drives the Tasks list. It seeds the store on first launch, then observes it for the
/// lifetime of the screen so the UI always reflects the single source of truth. It
/// exposes read-only `state` and receives user intents as methods; all business calls go
/// through use cases, never directly to a repository or SwiftData.
@MainActor
@Observable
final class TasksViewModel {
    private(set) var state: TasksState = .loading

    // Raw inputs used to derive `state`.
    private var tasks: [TaskItem] = []
    private var hasLoadedSnapshot = false
    private var isSeeding = false
    private var seedErrorMessage: String?

    private let observeTasks: ObserveTasksUseCase
    private let seedTasks: SeedTasksUseCase
    private let deleteTask: DeleteTaskUseCase
    private let updateTask: UpdateTaskUseCase

    init(
        observeTasks: ObserveTasksUseCase,
        seedTasks: SeedTasksUseCase,
        deleteTask: DeleteTaskUseCase,
        updateTask: UpdateTaskUseCase
    ) {
        self.observeTasks = observeTasks
        self.seedTasks = seedTasks
        self.deleteTask = deleteTask
        self.updateTask = updateTask
    }

    /// Called from `.task`: seed on first launch, then observe until the view disappears
    /// (at which point the surrounding task is cancelled and the stream finishes).
    func start() async {
        await performSeed()
        for await current in observeTasks() {
            tasks = current
            hasLoadedSnapshot = true
            render()
        }
    }

    /// Pull-to-refresh. With the fake service this re-pulls seed data only when the store
    /// is empty; a real app would reconcile remote changes here.
    func refresh() async {
        await performSeed()
    }

    func toggleCompletion(_ task: TaskItem) async {
        var updated = task
        updated.isCompleted.toggle()
        updated.updatedAt = Date()
        do {
            try await updateTask(updated)
        } catch {
            AppLog.ui.error("Failed to toggle task: \(String(describing: error))")
        }
    }

    func delete(_ task: TaskItem) async {
        do {
            try await deleteTask(id: task.id)
        } catch {
            AppLog.ui.error("Failed to delete task: \(String(describing: error))")
        }
    }

    // MARK: - Private

    private func performSeed() async {
        isSeeding = true
        seedErrorMessage = nil
        render()
        do {
            try await seedTasks()
        } catch {
            seedErrorMessage = (error as? AppError)?.userMessage ?? "Unable to load tasks."
        }
        isSeeding = false
        render()
    }

    /// Single place that maps the raw inputs to a `TasksState`. Order matters: a seed
    /// error only "wins" while there's nothing to show, so a transient failure never
    /// hides tasks that are already on screen.
    private func render() {
        if let seedErrorMessage, tasks.isEmpty {
            state = .error(seedErrorMessage)
        } else if !tasks.isEmpty {
            state = .loaded(tasks)
        } else if isSeeding || !hasLoadedSnapshot {
            state = .loading
        } else {
            state = .empty
        }
    }
}
