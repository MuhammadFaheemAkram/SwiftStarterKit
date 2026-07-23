//
//  TaskStore.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation
import SwiftData

/// The single source of truth for tasks, backed by SwiftData. It performs CRUD on the
/// container's main context and broadcasts the full task list to observers via
/// `AsyncStream` after every mutation, so the UI can react to changes without knowing
/// SwiftData exists.
///
/// It is `@MainActor` (and therefore `Sendable`): SwiftData's `ModelContext` and its
/// `@Model` objects are not `Sendable` and must be used on a single actor. For this
/// template's small data set the main actor is the simplest correct choice; a
/// high-volume app would move writes to a background `@ModelActor` context.
@MainActor
final class TaskStore {
    private let modelContainer: ModelContainer
    private var observers: [UUID: AsyncStream<[TaskItem]>.Continuation] = [:]

    private var context: ModelContext { modelContainer.mainContext }

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
    }

    // MARK: - Observation

    /// Register an externally-created continuation (used by the repository, which must
    /// return the stream synchronously from a non-isolated context).
    func register(_ continuation: AsyncStream<[TaskItem]>.Continuation) {
        let id = UUID()
        observers[id] = continuation
        continuation.yield(currentTasks())
        continuation.onTermination = { [weak self] _ in
            Task { @MainActor in self?.observers[id] = nil }
        }
    }

    /// Convenience for callers already on the main actor (tests, previews).
    func observe() -> AsyncStream<[TaskItem]> {
        let (stream, continuation) = AsyncStream.makeStream(of: [TaskItem].self)
        register(continuation)
        return stream
    }

    // MARK: - Reads

    func count() -> Int {
        (try? context.fetchCount(FetchDescriptor<TaskEntity>())) ?? 0
    }

    func fetch(id: UUID) -> TaskItem? {
        entity(id: id)?.toDomain()
    }

    // MARK: - Writes

    func add(_ task: TaskItem) throws {
        context.insert(TaskEntity.make(from: task))
        try save()
    }

    func update(_ task: TaskItem) throws {
        guard let entity = entity(id: task.id) else { throw AppError.notFound }
        entity.apply(task)
        try save()
    }

    func delete(id: UUID) throws {
        guard let entity = entity(id: id) else { return }
        context.delete(entity)
        try save()
    }

    /// Replace the entire store — used to seed and to reset demo data.
    func replaceAll(with tasks: [TaskItem]) throws {
        try context.delete(model: TaskEntity.self)
        for task in tasks {
            context.insert(TaskEntity.make(from: task))
        }
        try save()
    }

    // MARK: - Private

    private func save() throws {
        do {
            try context.save()
        } catch {
            throw AppError.persistence(String(describing: error))
        }
        broadcast()
    }

    private func broadcast() {
        let snapshot = currentTasks()
        for continuation in observers.values {
            continuation.yield(snapshot)
        }
    }

    private func currentTasks() -> [TaskItem] {
        let descriptor = FetchDescriptor<TaskEntity>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        let entities = (try? context.fetch(descriptor)) ?? []
        return entities.map { $0.toDomain() }
    }

    private func entity(id: UUID) -> TaskEntity? {
        var descriptor = FetchDescriptor<TaskEntity>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        return try? context.fetch(descriptor).first
    }
}
