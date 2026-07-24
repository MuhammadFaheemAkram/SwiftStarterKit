# Testing

SwiftStarterKit uses **Swift Testing** (`@Test`, `#expect`, `#require`) with protocol-based
fakes. Tests run at every layer so the template shows *how* to test each one. The suite is
**33 tests across 9 suites** and runs in well under a second (the only intentional delay, the
fake service's 600 ms latency, is bypassed in most tests via a stub).

## Running the tests

In Xcode press **Cmd+U**, or from the command line:

```bash
xcodebuild test -scheme SwiftStarterKit -destination 'platform=iOS Simulator,name=iPhone 16'
```

CI runs the same command on every push and pull request (`.github/workflows/ios-ci.yml`).

## The test target

`SwiftStarterKitTests` is a unit-test target hosted in the app (`TEST_HOST`), which lets tests
`@testable import SwiftStarterKit` and reach internal types. The app target has
`ENABLE_TESTABILITY = YES` in Debug. A shared scheme (`SwiftStarterKit.xcscheme`) wires the
test target into the Test action so `xcodebuild test` and CI work out of the box.

## What's covered

| Suite | Layer | What it verifies |
|---|---|---|
| `MapperTests` | Data | DTO→domain and entity↔domain conversions, immutable-field preservation |
| `TaskStoreTests` | Core/Persistence | CRUD + `AsyncStream` observation against an in-memory container |
| `TaskRepositoryTests` | Data | `seedIfNeeded` (+ idempotency), CRUD, `resetDemoData`, error propagation |
| `SettingsRepositoryTests` | Data | theme persists to `UserDefaults` and emits |
| `UseCaseTests` | Domain | use cases forward to the repository (protocol `actor` fake) |
| `TasksViewModelTests` | Feature | loading→loaded, loading→error, empty, toggle, delete |
| `CreateTaskViewModelTests` | Feature | title validation, create-saves, edit prefills, edit-updates |
| `TaskDetailViewModelTests` | Feature | resolves a task by id, delete → `notFound` |
| `SettingsViewModelTests` | Feature | default theme, set-theme persists+emits, reset re-seeds |

## Key techniques

- **In-memory SwiftData** — `ModelContainerFactory.inMemory()` gives each test an isolated,
  disk-free store, so persistence tests are fast and don't leak state.
- **Protocol fakes** — `StubTaskService` (a delay-free `TaskService`) and, in `UseCaseTests`,
  an `actor` conforming to `TaskRepository`. Depending on protocols is what makes this easy.
- **Isolated `UserDefaults`** — settings tests use `UserDefaults(suiteName:)` with a unique
  name so runs never interfere.
- **Testing async observation** — view models expose read-only `state` and run an infinite
  `for await` observation loop. Tests run the view model in a `Task`, then poll `state` with
  the `waitUntil(_:)` helper (in `TestSupport.swift`) until it reaches the expected case, and
  cancel the task at the end.

```swift
let run = Task { await viewModel.start() }
try await waitUntil {
    if case .loaded(let tasks) = viewModel.state { return tasks.count == 2 }
    return false
}
run.cancel()
```

## Adding a test

1. Put shared fakes/helpers in `TestSupport.swift`.
2. Prefer testing through the real repository + in-memory store when you want an integration
   check, or a protocol fake when you want to isolate a single unit.
3. Mark suites that touch the store or a view model `@MainActor`.
4. Keep tests deterministic — avoid real delays; use stubs.
