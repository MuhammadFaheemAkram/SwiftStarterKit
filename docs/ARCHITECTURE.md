# Architecture

SwiftStarterKit uses a layered, unidirectional architecture. Dependencies point **inward**
toward the domain; outer layers depend on protocols, never on concrete implementations. The
UI is driven entirely by domain values observed from a single source of truth.

## Layers

```
┌──────────────────────────────────────────────────────────────┐
│  Feature   SwiftUI View + @Observable ViewModel + State enum   │  UI
├──────────────────────────────────────────────────────────────┤
│  Domain    UseCases · Repository protocols · Model (Sendable)  │  Business rules
├──────────────────────────────────────────────────────────────┤
│  Data      Repository implementations · Mappers                │  Wiring
├──────────────────────────────────────────────────────────────┤
│  Core      Networking · Persistence · Storage ·                │  Infrastructure
│            DesignSystem · Navigation · Common                  │
└──────────────────────────────────────────────────────────────┘
                     composed by ▼
                  DI/AppEnvironment (composition root)
```

- **Feature** — one folder per screen: a stateless-ish `View`, a `@MainActor @Observable`
  view model exposing read-only state + intent methods, and (where useful) an explicit
  `State` enum. Views render state and forward intents; they contain no business logic.
- **Domain** — the app's vocabulary. `Sendable` value types (`TaskItem`, `AppSettings`),
  repository **protocols** the domain owns, and **use cases** (one type per business action).
  This layer imports no UI or persistence framework.
- **Data** — concrete repository implementations that satisfy the domain protocols by
  wiring together services and stores, plus mappers between representations.
- **Core** — infrastructure: the fake/real networking, SwiftData persistence, the settings
  store, the design system, navigation primitives, and shared helpers.
- **DI** — `AppEnvironment`, the single composition root that constructs the object graph
  and vends per-feature view models.

### The dependency rule

A feature depends on **use cases** and the **domain**; a use case depends on a **repository
protocol**; a repository implementation depends on **Core** services/stores. Nothing points
outward. Concretely: `TasksViewModel` knows `ObserveTasksUseCase`, which knows
`TaskRepository` (a protocol) — it never sees `TaskStore` or SwiftData.

## Data flow

```
        intent (method)
SwiftUI View ─────────────▶ @Observable ViewModel ─▶ UseCase ─▶ Repository (protocol)
     ▲                                                              │
     │                                            ┌─────────────────┴─────────────────┐
     │                                            ▼                                    ▼
     │                                   Fake/Real Service                     SwiftData Store
     │                                   (bundled JSON / URLSession)           (source of truth)
     │                                            │                                    │
     │                                            └────── seeds/replaces ──────────────┘
     │                                                                                 │
     └────────────── observes state ◀── AsyncStream<[TaskItem]> ◀──────────────────────┘
```

The **store is the single source of truth**. The service only *feeds* it (seed on first
launch, reset on demand). Every mutation (add/update/delete/reset) broadcasts the full list
through an `AsyncStream`, so the list and the detail screen both stay in sync without knowing
SwiftData exists. This is what keeps the app offline-capable.

## Three data representations

The same task exists in three shapes, each answering to a different owner, connected by pure
mappers (`Data/Mapper/TaskMapper.swift`):

| Shape | Type | Owner | Lives in |
|---|---|---|---|
| DTO | `TaskDTO` (`Codable`) | the API's JSON contract | `Core/Networking` |
| Persistence | `TaskEntity` (`@Model`) | the local database | `Core/Persistence` |
| Domain | `TaskItem` (`Sendable`) | the app's rules | `Domain/Model` |

A change in one shape (a renamed JSON field, a new database attribute) is absorbed by a
mapper instead of rippling through the app.

## Concurrency model (Swift 6, strict)

The app target uses `SWIFT_DEFAULT_ACTOR_ISOLATION = nonisolated`, so the annotations are
explicit and instructive:

- **UI-facing reference types** (`Router`, all view models, the stores) are `@MainActor`.
  A `@MainActor` class is implicitly `Sendable`, so it can be held by a `Sendable` repository.
- **Value types that cross actors** (`TaskItem`, `AppSettings`, `Route`, `AppError`, DTOs)
  are `Sendable`.
- **Services, repositories, and use cases** are `Sendable` so they can be used from any
  isolation.
- **SwiftData** `ModelContext` / `@Model` objects are not `Sendable`; the `TaskStore` is
  `@MainActor` and confines them to the main actor. For heavy workloads you would move writes
  to a background `@ModelActor` — noted where relevant.
- Observation uses **`AsyncStream`**; a stream is returned synchronously from the (non-isolated)
  repository protocol method and its continuation is registered on the main actor.

## Dependency injection

`AppEnvironment` is the composition root. It:

1. Builds the `ModelContainer`, the stores, the service, and the repositories in `live()`
   (and an in-memory variant in `preview()`).
2. Exposes the repositories and `make…ViewModel()` factories.

It is injected once at the app root (`.environment(appEnvironment)`) and read by features via
`@Environment(AppEnvironment.self)`. Swapping the fake service for a real one is a one-line
change in `live()` — nothing else changes.

## Navigation

Type-safe: a `Route` enum + `NavigationStack(path:)` bound to a `@MainActor @Observable`
`Router`. `NavigationLink(value:)` pushes routes; `navigationDestination(for: Route.self)`
resolves them. Create/Edit is a `.sheet` rather than a pushed route. Detail screens are never
tab roots.

## Design system

`Core/DesignSystem` centralizes tokens (`Theme`: spacing, radius, colors, typography) and
reusable components (`PrimaryButton`, `AppTextField`, `AppCard`, `LoadingView`, `ErrorView`,
`EmptyStateView`, and a `destructiveConfirmation` modifier). System colors give automatic
light/dark support; the type ramp is Dynamic Type friendly.

## Persistence: SwiftData → Core Data

The persistence layer is thin and hidden behind `TaskRepository`, so it can be swapped. The
SwiftData concepts map to Core Data as follows:

| SwiftData | Core Data equivalent |
|---|---|
| `@Model` class | `NSManagedObject` subclass / entity |
| `ModelContainer` | `NSPersistentContainer` |
| `ModelContext` | `NSManagedObjectContext` |
| `FetchDescriptor` / `#Predicate` | `NSFetchRequest` / `NSPredicate` |
| `context.insert` / `delete(model:)` | `context.insert` / batch delete |

Because the app depends only on the `TaskRepository` protocol and domain models, replacing
SwiftData with Core Data means writing one new repository — the domain, UI, and tests are
untouched.

## Where things live

```
App/        @main entry point + RootView (TabView, applies preferredColorScheme)
Core/
  Common/       AppError, AppLogger, AppInfo
  DesignSystem/ Theme, components, AppTheme→ColorScheme
  Networking/   TaskService protocol, FakeTaskService, TaskDTO, seed_tasks.json, BundleJSON
  Persistence/  TaskEntity (@Model), ModelContainerFactory, TaskStore
  Storage/      SettingsStore (UserDefaults)
  Navigation/   Route, Router
Domain/
  Model/        TaskItem, AppSettings/AppTheme
  Repository/   TaskRepository, SettingsRepository (protocols)
  UseCase/      Task + Settings use cases
Data/
  Mapper/       TaskMapper
  Repository/   TaskRepositoryImpl, SettingsRepositoryImpl
Feature/
  Tasks/ TaskDetail/ CreateTask/ Settings/
DI/            AppEnvironment
```
