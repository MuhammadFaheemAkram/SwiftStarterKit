# Using this template

SwiftStarterKit is meant to be **cloned, renamed, and stripped of its sample feature** so you
can start a real app on top of the architecture. This guide covers both.

---

## 1. Rename for your app

1. **Project & target** — in Xcode, click the project in the navigator, then click its name
   again to rename it. Let Xcode rename the target and scheme. (Or find-and-replace
   `SwiftStarterKit` across the project, then rename the `.xcodeproj` and the source folders
   `SwiftStarterKit/` and `SwiftStarterKitTests/`.)
2. **Bundle identifier** — set `PRODUCT_BUNDLE_IDENTIFIER` (currently `BitFuse.SwiftStarterKit`)
   for both the app and the test target in Build Settings.
3. **Entry point** — rename the `@main struct SwiftStarterKitApp` in `App/`.
4. **Logging subsystem** — update the `subsystem` string in `Core/Common/AppLogger.swift`.
5. **Docs & metadata** — update `LICENSE` (copyright holder), `README.md`, `SECURITY.md`
   (contact), and the file-header author line if you don't want `BitFuse`.
6. **Shared scheme** — if you renamed manually, update the blueprint names in
   `SwiftStarterKit.xcodeproj/xcshareddata/xcschemes/`.

Build and run to confirm everything still compiles.

---

## 2. Remove the sample Tasks feature

The Tasks feature is deliberately isolated. Deleting it leaves the architecture, DI, design
system, navigation, persistence plumbing, and Settings intact.

### Delete these files/folders

- `Feature/Tasks/`, `Feature/TaskDetail/`, `Feature/CreateTask/`
- `Domain/Model/TaskItem.swift`
- `Domain/Repository/TaskRepository.swift`
- `Domain/UseCase/TaskUseCases.swift`
- `Data/Mapper/TaskMapper.swift`
- `Data/Repository/TaskRepositoryImpl.swift`
- `Core/Networking/TaskService.swift`, `FakeTaskService.swift`, `TaskDTO.swift`, `seed_tasks.json`
- `Core/Persistence/TaskEntity.swift`, `TaskStore.swift`
- Tests: `MapperTests`, `TaskStoreTests`, `TaskRepositoryTests`, `UseCaseTests`,
  `TasksViewModelTests`, `CreateTaskViewModelTests`, `TaskDetailViewModelTests`

Keep the reusable pieces: `BundleJSON`, `ModelContainerFactory`, `SettingsStore`, the design
system, navigation, `AppEnvironment`, and the settings feature/tests.

### Adjust what remains

- **`Core/Navigation/Route.swift`** — remove the `taskDetail` case; add your own routes (or
  leave the enum empty for now).
- **`Core/Persistence/ModelContainerFactory.swift`** — change `Schema([TaskEntity.self])` to
  your own `@Model` types (or an empty schema until you add one).
- **`DI/AppEnvironment.swift`** — remove `taskRepository`, the three
  `make…ViewModel()` task factories, and the task wiring in `live()`/`preview()`.
- **`App/RootView.swift`** — remove the Tasks tab (replace it with your feature's tab).
- **Settings** — the "Reset demo data" action re-seeds *tasks*, so remove it: delete the
  "Demo Data" section in `SettingsView`, the `resetDemoData()` method + `ResetDemoDataUseCase`
  dependency in `SettingsViewModel`, and the `resetDemoData:` argument in
  `makeSettingsViewModel()`. Appearance and About stay.
- **Domain use cases** — `ResetDemoDataUseCase` lives in `TaskUseCases.swift`; it's removed
  with that file.

The project should compile again with just the Settings tab.

---

## 3. Add your first feature

Follow the same pattern the Tasks feature demonstrates:

1. **Domain** — add a `Sendable` model in `Domain/Model/`, a repository protocol in
   `Domain/Repository/`, and use cases in `Domain/UseCase/`.
2. **Data/Core** — add a `@Model` + store (or reuse a store), a DTO + service if you fetch
   remotely, mappers, and a repository implementation.
3. **DI** — wire it in `AppEnvironment.live()`/`preview()` and add a `makeXViewModel()`
   factory.
4. **Feature** — add `Feature/X/` with a `State` enum, a `@MainActor @Observable` view model,
   and a `View` that renders state and forwards intents.
5. **Tests** — add view-model and store/repository tests (see `docs/TESTING.md`).

---

## 4. What you're keeping

The whole point of the template is everything that *isn't* the sample: Swift 6 + strict
concurrency configuration, the layered architecture and dependency rule, protocol-based DI
with a composition root, a swappable fake→real network seam, SwiftData persistence behind a
repository, `@AppStorage`/`UserDefaults` settings, type-safe navigation, a themed design
system, and a Swift Testing setup with CI. See [`ARCHITECTURE.md`](ARCHITECTURE.md).
