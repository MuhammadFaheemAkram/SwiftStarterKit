//
//  TasksViewModelTests.swift
//  SwiftStarterKitTests
//
//  Created by BitFuse on 24/07/2026.
//

import Testing
import Foundation
@testable import SwiftStarterKit

/// View-model tests wiring the real repository + in-memory store to a stub service, so
/// they exercise the full seed→observe→state pipeline the screen depends on.
@MainActor
struct TasksViewModelTests {

    private func makeViewModel(service: any TaskService) -> TasksViewModel {
        let store = TaskStore(modelContainer: ModelContainerFactory.inMemory())
        let repository = TaskRepositoryImpl(service: service, store: store)
        return TasksViewModel(
            observeTasks: ObserveTasksUseCase(repository: repository),
            seedTasks: SeedTasksUseCase(repository: repository),
            deleteTask: DeleteTaskUseCase(repository: repository),
            updateTask: UpdateTaskUseCase(repository: repository)
        )
    }

    @Test func startTransitionsFromLoadingToLoaded() async throws {
        let viewModel = makeViewModel(
            service: StubTaskService.returning([.sample(title: "A"), .sample(title: "B")])
        )
        #expect(viewModel.state == .loading)

        let run = Task { await viewModel.start() }
        try await waitUntil {
            if case .loaded(let tasks) = viewModel.state { return tasks.count == 2 }
            return false
        }
        run.cancel()
    }

    @Test func startTransitionsFromLoadingToErrorWhenSeedFails() async throws {
        let viewModel = makeViewModel(service: StubTaskService.failing(.network))

        let run = Task { await viewModel.start() }
        try await waitUntil {
            if case .error = viewModel.state { return true }
            return false
        }
        run.cancel()
    }

    @Test func emptyServiceProducesEmptyState() async throws {
        let viewModel = makeViewModel(service: StubTaskService.returning([]))

        let run = Task { await viewModel.start() }
        try await waitUntil { viewModel.state == .empty }
        run.cancel()
    }

    @Test func toggleCompletionUpdatesTask() async throws {
        let viewModel = makeViewModel(
            service: StubTaskService.returning([.sample(title: "A", isCompleted: false)])
        )
        let run = Task { await viewModel.start() }
        try await waitUntil {
            if case .loaded = viewModel.state { return true }
            return false
        }

        guard case .loaded(let tasks) = viewModel.state, let first = tasks.first else {
            Issue.record("Expected a loaded state with one task")
            run.cancel()
            return
        }
        await viewModel.toggleCompletion(first)

        try await waitUntil {
            if case .loaded(let tasks) = viewModel.state { return tasks.first?.isCompleted == true }
            return false
        }
        run.cancel()
    }

    @Test func deleteRemovesTask() async throws {
        let viewModel = makeViewModel(
            service: StubTaskService.returning([.sample(title: "A"), .sample(title: "B")])
        )
        let run = Task { await viewModel.start() }
        try await waitUntil {
            if case .loaded(let tasks) = viewModel.state { return tasks.count == 2 }
            return false
        }

        guard case .loaded(let tasks) = viewModel.state, let first = tasks.first else {
            Issue.record("Expected a loaded state with two tasks")
            run.cancel()
            return
        }
        await viewModel.delete(first)

        try await waitUntil {
            if case .loaded(let tasks) = viewModel.state { return tasks.count == 1 }
            return false
        }
        run.cancel()
    }
}
