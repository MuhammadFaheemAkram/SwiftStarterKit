# Learning Notes

A tour of every iOS/Swift concept the template demonstrates, grouped by topic, with pointers
to where each one lives in the code. Read alongside the per-phase summaries
(`PHASE_1_SUMMARY.md` … `PHASE_5_SUMMARY.md`) for the story of how it was built.

## Architecture

- **Layered clean architecture** — Feature → Domain → Data → Core, with a strict inward
  dependency rule. See [`ARCHITECTURE.md`](ARCHITECTURE.md).
- **Unidirectional data flow** — views send intents; state flows back from an observed store.
- **Single source of truth** — the SwiftData store; the network only feeds it
  (`TaskStore`, `TaskRepositoryImpl`).
- **Three data representations** — DTO / `@Model` / domain, joined by mappers (`TaskMapper`).
- **Composition root / DI** — `AppEnvironment` builds the graph and vends view models;
  everything depends on protocols.

## Observation & state

- **`@Observable`** (Observation framework) — replaces `ObservableObject`/`@Published` on
  view models, `Router`, and `AppEnvironment`. SwiftUI tracks only the properties a view reads.
- **`@State` / `@Bindable`** — `@State` owns a view model; `@Bindable` vends two-way bindings
  (`$viewModel.title` in `CreateTaskView`).
- **`@Environment(Type.self)`** — reading the injected `AppEnvironment`.
- **Explicit state machines** — `TasksState`, `TaskDetailState` enums with associated values
  make illegal states unrepresentable.

## Concurrency (Swift 6, strict)

- **`@MainActor`** on UI-facing types (view models, `Router`, stores).
- **`Sendable`** value types (`TaskItem`, `AppSettings`, `Route`, `AppError`, DTOs) and
  `Sendable` services/repositories/use cases.
- **`nonisolated` default isolation** — the target opts out of MainActor-by-default so the
  annotations above are explicit and teachable.
- **`async`/`await`, `Task`, `Task.sleep`** — throughout the data layer and view models.
- **`AsyncStream`** — store observation; returning a stream synchronously from a non-isolated
  protocol method and registering its continuation on the main actor.
- **`actor`** — the protocol-fake repository in `UseCaseTests`.
- **SwiftData isolation** — `ModelContext`/`@Model` aren't `Sendable`; `TaskStore` confines
  them to `@MainActor`.

## SwiftUI

- **`NavigationStack(path:)` + type-safe `Route`** + `navigationDestination(for:)` +
  `NavigationLink(value:)`.
- **`TabView` + `.tabItem`** (iOS 17-compatible) with `preferredColorScheme` applied app-wide.
- **Lists** — `.refreshable`, `.swipeActions`, a `.borderless` button inside a navigable row.
- **Forms** — `Form`, `LabeledContent`, `Picker` (segmented), multiline `TextField(axis:)`,
  `DatePicker` bound to an optional `Date` via a custom `Binding`.
- **Sheets** — `.sheet(isPresented:)` for create/edit; dismissal driven by a view-model
  `didSave` signal + `.onChange` + `@Environment(\.dismiss)`.
- **`ContentUnavailableView`** (iOS 17) for empty/not-found states.
- **`#Preview`** with `@Previewable @State`; previews backed by `AppEnvironment.preview()`.

## SwiftData

- **`@Model`, `@Attribute(.unique)`** — `TaskEntity`.
- **`ModelContainer` / `ModelContext`** — `ModelContainerFactory` (live + in-memory).
- **`FetchDescriptor`, `#Predicate`, `SortDescriptor`, `fetchCount`, `delete(model:)`**.
- **In-memory stores** for previews and tests (`isStoredInMemoryOnly: true`).
- **SwiftData → Core Data mapping** — see `ARCHITECTURE.md`.

## Networking (fake, swappable)

- **Protocol + fake** — `TaskService` / `FakeTaskService` backed by bundled JSON with
  simulated latency and an error toggle.
- **`Codable` + `JSONDecoder(.iso8601)`** — `TaskDTO`, `BundleJSON`.
- Structured so a real `URLSession` implementation is a drop-in replacement.

## Persistence of preferences

- **`UserDefaults` behind a store** — `SettingsStore`; views never read `UserDefaults`
  directly. Observed as `AppSettings` snapshots.

## Testing

- **Swift Testing** — `@Test`, `#expect`, `#require`, `#expect(throws:)`, async tests.
- **Protocol fakes**, **in-memory SwiftData**, **isolated `UserDefaults`**.
- **Testing async observation** with a `waitUntil` polling helper. See
  [`TESTING.md`](TESTING.md).

## Tooling

- **Conventional Commits**, one commit per phase.
- **GitHub Actions** build + test on a macOS runner (`.github/workflows/ios-ci.yml`).
- **File-system-synchronized Xcode groups** — the folder tree *is* the project structure.
