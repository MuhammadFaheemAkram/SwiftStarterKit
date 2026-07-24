//
//  TasksState.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation

/// The explicit states the Tasks screen can be in. Modeling this as an enum (rather than
/// scattered booleans) forces the view to handle every case and keeps the four async
/// outcomes — loading, empty, success, failure — unambiguous.
enum TasksState: Equatable {
    case loading
    case empty
    case loaded([TaskItem])
    case error(String)
}
