//
//  CreateTaskViewModelTests.swift
//  SwiftStarterKitTests
//
//  Created by BitFuse on 24/07/2026.
//

import Testing
import Foundation
@testable import SwiftStarterKit

/// Covers the create/edit form's validation and both save paths, wiring the real
/// repository + in-memory store so persistence is actually exercised.
@MainActor
struct CreateTaskViewModelTests {

    private func makeContext() -> (store: TaskStore, repository: TaskRepositoryImpl) {
        let store = TaskStore(modelContainer: ModelContainerFactory.inMemory())
        let repository = TaskRepositoryImpl(service: StubTaskService.returning([]), store: store)
        return (store, repository)
    }

    private func makeViewModel(
        repository: TaskRepositoryImpl,
        editing task: TaskItem? = nil
    ) -> CreateTaskViewModel {
        CreateTaskViewModel(
            editing: task,
            addTask: AddTaskUseCase(repository: repository),
            updateTask: UpdateTaskUseCase(repository: repository)
        )
    }

    @Test func emptyTitleShowsValidationErrorAndDoesNotSave() async {
        let (store, repository) = makeContext()
        let viewModel = makeViewModel(repository: repository)
        viewModel.title = "   "   // whitespace only

        await viewModel.save()

        #expect(viewModel.titleError != nil)
        #expect(viewModel.didSave == false)
        #expect(store.count() == 0)
    }

    @Test func validTaskSavesAndSignalsDismiss() async {
        let (store, repository) = makeContext()
        let viewModel = makeViewModel(repository: repository)
        viewModel.title = "Buy milk"
        viewModel.notes = "Semi-skimmed"

        await viewModel.save()

        #expect(viewModel.titleError == nil)
        #expect(viewModel.didSave)
        #expect(store.count() == 1)
    }

    @Test func editModePrefillsFields() {
        let (_, repository) = makeContext()
        let existing = TaskItem.new(title: "Original", notes: "Old notes")

        let viewModel = makeViewModel(repository: repository, editing: existing)

        #expect(viewModel.isEditing)
        #expect(viewModel.title == "Original")
        #expect(viewModel.notes == "Old notes")
        #expect(viewModel.navigationTitle == "Edit Task")
    }

    @Test func editModeUpdatesExistingTaskWithoutDuplicating() async throws {
        let (store, repository) = makeContext()
        let existing = TaskItem.new(title: "Original")
        try store.add(existing)

        let viewModel = makeViewModel(repository: repository, editing: existing)
        viewModel.title = "Updated"
        await viewModel.save()

        #expect(viewModel.didSave)
        #expect(store.count() == 1)   // updated in place, not added again
        #expect(store.fetch(id: existing.id)?.title == "Updated")
    }
}
