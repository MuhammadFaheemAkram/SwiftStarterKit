//
//  SettingsViewModelTests.swift
//  SwiftStarterKitTests
//
//  Created by BitFuse on 24/07/2026.
//

import Testing
import Foundation
@testable import SwiftStarterKit

/// Covers the settings view model: observing the current theme, persisting a change, and
/// re-seeding demo data. Uses isolated `UserDefaults` and in-memory SwiftData.
@MainActor
struct SettingsViewModelTests {

    private struct Context {
        let viewModel: SettingsViewModel
        let defaults: UserDefaults
        let taskStore: TaskStore
    }

    private func makeContext(seedDTOs: [TaskDTO] = []) -> Context {
        let defaults = UserDefaults(suiteName: "test.settings.\(UUID().uuidString)")!
        let settingsRepository = SettingsRepositoryImpl(store: SettingsStore(defaults: defaults))

        let taskStore = TaskStore(modelContainer: ModelContainerFactory.inMemory())
        let taskRepository = TaskRepositoryImpl(service: StubTaskService.returning(seedDTOs), store: taskStore)

        let viewModel = SettingsViewModel(
            observeSettings: ObserveSettingsUseCase(repository: settingsRepository),
            updateTheme: UpdateThemeUseCase(repository: settingsRepository),
            resetDemoData: ResetDemoDataUseCase(repository: taskRepository)
        )
        return Context(viewModel: viewModel, defaults: defaults, taskStore: taskStore)
    }

    @Test func startObservesDefaultTheme() async throws {
        let context = makeContext()
        let run = Task { await context.viewModel.start() }
        try await waitUntil { context.viewModel.theme == .system }
        run.cancel()
    }

    @Test func setThemePersistsAndUpdates() async throws {
        let context = makeContext()
        let run = Task { await context.viewModel.start() }
        try await waitUntil { context.viewModel.theme == .system }

        await context.viewModel.setTheme(.dark)

        try await waitUntil { context.viewModel.theme == .dark }
        #expect(context.defaults.string(forKey: "settings.theme") == "dark")
        run.cancel()
    }

    @Test func resetDemoDataReplacesTasksWithSeed() async throws {
        let context = makeContext(seedDTOs: [.sample(title: "Seed 1"), .sample(title: "Seed 2")])
        try context.taskStore.add(.new(title: "My own task"))
        #expect(context.taskStore.count() == 1)

        await context.viewModel.resetDemoData()

        #expect(context.viewModel.isResetting == false)
        #expect(context.taskStore.count() == 2)   // replaced with the two seed tasks
    }
}
