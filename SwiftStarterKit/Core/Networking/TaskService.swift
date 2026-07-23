//
//  TaskService.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation

/// The remote data source contract. Defined as a `Sendable` protocol so the app depends
/// on the abstraction, not a concrete network client. A real `URLSession`-based
/// implementation can replace `FakeTaskService` with no change to callers.
protocol TaskService: Sendable {
    func fetchTasks() async throws -> [TaskDTO]
}
