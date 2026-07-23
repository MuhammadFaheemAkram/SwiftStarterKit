//
//  MapperTests.swift
//  SwiftStarterKitTests
//
//  Created by BitFuse on 24/07/2026.
//

import Testing
import Foundation
@testable import SwiftStarterKit

/// Mappers are pure functions — the fastest, simplest layer to test.
struct MapperTests {

    @Test func dtoMapsToDomain() {
        let now = Date()
        let dto = TaskDTO(
            id: UUID(),
            title: "Title",
            notes: "Notes",
            dueDate: now,
            isCompleted: true,
            createdAt: now,
            updatedAt: now
        )
        let item = dto.toDomain()

        #expect(item.id == dto.id)
        #expect(item.title == "Title")
        #expect(item.notes == "Notes")
        #expect(item.dueDate == now)
        #expect(item.isCompleted)
    }

    @Test func entityRoundTripsThroughDomain() {
        let item = TaskItem.new(title: "Round", notes: "Trip")
        let entity = TaskEntity.make(from: item)

        #expect(entity.toDomain() == item)
    }

    @Test func applyUpdatesMutableFieldsOnly() {
        let original = TaskItem.new(title: "Old", notes: "Old notes")
        let entity = TaskEntity.make(from: original)

        var edited = original
        edited.title = "New"
        edited.isCompleted = true
        entity.apply(edited)

        #expect(entity.title == "New")
        #expect(entity.isCompleted)
        #expect(entity.id == original.id)                // identity preserved
        #expect(entity.createdAt == original.createdAt)  // creation fact preserved
    }
}
