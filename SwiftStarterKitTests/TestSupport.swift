//
//  TestSupport.swift
//  SwiftStarterKitTests
//
//  Created by BitFuse on 24/07/2026.
//

import Testing
import Foundation
@testable import SwiftStarterKit

/// A configurable `TaskService` stub for tests: it returns a fixed list or throws, with
/// no network delay, so view-model/repository tests stay fast and deterministic.
struct StubTaskService: TaskService {
    let result: Result<[TaskDTO], AppError>

    func fetchTasks() async throws -> [TaskDTO] {
        try result.get()
    }

    static func returning(_ dtos: [TaskDTO]) -> StubTaskService {
        StubTaskService(result: .success(dtos))
    }

    static func failing(_ error: AppError = .network) -> StubTaskService {
        StubTaskService(result: .failure(error))
    }
}

extension TaskDTO {
    /// Convenience factory for building sample DTOs in tests.
    static func sample(title: String, isCompleted: Bool = false) -> TaskDTO {
        let now = Date()
        return TaskDTO(
            id: UUID(),
            title: title,
            notes: "",
            dueDate: nil,
            isCompleted: isCompleted,
            createdAt: now,
            updatedAt: now
        )
    }
}

/// Polls `condition` on the main actor until it is true or the timeout elapses. Used to
/// assert on state that arrives asynchronously (e.g. via an observed `AsyncStream`).
@MainActor
func waitUntil(
    timeout: Duration = .seconds(2),
    _ condition: @MainActor () -> Bool
) async throws {
    let clock = ContinuousClock()
    let deadline = clock.now.advanced(by: timeout)
    while !condition() {
        try #require(clock.now < deadline, "Timed out waiting for condition")
        try await Task.sleep(for: .milliseconds(10))
    }
}
