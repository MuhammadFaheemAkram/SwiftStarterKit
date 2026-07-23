//
//  TaskRepository.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation

/// Domain-owned contract for task data. The domain and features depend only on this
/// protocol, never on SwiftData or the network, so the data source can be swapped or
/// faked. Reads are observed as a stream (single source of truth); writes are async.
protocol TaskRepository: Sendable {
    /// A live stream of the full task list; emits the current snapshot immediately and
    /// again after every change.
    func observeTasks() -> AsyncStream<[TaskItem]>

    /// Populate the store from the service on first launch (no-op if already populated).
    func seedIfNeeded() async throws

    func task(id: UUID) async -> TaskItem?
    func add(_ task: TaskItem) async throws
    func update(_ task: TaskItem) async throws
    func delete(id: UUID) async throws

    /// Re-fetch from the service and replace the store's contents.
    func resetDemoData() async throws
}
