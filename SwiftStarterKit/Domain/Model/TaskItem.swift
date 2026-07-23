//
//  TaskItem.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation

/// The domain model for a task — a plain, framework-free `Sendable` value type. This is
/// what use cases and view models work with; the `Codable` DTO and the SwiftData
/// `@Model` both map to and from it, so persistence and networking details never leak
/// into the rest of the app.
struct TaskItem: Identifiable, Sendable, Equatable {
    let id: UUID
    var title: String
    var notes: String
    var dueDate: Date?
    var isCompleted: Bool
    let createdAt: Date
    var updatedAt: Date

    init(
        id: UUID,
        title: String,
        notes: String,
        dueDate: Date?,
        isCompleted: Bool,
        createdAt: Date,
        updatedAt: Date
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.dueDate = dueDate
        self.isCompleted = isCompleted
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

extension TaskItem {
    /// Factory for a brand-new task with a generated id and matching created/updated
    /// timestamps. Used by the create flow and tests.
    static func new(
        title: String,
        notes: String = "",
        dueDate: Date? = nil,
        isCompleted: Bool = false,
        now: Date = Date()
    ) -> TaskItem {
        TaskItem(
            id: UUID(),
            title: title,
            notes: notes,
            dueDate: dueDate,
            isCompleted: isCompleted,
            createdAt: now,
            updatedAt: now
        )
    }
}
