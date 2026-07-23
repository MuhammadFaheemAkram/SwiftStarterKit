//
//  FakeTaskService.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation

/// Fake `TaskService` backed by bundled JSON with simulated network latency. This lets
/// the whole app run offline and be developed/tested before a real backend exists.
///
/// Flip `shouldThrowError` to `true` to exercise error states end to end. The type is
/// structured so a real async `URLSession` implementation is a drop-in replacement.
final class FakeTaskService: TaskService {
    private let shouldThrowError: Bool

    init(shouldThrowError: Bool = false) {
        self.shouldThrowError = shouldThrowError
    }

    func fetchTasks() async throws -> [TaskDTO] {
        try await Task.sleep(for: .milliseconds(600))
        if shouldThrowError { throw AppError.network }
        return try BundleJSON.decode([TaskDTO].self, from: "seed_tasks")
    }
}
