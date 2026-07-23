//
//  TaskRepositoryImpl.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation

/// Concrete `TaskRepository` that wires the remote `TaskService` to the local
/// `TaskStore`. Reads always come from the store (single source of truth); the service
/// only feeds it (seeding / reset). Swapping the fake service for a real one happens
/// here — nothing above this layer changes.
final class TaskRepositoryImpl: TaskRepository {
    private let service: any TaskService
    private let store: TaskStore

    init(service: any TaskService, store: TaskStore) {
        self.service = service
        self.store = store
    }

    func observeTasks() -> AsyncStream<[TaskItem]> {
        // The protocol requirement is synchronous and non-isolated, but the store is on
        // the main actor. Return the stream immediately and register on the main actor.
        let store = self.store
        return AsyncStream { continuation in
            Task { @MainActor in
                store.register(continuation)
            }
        }
    }

    func seedIfNeeded() async throws {
        guard await store.count() == 0 else { return }
        try await loadRemoteIntoStore()
    }

    func task(id: UUID) async -> TaskItem? {
        await store.fetch(id: id)
    }

    func add(_ task: TaskItem) async throws {
        try await store.add(task)
    }

    func update(_ task: TaskItem) async throws {
        try await store.update(task)
    }

    func delete(id: UUID) async throws {
        try await store.delete(id: id)
    }

    func resetDemoData() async throws {
        try await loadRemoteIntoStore()
    }

    private func loadRemoteIntoStore() async throws {
        let dtos = try await service.fetchTasks()
        let items = dtos.map { $0.toDomain() }
        try await store.replaceAll(with: items)
    }
}
