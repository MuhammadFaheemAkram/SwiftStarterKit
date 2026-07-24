# Interview Notes

Q&A tailored to this codebase — useful for explaining the decisions in an interview or code
review. Grouped by topic.

## Architecture

**Q: Walk me through the architecture.**
Four layers with an inward dependency rule. A SwiftUI *view* renders state from a
`@MainActor @Observable` *view model*; the view model calls *use cases*; use cases depend on
*repository protocols* owned by the domain; repository *implementations* wire together a
network service and a local store. The UI observes a single source of truth (the SwiftData
store) via `AsyncStream`. `AppEnvironment` is the composition root.

**Q: What's the benefit of the repository protocol?**
The domain and features depend on `TaskRepository`, not on SwiftData or the network. That
makes the data source swappable (fake ↔ real ↔ Core Data) and trivially fakeable in tests.

**Q: Why separate DTO, `@Model`, and domain model?**
Each answers to a different owner — the API, the database, the app's rules. Mappers absorb
changes in one shape so they don't ripple through the app.

**Q: What is a composition root?**
The single place (`AppEnvironment`) that constructs the object graph. Nothing else creates
dependencies, so wiring and swapping implementations happen in one file.

## Concurrency (Swift 6)

**Q: How do you decide between `@MainActor` and `Sendable`?**
UI-mutating reference types are `@MainActor` (view models, `Router`, stores); value types
that cross actor boundaries are `Sendable` (`TaskItem`, DTOs, `Route`). A `@MainActor` class
is implicitly `Sendable`, which is why a `Sendable` repository can hold the main-actor store.

**Q: Why is the store `@MainActor` and not an actor?**
SwiftData's `ModelContext` and `@Model` objects aren't `Sendable` and must be used on one
actor. For this template's small data set the main actor is the simplest correct choice; a
high-volume app would use a background `@ModelActor`.

**Q: How does observation work without Combine?**
The store broadcasts the full list through an `AsyncStream` after every write; view models
consume it with `for await` inside a `.task` that's cancelled on disappear (the stream
finishes on cancellation and releases the subscription).

**Q: The repository's `observeTasks()` is synchronous but the store is on the main actor —
how?**
It returns the `AsyncStream` immediately and registers the continuation inside a
`Task { @MainActor in … }`, so the protocol stays non-isolated while the store stays confined.

## SwiftUI & state

**Q: `@Observable` vs `ObservableObject`?**
`@Observable` removes `@Published` boilerplate and lets SwiftUI track only the properties a
view actually reads, reducing re-renders.

**Q: How does the create/edit form get two-way bindings from an `@Observable`?**
`@State` owns the view model; `@Bindable var vm = vm` in `body` vends `$vm.field` bindings.

**Q: Why model screen state as an enum?**
It makes illegal states unrepresentable and forces the view to handle loading/empty/loaded/
error explicitly.

**Q: How does the create sheet dismiss itself?**
The view model sets `didSave = true`; the view observes it with `.onChange` and calls the
environment `dismiss` action — the model never touches the view hierarchy.

**Q: How does changing the theme restyle the whole app?**
The theme is persisted to a store; `RootView` observes it and applies `preferredColorScheme`.
Both `RootView` and the Settings picker read the same source of truth.

## SwiftData & persistence

**Q: How do you unit-test persistence?**
An in-memory `ModelContainer` (`isStoredInMemoryOnly: true`) — fast, isolated, disk-free.

**Q: How would you move to Core Data?**
Write one new `TaskRepository` implementation backed by Core Data; the domain, UI, and tests
don't change. The concept mapping is in `ARCHITECTURE.md`.

**Q: Why not read `UserDefaults` directly in views?**
Preferences go through `SettingsStore` (behind `SettingsRepository`) so storage is swappable,
observable, and testable with an isolated suite.

## Testing

**Q: How do you test an async, stream-driven view model?**
Run it in a `Task`, poll the observable `state` with a `waitUntil` helper until it reaches the
expected case, then cancel. Stubs remove real delays so tests stay deterministic.

**Q: What makes the code so testable?**
Protocol-based dependencies everywhere — a `StubTaskService`, an `actor` fake repository, and
in-memory SwiftData let each layer be tested in isolation.

## Project/tooling

**Q: Deployment target vs SDK?**
iOS 17.0 is the *minimum* OS; the app is compiled against the latest SDK and runs on newer
simulators/devices.

**Q: Why one commit per phase with Conventional Commits?**
Readable history and a clear, reviewable increment per phase; the type/scope prefix also feeds
changelog tooling.
