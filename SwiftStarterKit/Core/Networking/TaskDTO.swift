//
//  TaskDTO.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation

/// Data Transfer Object — the wire shape returned by the (fake or real) `TaskService`.
/// It is deliberately separate from the domain `TaskItem` so the API's JSON contract can
/// change without rippling through the app; a mapper converts DTO → domain.
struct TaskDTO: Codable, Sendable, Equatable {
    let id: UUID
    let title: String
    let notes: String
    let dueDate: Date?
    let isCompleted: Bool
    let createdAt: Date
    let updatedAt: Date
}
