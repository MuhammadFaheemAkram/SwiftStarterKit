//
//  CreateTaskViewModel.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation
import Observation

/// Backs the create/edit form. One view model serves both modes: pass an existing task
/// to edit it, or `nil` to create a new one. It validates the title, performs the save
/// through the appropriate use case, and flips `didSave` so the view can dismiss.
@MainActor
@Observable
final class CreateTaskViewModel {
    var title: String
    var notes: String
    var dueDate: Date?
    var isCompleted: Bool

    private(set) var titleError: String?
    private(set) var saveError: String?
    private(set) var isSaving = false
    /// One-shot success signal the view observes to dismiss itself.
    private(set) var didSave = false

    private let editingTask: TaskItem?
    private let addTask: AddTaskUseCase
    private let updateTask: UpdateTaskUseCase

    var isEditing: Bool { editingTask != nil }
    var navigationTitle: String { isEditing ? "Edit Task" : "New Task" }

    init(editing task: TaskItem?, addTask: AddTaskUseCase, updateTask: UpdateTaskUseCase) {
        self.editingTask = task
        self.addTask = addTask
        self.updateTask = updateTask
        self.title = task?.title ?? ""
        self.notes = task?.notes ?? ""
        self.dueDate = task?.dueDate
        self.isCompleted = task?.isCompleted ?? false
    }

    func save() async {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else {
            titleError = "Title is required."
            return
        }
        titleError = nil
        saveError = nil
        isSaving = true
        defer { isSaving = false }

        do {
            if let editingTask {
                var updated = editingTask
                updated.title = trimmedTitle
                updated.notes = notes
                updated.dueDate = dueDate
                updated.isCompleted = isCompleted
                updated.updatedAt = Date()
                try await updateTask(updated)
            } else {
                let newTask = TaskItem.new(
                    title: trimmedTitle,
                    notes: notes,
                    dueDate: dueDate,
                    isCompleted: isCompleted
                )
                try await addTask(newTask)
            }
            didSave = true
        } catch {
            saveError = (error as? AppError)?.userMessage ?? "Could not save the task."
        }
    }
}
