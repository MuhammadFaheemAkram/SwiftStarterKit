//
//  TaskUseCases.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation

/// Use cases express one business action each. They keep view models thin and give a
/// single, testable seam per operation. Each is `callAsFunction`, so callers invoke them
/// like `try await addTask(task)`. They depend only on the repository protocol.

struct ObserveTasksUseCase: Sendable {
    private let repository: any TaskRepository
    init(repository: any TaskRepository) { self.repository = repository }
    func callAsFunction() -> AsyncStream<[TaskItem]> { repository.observeTasks() }
}

struct SeedTasksUseCase: Sendable {
    private let repository: any TaskRepository
    init(repository: any TaskRepository) { self.repository = repository }
    func callAsFunction() async throws { try await repository.seedIfNeeded() }
}

struct GetTaskUseCase: Sendable {
    private let repository: any TaskRepository
    init(repository: any TaskRepository) { self.repository = repository }
    func callAsFunction(id: UUID) async -> TaskItem? { await repository.task(id: id) }
}

struct AddTaskUseCase: Sendable {
    private let repository: any TaskRepository
    init(repository: any TaskRepository) { self.repository = repository }
    func callAsFunction(_ task: TaskItem) async throws { try await repository.add(task) }
}

struct UpdateTaskUseCase: Sendable {
    private let repository: any TaskRepository
    init(repository: any TaskRepository) { self.repository = repository }
    func callAsFunction(_ task: TaskItem) async throws { try await repository.update(task) }
}

struct DeleteTaskUseCase: Sendable {
    private let repository: any TaskRepository
    init(repository: any TaskRepository) { self.repository = repository }
    func callAsFunction(id: UUID) async throws { try await repository.delete(id: id) }
}

struct ResetDemoDataUseCase: Sendable {
    private let repository: any TaskRepository
    init(repository: any TaskRepository) { self.repository = repository }
    func callAsFunction() async throws { try await repository.resetDemoData() }
}
