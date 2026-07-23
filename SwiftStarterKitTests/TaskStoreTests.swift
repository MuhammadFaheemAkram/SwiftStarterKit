//
//  TaskStoreTests.swift
//  SwiftStarterKitTests
//
//  Created by BitFuse on 24/07/2026.
//

import Testing
import Foundation
@testable import SwiftStarterKit

/// Exercises the SwiftData-backed store against an in-memory `ModelContainer`, so tests
/// are fast and never touch the on-disk database.
@MainActor
struct TaskStoreTests {

    private func makeStore() -> TaskStore {
        TaskStore(modelContainer: ModelContainerFactory.inMemory())
    }

    @Test func addPersistsTask() throws {
        let store = makeStore()
        let task = TaskItem.new(title: "Buy milk")

        try store.add(task)

        #expect(store.count() == 1)
        #expect(store.fetch(id: task.id)?.title == "Buy milk")
    }

    @Test func updateChangesFields() throws {
        let store = makeStore()
        var task = TaskItem.new(title: "Draft")
        try store.add(task)

        task.title = "Final"
        task.isCompleted = true
        try store.update(task)

        let fetched = store.fetch(id: task.id)
        #expect(fetched?.title == "Final")
        #expect(fetched?.isCompleted == true)
    }

    @Test func updateMissingTaskThrows() {
        let store = makeStore()
        #expect(throws: AppError.self) {
            try store.update(TaskItem.new(title: "Ghost"))
        }
    }

    @Test func deleteRemovesTask() throws {
        let store = makeStore()
        let task = TaskItem.new(title: "Temp")
        try store.add(task)

        try store.delete(id: task.id)

        #expect(store.count() == 0)
        #expect(store.fetch(id: task.id) == nil)
    }

    @Test func replaceAllSwapsContents() throws {
        let store = makeStore()
        try store.add(.new(title: "Old 1"))
        try store.add(.new(title: "Old 2"))

        try store.replaceAll(with: [.new(title: "New 1")])

        #expect(store.count() == 1)
    }

    @Test func observeEmitsInitialSnapshotThenUpdates() async throws {
        let store = makeStore()
        var iterator = store.observe().makeAsyncIterator()

        let initial = await iterator.next()
        #expect(initial?.isEmpty == true)

        try store.add(.new(title: "A"))
        #expect(await iterator.next()?.count == 1)

        try store.add(.new(title: "B"))
        #expect(await iterator.next()?.count == 2)
    }
}
