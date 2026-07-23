//
//  TaskEntity.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation
import SwiftData

/// SwiftData persistence model. Kept separate from the domain `TaskItem` (mapped via
/// `TaskMapper`) so storage concerns never leak into the domain. `id` is unique so
/// re-seeding upserts rather than duplicating.
@Model
final class TaskEntity {
    @Attribute(.unique) var id: UUID
    var title: String
    var notes: String
    var dueDate: Date?
    var isCompleted: Bool
    var createdAt: Date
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
