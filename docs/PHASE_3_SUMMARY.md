# Phase 3 — Tasks Feature (List)

## Phase Goal

Turn the placeholder Tasks tab into a real, working feature that exercises the whole stack built in Phase 2: a view model that seeds on first launch and observes the store, an explicit UI state machine, and a list screen with row interactions. This is where the architecture proves itself top to bottom — `View → ViewModel → UseCase → Repository → Store` — with the UI driven only by domain values.

## What Was Implemented

- **`TasksState`** — an explicit `loading / empty / loaded([TaskItem]) / error(String)` enum.
- **`TasksViewModel`** (`@MainActor @Observable`) — seeds on first launch, observes the store via `AsyncStream`, derives `state`, and handles the toggle / delete / refresh intents. All calls go through use cases.
- **`TasksView`** — a `NavigationStack` list rendering each state: `LoadingView`, `EmptyStateView` (with pull-to-refresh), `ErrorView` (with retry), or the task list.
- **`TaskRow`** — completion toggle + title (strikethrough when done) + optional due date.
- **Row interactions** — completion checkbox toggles done; swipe-to-delete; pull-to-refresh; tap a row to push the detail route (detail screen arrives in Phase 4).
- **DI** — `AppEnvironment.makeTasksViewModel()` factory builds the view model with its four use cases.
- **Tests** — `TasksViewModelTests` (loading→loaded, loading→error, empty, toggle, delete) plus shared `TestSupport` (a `StubTaskService` and a `waitUntil` helper). Suite is now **24 tests in 6 suites**.

## iOS / Swift Concepts Demonstrated

- **`@Observable` view model** exposing read-only `state` and intent methods (no `@Published`, no Combine).
- **UI state machine** — one enum with associated values instead of scattered `isLoading`/`error` flags; the view must handle every case.
- **Structured observation** — `for await tasks in observeTasks()` inside a `.task` that starts on appear and is cancelled on disappear (the `AsyncStream` finishes on cancellation, releasing the store subscription).
- **SwiftUI list affordances** — `.refreshable`, `.swipeActions`, and a `.borderless` `Button` nested inside a `NavigationLink` row so the checkbox and row navigation don't fight.
- **Type-safe navigation** — `NavigationLink(value: Route.taskDetail(id:))` feeding the `NavigationStack(path:)` bound to `Router`.
- **Environment-based DI with lazy view-model creation** — the view reads `AppEnvironment` from `@Environment` and builds its view model once in `.task`.
- **Testing async observation** — driving the real repository + in-memory store with a stub service and asserting on state that arrives via the stream.

## Data Flow

```
.task → TasksViewModel.start()
            │
            ├─ SeedTasksUseCase → TaskRepository.seedIfNeeded()   (first launch only)
            │        └─ FakeTaskService → SwiftData store
            │
            └─ for await tasks in ObserveTasksUseCase()           (lives for the screen)
                     └─ TaskRepository.observeTasks() ← store broadcasts every change
                                    │
                                    ▼
                            render() → TasksState → TasksView

user intents:  toggle → UpdateTaskUseCase   swipe → DeleteTaskUseCase   (store change re-emits → UI updates)
```

## Important Files Added

| Path | Purpose |
|---|---|
| `Feature/Tasks/TasksState.swift` | The screen's explicit state enum. |
| `Feature/Tasks/TasksViewModel.swift` | Seeds, observes, derives state, handles intents. |
| `Feature/Tasks/TaskRow.swift` | One task row (toggle, title, due date). |
| `Feature/Tasks/TasksView.swift` | The list screen (replaces the Phase 1 placeholder). |
| `SwiftStarterKitTests/TasksViewModelTests.swift` | View-model state-transition tests. |
| `SwiftStarterKitTests/TestSupport.swift` | `StubTaskService` + `waitUntil` async helper. |

## Important Types Added

- **`TasksViewModel`** (`@MainActor @Observable`, `Feature/Tasks/`) — the feature's brain; the only place that knows how to turn store data + user intents into UI state. `@MainActor` because it drives the UI.
- **`TasksState`** (`enum`, `Feature/Tasks/`) — the contract between view model and view.
- **`TaskRow`** / **`TasksView`** (`View`s) — stateless rendering of state and forwarding of intents.
- **`StubTaskService`** (test target) — a delay-free, protocol-based service fake for fast, deterministic tests.

## Folder Structure Changes

`Feature/Tasks/` grew from a single placeholder into the full feature (state + view model + row + screen). No new top-level folders.

## Interview Notes

- **Why model UI state as one enum?** It makes illegal states unrepresentable (you can't be "loading" and "error" at once) and forces the view to render every case — no forgotten spinner or empty state.
- **How does the list stay live without a refresh button?** The view model observes the store's `AsyncStream`; any write (toggle, delete, seed) broadcasts a new snapshot that flows straight to `state`.
- **Where does the observation get cancelled?** `.task` cancels its work when the view disappears; the `for await` loop ends and the stream's `onTermination` removes the store subscription — no leak.
- **Why is the checkbox `.borderless` inside a `NavigationLink`?** In a `List` row, a default-styled button expands to the whole row and competes with navigation; `.borderless` scopes taps to the button so the checkbox and the row-tap coexist.
- **Why build the view model in `.task` instead of `init`?** `@Environment` isn't available during `View.init`; creating it once in `.task` (guarded by an optional `@State`) gives it the composition root and ties its lifetime to the screen.
- **How do you unit-test something driven by an async stream?** Run the view model in a `Task`, then poll the observable `state` with a timeout (`waitUntil`) until it reaches the expected case.

## Learning Checklist

- [x] Model screen state as an explicit enum
- [x] Build an `@Observable` view model with read-only state + intent methods
- [x] Seed on first launch and observe the store for live updates
- [x] Consume an `AsyncStream` with `for await` tied to the view lifecycle
- [x] Use `.refreshable`, `.swipeActions`, and buttons inside navigable list rows
- [x] Inject dependencies via the environment and a view-model factory
- [x] Unit-test asynchronous state transitions
- [ ] Push a real detail screen and add a create/edit flow (Phase 4)

## Future Improvements

- Replace the detail-route placeholder with a real `TaskDetailView` and add the create/edit sheet + `+` button — **Phase 4**.
- Add sorting/filtering (e.g. hide completed) and section headers.
- Surface transient action failures (a failed toggle/delete) with a lightweight alert instead of only logging.
