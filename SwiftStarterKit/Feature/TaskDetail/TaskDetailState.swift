//
//  TaskDetailState.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation

/// The states the Task Detail screen can be in. `notFound` covers a task that was
/// deleted (here or from the list) while the screen is open.
enum TaskDetailState: Equatable {
    case loading
    case loaded(TaskItem)
    case notFound
}
