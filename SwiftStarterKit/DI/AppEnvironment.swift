//
//  AppEnvironment.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation
import Observation

/// Composition root — the single place that constructs and wires the app's dependencies
/// and hands features the collaborators they need. Features receive it through the
/// SwiftUI environment and use its `make…ViewModel()` factories, so no view knows how a
/// dependency (or a use case) is created. Swapping a fake service for a real one is a
/// one-line change in `live()`.
@Observable
final class AppEnvironment {
    let taskRepository: any TaskRepository
    let settingsRepository: any SettingsRepository

    private init(
        taskRepository: any TaskRepository,
        settingsRepository: any SettingsRepository
    ) {
        self.taskRepository = taskRepository
        self.settingsRepository = settingsRepository
    }

    // MARK: - View-model factories

    @MainActor
    func makeTasksViewModel() -> TasksViewModel {
        TasksViewModel(
            observeTasks: ObserveTasksUseCase(repository: taskRepository),
            seedTasks: SeedTasksUseCase(repository: taskRepository),
            deleteTask: DeleteTaskUseCase(repository: taskRepository),
            updateTask: UpdateTaskUseCase(repository: taskRepository)
        )
    }

    @MainActor
    func makeTaskDetailViewModel(taskID: UUID) -> TaskDetailViewModel {
        TaskDetailViewModel(
            taskID: taskID,
            observeTasks: ObserveTasksUseCase(repository: taskRepository),
            deleteTask: DeleteTaskUseCase(repository: taskRepository)
        )
    }

    @MainActor
    func makeCreateTaskViewModel(editing task: TaskItem? = nil) -> CreateTaskViewModel {
        CreateTaskViewModel(
            editing: task,
            addTask: AddTaskUseCase(repository: taskRepository),
            updateTask: UpdateTaskUseCase(repository: taskRepository)
        )
    }

    @MainActor
    func makeSettingsViewModel() -> SettingsViewModel {
        SettingsViewModel(
            observeSettings: ObserveSettingsUseCase(repository: settingsRepository),
            updateTheme: UpdateThemeUseCase(repository: settingsRepository),
            resetDemoData: ResetDemoDataUseCase(repository: taskRepository)
        )
    }

    // MARK: - Compositions

    /// The composition used by the running app: on-disk SwiftData + the fake service.
    @MainActor
    static func live() -> AppEnvironment {
        let container = ModelContainerFactory.live()
        let taskStore = TaskStore(modelContainer: container)
        let taskRepository = TaskRepositoryImpl(service: FakeTaskService(), store: taskStore)

        let settingsStore = SettingsStore()
        let settingsRepository = SettingsRepositoryImpl(store: settingsStore)

        return AppEnvironment(
            taskRepository: taskRepository,
            settingsRepository: settingsRepository
        )
    }

    /// A lightweight composition for SwiftUI previews and tests: in-memory SwiftData and
    /// an isolated `UserDefaults` suite, so nothing touches real app data.
    @MainActor
    static func preview() -> AppEnvironment {
        let container = ModelContainerFactory.inMemory()
        let taskStore = TaskStore(modelContainer: container)
        let taskRepository = TaskRepositoryImpl(service: FakeTaskService(), store: taskStore)

        let previewDefaults = UserDefaults(suiteName: "SwiftStarterKit.preview") ?? .standard
        let settingsStore = SettingsStore(defaults: previewDefaults)
        let settingsRepository = SettingsRepositoryImpl(store: settingsStore)

        return AppEnvironment(
            taskRepository: taskRepository,
            settingsRepository: settingsRepository
        )
    }
}
