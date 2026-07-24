//
//  TaskDetailViewModelTests.swift
//  SwiftStarterKitTests
//
//  Created by BitFuse on 24/07/2026.
//

import Testing
import Foundation
@testable import SwiftStarterKit

/// Verifies the detail view model resolves a task by id from the observed store and
/// reports `.notFound` once it is deleted.
@MainActor
struct TaskDetailViewModelTests {

    private func makeContext() -> (store: TaskStore, repository: TaskRepositoryImpl) {
        let store = TaskStore(modelContainer: ModelContainerFactory.inMemory())
        let repository = TaskRepositoryImpl(service: StubTaskService.returning([]), store: store)
        return (store, repository)
    }

    private func makeViewModel(repository: TaskRepositoryImpl, taskID: UUID) -> TaskDetailViewModel {
        TaskDetailViewModel(
            taskID: taskID,
            observeTasks: ObserveTasksUseCase(repository: repository),
            deleteTask: DeleteTaskUseCase(repository: repository)
        )
    }

    @Test func loadsTaskByID() async throws {
        let (store, repository) = makeContext()
        let task = TaskItem.new(title: "Detail me")
        try store.add(task)

        let viewModel = makeViewModel(repository: repository, taskID: task.id)
        let run = Task { await viewModel.start() }
        try await waitUntil {
            if case .loaded(let loaded) = viewModel.state { return loaded.id == task.id }
            return false
        }
        run.cancel()
    }

    @Test func deleteRemovesTaskAndReportsNotFound() async throws {
        let (store, repository) = makeContext()
        let task = TaskItem.new(title: "Delete me")
        try store.add(task)

        let viewModel = makeViewModel(repository: repository, taskID: task.id)
        let run = Task { await viewModel.start() }
        try await waitUntil {
            if case .loaded = viewModel.state { return true }
            return false
        }

        await viewModel.delete()

        try await waitUntil { viewModel.state == .notFound }
        #expect(store.count() == 0)
        run.cancel()
    }
}
