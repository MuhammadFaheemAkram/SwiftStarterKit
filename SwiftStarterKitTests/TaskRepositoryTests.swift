//
//  TaskRepositoryTests.swift
//  SwiftStarterKitTests
//
//  Created by BitFuse on 24/07/2026.
//

import Testing
import Foundation
@testable import SwiftStarterKit

/// Exercises the repository wiring the fake service to an in-memory store: seeding,
/// idempotency, CRUD, and error propagation.
@MainActor
struct TaskRepositoryTests {

    private func makeRepo(service: any TaskService = FakeTaskService()) -> TaskRepositoryImpl {
        let store = TaskStore(modelContainer: ModelContainerFactory.inMemory())
        return TaskRepositoryImpl(service: service, store: store)
    }

    @Test func seedIfNeededPopulatesFromService() async throws {
        let repo = makeRepo()

        try await repo.seedIfNeeded()

        var iterator = repo.observeTasks().makeAsyncIterator()
        let tasks = await iterator.next()
        #expect(tasks?.count == 5)   // seed_tasks.json contains 5 tasks
    }

    @Test func seedIfNeededIsIdempotent() async throws {
        let repo = makeRepo()

        try await repo.seedIfNeeded()
        try await repo.seedIfNeeded()   // second call is a no-op

        let seededID = UUID(uuidString: "A1B2C3D4-0001-4A1B-8C2D-000000000001")!
        #expect(await repo.task(id: seededID) != nil)
    }

    @Test func addUpdateDeleteRoundTrip() async throws {
        let repo = makeRepo()
        let task = TaskItem.new(title: "Repo task")

        try await repo.add(task)
        #expect(await repo.task(id: task.id)?.title == "Repo task")

        var edited = task
        edited.title = "Edited"
        try await repo.update(edited)
        #expect(await repo.task(id: task.id)?.title == "Edited")

        try await repo.delete(id: task.id)
        #expect(await repo.task(id: task.id) == nil)
    }

    @Test func resetDemoDataReplacesContents() async throws {
        let repo = makeRepo()
        try await repo.add(.new(title: "Custom task"))

        try await repo.resetDemoData()

        var iterator = repo.observeTasks().makeAsyncIterator()
        let tasks = await iterator.next()
        #expect(tasks?.count == 5)   // custom task replaced by the 5 seeds
    }

    @Test func seedPropagatesServiceError() async {
        let repo = makeRepo(service: FakeTaskService(shouldThrowError: true))
        await #expect(throws: AppError.self) {
            try await repo.seedIfNeeded()
        }
    }
}
