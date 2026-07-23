# Phase 1 — Foundation

## Phase Goal

Stand up the skeleton every later phase builds on: correct project configuration, the full layered folder structure, a reusable design system, the dependency-injection composition root, type-safe navigation, and an app shell (a `TabView` with placeholder Tasks and Settings screens) that **compiles and runs**. No business logic yet — this phase is about getting the architecture and plumbing right so features can drop cleanly into place.

## What Was Implemented

- **Project configuration:** deployment target set to **iOS 17.0**, **Swift 6** language mode, and `SWIFT_DEFAULT_ACTOR_ISOLATION = nonisolated` (so `@MainActor` on UI/view-model types is explicit and meaningful). Removed the default `ContentView.swift`.
- **Full folder structure:** `App/`, `Core/` (Common, DesignSystem, Networking, Persistence, Storage, Navigation), `Domain/` (Model, Repository, UseCase), `Data/` (Mapper, Repository), `Feature/` (Tasks, TaskDetail, CreateTask, Settings), and `DI/`. Layers not yet implemented contain a short scaffold file documenting their role.
- **Design system base:** `Theme` tokens (spacing, radius, colors, typography) plus reusable components — `PrimaryButton`, `AppTextField`, `AppCard`, `LoadingView`, `ErrorView`, `EmptyStateView` — all light/dark and Dynamic Type friendly, each with a `#Preview`.
- **Composition root:** `AppEnvironment` (the single place dependencies are wired), injected into the SwiftUI environment at the app root.
- **Navigation:** a type-safe `Route` enum and an `@Observable` `Router` that owns a `NavigationStack` path.
- **App shell:** `SwiftStarterKitApp` (`@main`) → `RootView` (`TabView`: Tasks, Settings) with placeholder screens; the Tasks tab already hosts a `NavigationStack` + `navigationDestination` to show the navigation pattern.
- **Common utilities:** `AppError` (a small `Sendable` error type with user-facing messages) and `AppLog` (an `os.Logger` wrapper).
- **Repo files:** `.gitignore`, initial `README.md`, this summary.

## iOS / Swift Concepts Demonstrated

- **`@Observable` (Observation framework)** — used for `Router` and `AppEnvironment` instead of `ObservableObject`/`@Published`.
- **Environment-based dependency injection** — `.environment(appEnvironment)` at the root; features read it with `@Environment(AppEnvironment.self)`.
- **Type-safe navigation** — `NavigationStack(path:)` + a `Route` enum + `navigationDestination(for:)`.
- **Swift 6 concurrency annotations** — `@MainActor` on UI-facing reference types (`Router`), `Sendable` on value types (`Route`, `AppError`).
- **SwiftUI composition** — generic container views (`AppCard<Content>`), `@ViewBuilder`, `@Binding`, `@Previewable` in previews.
- **`ContentUnavailableView`** (iOS 17) for empty states.
- **Design tokens** — a single source of truth for styling via caseless `enum` namespaces.

## Data Flow

Only the app-shell + navigation slice exists this phase:

```
SwiftStarterKitApp (@main)
      │  builds AppEnvironment.live() and injects it
      ▼
RootView (TabView)
      ├─ TasksView ── NavigationStack(path: router.path) ── navigationDestination(Route)
      └─ SettingsView
```

The full `View → ViewModel → UseCase → Repository → SwiftData/Fake API → back to View` flow is introduced from Phase 2 onward.

## Important Files Added

| Path | Purpose |
|---|---|
| `App/SwiftStarterKitApp.swift` | `@main`; builds and injects `AppEnvironment`. |
| `App/RootView.swift` | `TabView` host (Tasks, Settings). |
| `DI/AppEnvironment.swift` | Composition root for all dependencies. |
| `Core/Navigation/Route.swift` | Type-safe navigation destinations. |
| `Core/Navigation/Router.swift` | `@Observable` navigation-path owner. |
| `Core/Common/AppError.swift` | App-wide `Sendable` error type. |
| `Core/Common/AppLogger.swift` | `os.Logger` wrapper (`AppLog`). |
| `Core/DesignSystem/Theme.swift` | Spacing/radius/color/typography tokens. |
| `Core/DesignSystem/Components/*.swift` | `PrimaryButton`, `AppTextField`, `AppCard`, `LoadingView`, `ErrorView`, `EmptyStateView`. |
| `Feature/Tasks/TasksView.swift` | Placeholder Tasks screen + nav scaffolding. |
| `Feature/Settings/SettingsView.swift` | Placeholder Settings screen. |

## Important Types Added

- **`AppEnvironment`** (`@Observable final class`, `DI/`) — composition root; owns and vends dependencies. Lives in DI because it's the one place that knows how everything is constructed.
- **`Router`** (`@MainActor @Observable final class`, `Core/Navigation/`) — owns a `NavigationStack` path; navigation as testable intents. UI-facing, hence `@MainActor`.
- **`Route`** (`enum: Hashable, Sendable`, `Core/Navigation/`) — the navigation contract; a `Sendable` value type.
- **`AppError`** (`enum: Error, Sendable`, `Core/Common/`) — a small transferable error with user-facing messages.
- **`Theme`** (caseless `enum`, `Core/DesignSystem/`) — design-token namespace.
- **Design-system views** (`Core/DesignSystem/Components/`) — stateless, reusable, themed building blocks.

## Folder Structure Changes

Introduced the complete top-level architecture: `App/`, `Core/{Common,DesignSystem,Networking,Persistence,Storage,Navigation}/`, `Domain/{Model,Repository,UseCase}/`, `Data/{Mapper,Repository}/`, `Feature/{Tasks,TaskDetail,CreateTask,Settings}/`, `DI/`, and the repo `docs/`.

## Interview Notes

- **Why `@Observable` over `ObservableObject`?** Less boilerplate (no `@Published`), and SwiftUI tracks only the properties a view actually reads, reducing unnecessary re-renders.
- **Why a `Route` enum for navigation?** Compile-time exhaustiveness — every destination must be handled — plus value-type navigation state that's easy to test and restore.
- **What is a composition root?** The single place that constructs the object graph (`AppEnvironment`). Nothing else creates dependencies, so wiring — and swapping fakes for real implementations — happens in exactly one file.
- **Why `@MainActor` on `Router` but `Sendable` on `Route`/`AppError`?** UI-mutating reference types must stay on the main actor; value types that cross actor boundaries must be `Sendable`. This is the core rule of Swift 6 strict concurrency.
- **What does the deployment target vs. SDK distinction mean?** iOS 17.0 is the *minimum* OS the app supports; it's still compiled against the latest SDK and can run on newer simulators/devices.

## Learning Checklist

- [x] Configure a project for Swift 6 language mode + strict concurrency
- [x] Set an explicit deployment target and understand target vs. SDK
- [x] Model a layered clean architecture as folders
- [x] Build reusable, themed SwiftUI components with previews
- [x] Create a composition root and inject it via the environment
- [x] Wire type-safe navigation with `NavigationStack` + `Route`
- [ ] Model, persistence, and repository layers (Phase 2)
- [ ] Feature view models with explicit state enums (Phase 3+)
- [ ] Swift Testing across layers (Phase 2+)

## Future Improvements

- Add the data layer (DTOs, domain models, mappers, fake service, SwiftData store, repositories) — **Phase 2**.
- Replace the placeholder Tasks/Settings screens with real feature view models and state — **Phases 3–5**.
- Add `docs/ARCHITECTURE.md`, `docs/TEMPLATE_USAGE.md`, the full open-source file set, and CI — **Phase 6**.
- Consider a `.preview` `AppEnvironment` backed by fakes to make SwiftUI previews fully data-driven.
