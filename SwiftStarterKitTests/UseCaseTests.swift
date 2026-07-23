//
//  UseCaseTests.swift
//  SwiftStarterKitTests
//
//  Created by BitFuse on 24/07/2026.
//

import Testing
import Foundation
@testable import SwiftStarterKit

/// Demonstrates testing use cases against a protocol-based fake repository — no
/// SwiftData, no network, just the business seam.
struct UseCaseTests {

    @Test func addTaskUseCaseForwardsToRepository() async throws {
        let fake = FakeTaskRepository()
        let addTask = AddTaskUseCase(repository: fake)

        try await addTask(TaskItem.new(title: "Via use case"))

        let added = await fake.added
        #expect(added.count == 1)
        #expect(added.first?.title == "Via use case")
    }

    @Test func deleteTaskUseCaseForwardsToRepository() async throws {
        let fake = FakeTaskRepository()
        let task = TaskItem.new(title: "To delete")
        try await AddTaskUseCase(repository: fake)(task)

        try await DeleteTaskUseCase(repository: fake)(id: task.id)

        #expect(await fake.deleted == [task.id])
    }

    @Test func getTaskUseCaseReturnsStoredTask() async throws {
        let fake = FakeTaskRepository()
        let task = TaskItem.new(title: "Fetch me")
        try await AddTaskUseCase(repository: fake)(task)

        let fetched = await GetTaskUseCase(repository: fake)(id: task.id)
        #expect(fetched?.title == "Fetch me")
    }
}

/// In-memory fake conforming to the domain protocol. An `actor` gives it thread-safe
/// storage for free; `observeTasks()` is the one synchronous, non-isolated requirement,
/// so it returns a finished stream (the use case tests don't exercise observation).
private actor FakeTaskRepository: TaskRepository {
    private(set) var added: [TaskItem] = []
    private(set) var deleted: [UUID] = []
    private var storage: [UUID: TaskItem] = [:]

    nonisolated func observeTasks() -> AsyncStream<[TaskItem]> {
        AsyncStream { $0.finish() }
    }

    func seedIfNeeded() async throws {}

    func task(id: UUID) async -> TaskItem? { storage[id] }

    func add(_ task: TaskItem) async throws {
        added.append(task)
        storage[task.id] = task
    }

    func update(_ task: TaskItem) async throws {
        storage[task.id] = task
    }

    func delete(id: UUID) async throws {
        deleted.append(id)
        storage[id] = nil
    }

    func resetDemoData() async throws {}
}
