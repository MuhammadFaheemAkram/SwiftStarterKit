# Phase 2 — Core Data Layer + Repositories

## Phase Goal

Build the entire data layer behind clean abstractions so features (Phases 3–5) can be written against protocols without knowing where data comes from. This phase introduces the three data representations (DTO / persistence model / domain model) and their mappers, a swappable fake network layer, SwiftData persistence as the single source of truth, `UserDefaults`-backed settings, the repository protocols + implementations, the use cases, and the DI wiring — all proven by a Swift Testing suite. The UI stays a placeholder; the point is a fully usable, fully tested data layer.

## What Was Implemented

- **Domain models:** `TaskItem` (Sendable value type) and `AppSettings` / `AppTheme`, plus a `TaskItem.new(...)` factory.
- **Networking (fake):** `TaskService` protocol, `FakeTaskService` (bundled `seed_tasks.json` + simulated latency + error toggle), `TaskDTO` (Codable), and a `BundleJSON` decode helper.
- **Persistence (SwiftData):** `TaskEntity` (`@Model`, unique `id`), `ModelContainerFactory` (`live()` on-disk / `inMemory()` for tests & previews), and `TaskStore` — the single source of truth performing CRUD and broadcasting the task list via `AsyncStream`.
- **Storage:** `SettingsStore` reading/writing `UserDefaults` and broadcasting `AppSettings`.
- **Mappers:** `TaskMapper` — DTO→domain and `@Model`↔domain conversions.
- **Domain contracts:** `TaskRepository` and `SettingsRepository` protocols.
- **Repository implementations:** `TaskRepositoryImpl` (wires service + store, `seedIfNeeded`, `resetDemoData`) and `SettingsRepositoryImpl`.
- **Use cases:** `ObserveTasksUseCase`, `SeedTasksUseCase`, `GetTaskUseCase`, `AddTaskUseCase`, `UpdateTaskUseCase`, `DeleteTaskUseCase`, `ResetDemoDataUseCase`, `ObserveSettingsUseCase`, `UpdateThemeUseCase`.
- **DI:** `AppEnvironment` now constructs the container, stores, services, and repositories (`live()` and `preview()` compositions).
- **Test target:** added a `SwiftStarterKitTests` unit-test target and a shared scheme; **19 tests in 5 suites** covering the store, repositories, settings, use cases (with a protocol fake), and mappers.

## iOS / Swift Concepts Demonstrated

- **SwiftData:** `@Model`, `@Attribute(.unique)`, `ModelContainer` / `ModelContext`, `FetchDescriptor`, `#Predicate`, `SortDescriptor`, batch `delete(model:)`, and in-memory stores via `ModelConfiguration(isStoredInMemoryOnly:)`.
- **Concurrency:** a `@MainActor` store (SwiftData contexts aren't `Sendable`), `Sendable` repositories/services, an `actor` fake in tests, and `AsyncStream` for observation — including returning a stream synchronously from a non-isolated protocol method.
- **Three-representation modeling:** `Codable` DTO ↔ domain ↔ `@Model`, connected by pure mapper functions.
- **Protocol-oriented DI:** everything depends on `TaskRepository` / `SettingsRepository` / `TaskService`; the composition root picks concrete types.
- **Swift Testing:** `@Test`, `#expect`, `#expect(throws:)`, `await #expect(throws:)`, `@MainActor` suites, and async tests consuming `AsyncStream`.
- **Unit-test target mechanics:** a host-app test target (`TEST_HOST`, `@testable import`).

## Data Flow

```
FakeTaskService (seed_tasks.json, 600ms delay)
        │  fetchTasks() -> [TaskDTO]
        ▼
TaskRepositoryImpl ──(map DTO→domain)──▶ TaskStore.replaceAll   (seedIfNeeded / resetDemoData)
        │                                      │  (SwiftData main context = source of truth)
        │  observeTasks()                      │  broadcasts full list after every write
        ▼                                      ▼
   AsyncStream<[TaskItem]>  ◀───────────────  yield(currentTasks())

UseCases ──▶ TaskRepository / SettingsRepository (protocols) ──▶ *Impl ──▶ Store
AppEnvironment.live() constructs and wires the whole graph.
```

## Important Files Added

| Path | Purpose |
|---|---|
| `Domain/Model/TaskItem.swift` | Domain value type + `new(...)` factory. |
| `Domain/Model/AppSettings.swift` | `AppTheme` + `AppSettings`. |
| `Core/Networking/TaskDTO.swift` | Codable wire model. |
| `Core/Networking/TaskService.swift` | Remote data-source protocol. |
| `Core/Networking/FakeTaskService.swift` | Bundled-JSON fake with latency + error toggle. |
| `Core/Networking/BundleJSON.swift` | ISO-8601 JSON decode helper. |
| `Core/Networking/seed_tasks.json` | Seed data (5 tasks). |
| `Core/Persistence/TaskEntity.swift` | SwiftData `@Model`. |
| `Core/Persistence/ModelContainerFactory.swift` | Live / in-memory container factory. |
| `Core/Persistence/TaskStore.swift` | SwiftData CRUD + `AsyncStream` observation. |
| `Core/Storage/SettingsStore.swift` | `UserDefaults`-backed settings + observation. |
| `Data/Mapper/TaskMapper.swift` | DTO↔domain, entity↔domain mappers. |
| `Domain/Repository/TaskRepository.swift`, `SettingsRepository.swift` | Repository protocols. |
| `Data/Repository/TaskRepositoryImpl.swift`, `SettingsRepositoryImpl.swift` | Implementations. |
| `Domain/UseCase/TaskUseCases.swift`, `SettingsUseCases.swift` | The nine use cases. |
| `SwiftStarterKitTests/*.swift` | Store, repository, settings, use-case, and mapper tests. |

## Important Types Added

- **`TaskStore`** (`@MainActor final class`, `Core/Persistence/`) — the source of truth; owns the `ModelContext` and broadcasts changes. `@MainActor` because SwiftData contexts must stay on one actor; a `@MainActor` class is also implicitly `Sendable`.
- **`TaskRepositoryImpl`** (`final class`, `Sendable`, `Data/Repository/`) — bridges the service and the store; the only place a real API would be swapped in.
- **`FakeTaskService`** (`final class`, `Sendable`, `Core/Networking/`) — offline data source; drop-in-replaceable by a `URLSession` client.
- **Use case structs** (`Domain/UseCase/`) — one `callAsFunction` action each; the testable business seam between view models and repositories.
- **`AppEnvironment`** — extended into the real composition root wiring the whole graph.

## Folder Structure Changes

Populated the previously-scaffolded layers (`Core/Networking`, `Core/Persistence`, `Core/Storage`, `Domain/Model`, `Domain/Repository`, `Domain/UseCase`, `Data/Mapper`, `Data/Repository`) and added a new top-level `SwiftStarterKitTests/` target folder.

## Interview Notes

- **Why keep DTO, `@Model`, and domain model separate?** Each answers to a different owner (the API, the database, the app's rules). Isolating them with mappers means a change in one — a renamed JSON field, a new persistence attribute — doesn't ripple through the app.
- **Why is the store `@MainActor`?** SwiftData's `ModelContext` and `@Model` objects are not `Sendable`; they must be used on a single actor. The main actor is the simplest correct choice for modest data. For heavy workloads you'd use a background `@ModelActor`.
- **How does the UI stay in sync without knowing about SwiftData?** The store is the single source of truth and emits the whole task list through an `AsyncStream` after each change; the repository exposes that stream, so the UI just observes domain values.
- **Why `AsyncStream` instead of Combine?** It's a first-party, `async/await`-native way to model an ongoing sequence, and it composes with `for await` in view models (Phase 3).
- **How is the network layer swappable?** Callers depend on the `TaskService` protocol; `AppEnvironment.live()` decides the concrete type. Replacing the fake is a one-line change.
- **How do you unit-test persistence?** Use an in-memory `ModelContainer` (`isStoredInMemoryOnly: true`) so tests are fast, isolated, and never touch disk.

## Learning Checklist

- [x] Model DTO / persistence / domain separately with mappers
- [x] Build a protocol-based fake network layer backed by bundled JSON
- [x] Persist with SwiftData (`@Model`, `ModelContainer`, predicates, batch delete)
- [x] Expose changes as an `AsyncStream` (single source of truth)
- [x] Hide data sources behind repository protocols + a composition root
- [x] Add a unit-test target and write Swift Testing tests across layers
- [x] Test SwiftData with an in-memory container and use cases with protocol fakes
- [ ] Drive this data layer from feature view models (Phase 3+)

## Future Improvements

- Consume the repositories from a `TasksViewModel` and seed on first launch — **Phase 3**.
- Add a background `@ModelActor` variant of the store for large data sets.
- Provide a `URLSession`-based `TaskService` to show the fake→real swap.
- Consider pagination / filtering on `FetchDescriptor` as data grows.
