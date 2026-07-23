//
//  TaskMapper.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation
import SwiftData

/// Conversions between the three task representations. Keeping mapping in one place
/// stops network (`TaskDTO`) and persistence (`TaskEntity`) details from leaking into
/// the domain (`TaskItem`).

// MARK: - DTO → Domain

extension TaskDTO {
    func toDomain() -> TaskItem {
        TaskItem(
            id: id,
            title: title,
            notes: notes,
            dueDate: dueDate,
            isCompleted: isCompleted,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}

// MARK: - Entity ↔ Domain

extension TaskEntity {
    func toDomain() -> TaskItem {
        TaskItem(
            id: id,
            title: title,
            notes: notes,
            dueDate: dueDate,
            isCompleted: isCompleted,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }

    /// Copy mutable fields from a domain value onto an existing entity (used on update).
    /// `id` and `createdAt` are identity/creation facts and are never changed.
    func apply(_ item: TaskItem) {
        title = item.title
        notes = item.notes
        dueDate = item.dueDate
        isCompleted = item.isCompleted
        updatedAt = item.updatedAt
    }

    static func make(from item: TaskItem) -> TaskEntity {
        TaskEntity(
            id: item.id,
            title: item.title,
            notes: item.notes,
            dueDate: item.dueDate,
            isCompleted: item.isCompleted,
            createdAt: item.createdAt,
            updatedAt: item.updatedAt
        )
    }
}
