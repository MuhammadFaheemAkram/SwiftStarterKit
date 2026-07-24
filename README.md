# SwiftStarterKit

> A reusable, open-source **iOS clean-architecture starter template** — SwiftUI, Swift 6, iOS 17+.

SwiftStarterKit is **not a product app**. It is a base you clone to start a new app: all the plumbing (layered architecture, protocol-based dependency injection, SwiftData persistence, a swappable fake network layer, type-safe navigation, a design system, testing, and CI) is wired up, and a single small sample feature — **Tasks** — proves the template works end to end through every layer.

To start a real app: clone it, rename it, delete the sample `Tasks`/`TaskDetail`/`CreateTask` feature folders, and build on top of the architecture that remains. (`docs/TEMPLATE_USAGE.md` documents the exact steps — added in Phase 6.)

---

## Features

The sample **Tasks** feature (built across later phases) demonstrates: a list with completion toggle, pull-to-refresh and swipe-to-delete; a detail screen; a validated create/edit form; delete confirmation; and a settings screen with appearance switching and demo-data reset — all persisted with SwiftData and seeded from a fake API.

## Tech Stack

| Area | Choice |
|---|---|
| Language | Swift 6 (Swift 6 language mode, strict concurrency) |
| Min deployment | iOS 17.0 |
| Toolchain | Xcode 16+ (developed on Xcode 26) |
| UI | SwiftUI |
| State / observation | Observation (`@Observable`, `@State`, `@Environment`) |
| Concurrency | `async/await`, `Task`, `AsyncStream`, actors |
| Persistence | SwiftData (`@Model`) |
| Preferences | `@AppStorage` behind a settings store |
| Dependency injection | Protocol-based constructor injection + a single composition root (`AppEnvironment`) |
| Networking | Protocol service + bundled JSON fake (swappable for `URLSession`) |
| Navigation | `NavigationStack` + type-safe `Route` enum |
| Testing | Swift Testing (`@Test`, `#expect`) with protocol fakes |

## Architecture

A layered, unidirectional design. Dependencies point **inward** toward the domain; outer layers depend on protocols, never on concrete implementations.

```
┌──────────────────────────────────────────────────────────────┐
│  Feature (SwiftUI View + @Observable ViewModel + State enum)   │  UI
├──────────────────────────────────────────────────────────────┤
│  Domain (UseCases, Repository protocols, Model value types)    │  Business rules
├──────────────────────────────────────────────────────────────┤
│  Data (Repository implementations, Mappers)                    │  Wiring
├──────────────────────────────────────────────────────────────┤
│  Core (Networking, Persistence/SwiftData, Storage, Design      │  Infrastructure
│        System, Navigation, Common)                             │
└──────────────────────────────────────────────────────────────┘
                 ▲  composed by  ▼
              DI/AppEnvironment (composition root)
```

### Data flow

```
        intent (method call)
SwiftUI View ─────────────▶ @Observable ViewModel ─▶ UseCase ─▶ Repository (protocol)
     ▲                                                              │
     │                                            ┌─────────────────┴─────────────────┐
     │                                            ▼                                    ▼
     │                                   Fake/Real Service                     SwiftData Store
     │                                   (bundled JSON / URLSession)           (source of truth)
     │                                            │                                    │
     │                                            └────── seeds ──────▶ ───────────────┘
     │                                                                                 │
     └────────────── observes state ◀── AsyncStream of domain models ◀─────────────────┘
```

The network layer never drives the UI directly. The **SwiftData store is the single source of truth**; the UI observes it, and the fake/real service only writes into it (e.g. seeding on first launch). This keeps the app offline-capable.

## Folder Structure

```
SwiftStarterKit/
├── App/            @main entry point + RootView (TabView host)
├── Core/
│   ├── Common/         AppError, AppLogger, shared helpers
│   ├── DesignSystem/   Theme tokens + reusable components
│   ├── Networking/     API service protocols + fake impl + DTOs      (Phase 2)
│   ├── Persistence/    SwiftData ModelContainer, @Model, store        (Phase 2)
│   ├── Storage/        SettingsStore (@AppStorage)                    (Phase 2)
│   └── Navigation/     Route enum + Router
├── Domain/
│   ├── Model/          Sendable domain value types                    (Phase 2)
│   ├── Repository/     repository protocols                           (Phase 2)
│   └── UseCase/        one type per business action              (Phase 2 & 4)
├── Data/
│   ├── Mapper/         DTO↔Domain, @Model↔Domain                      (Phase 2)
│   └── Repository/     repository implementations                     (Phase 2)
├── Feature/
│   ├── Tasks/          list feature                                   (Phase 3)
│   ├── TaskDetail/     detail feature                                 (Phase 4)
│   ├── CreateTask/     create/edit feature                            (Phase 4)
│   └── Settings/       settings feature                               (Phase 5)
└── DI/
    └── AppEnvironment.swift   composition root
```

The Xcode project uses **file-system-synchronized groups**, so the on-disk folder layout *is* the project structure — no manual project-file bookkeeping when adding files.

## Getting Started

```bash
open SwiftStarterKit.xcodeproj
```

Select an iOS 17+ simulator (or device) and run. Or from the command line:

```bash
xcodebuild build -scheme SwiftStarterKit -destination 'platform=iOS Simulator,name=iPhone 17'
```

The app runs fully offline; demo data is seeded locally (from Phase 2 onward).

## Persistence: SwiftData → Core Data note

The persistence layer is intentionally thin and hidden behind a repository protocol, so it can be swapped. The SwiftData concepts map to Core Data as follows:

| SwiftData | Core Data equivalent |
|---|---|
| `@Model` class | `NSManagedObject` subclass / entity |
| `ModelContainer` | `NSPersistentContainer` |
| `ModelContext` | `NSManagedObjectContext` |
| `@Query` / `FetchDescriptor` | `NSFetchRequest` |
| `context.insert` / `context.delete` | `context.insert` / `context.delete` |

Because the app depends only on the `TaskRepository` protocol and domain models (not on SwiftData types), replacing SwiftData with a Core Data implementation means writing one new repository — no changes in the domain, UI, or tests.

## Testing

Swift Testing with protocol-based fakes. The suite (**33 tests across 9 suites**) covers the SwiftData store (in-memory container), the task and settings repositories, the use cases (via a protocol fake), the mappers, and the `Tasks`/`CreateTask`/`TaskDetail`/`Settings` view models (state transitions, validation, create/edit, delete, theme persistence, reset).

Run the tests in Xcode with **Cmd+U**, or from the command line:

```bash
xcodebuild test -scheme SwiftStarterKit -destination 'platform=iOS Simulator,name=iPhone 17'
```

## Documentation

Learning-oriented docs live in [`docs/`](docs/): a `PHASE_X_SUMMARY.md` per phase, plus `ARCHITECTURE.md`, `TESTING.md`, `TEMPLATE_USAGE.md`, `LEARNING_NOTES.md`, and `INTERVIEW_NOTES.md` (finalized in Phase 6).

- [Phase 1 Summary](docs/PHASE_1_SUMMARY.md)
- [Phase 2 Summary](docs/PHASE_2_SUMMARY.md)
- [Phase 3 Summary](docs/PHASE_3_SUMMARY.md)
- [Phase 4 Summary](docs/PHASE_4_SUMMARY.md)
- [Phase 5 Summary](docs/PHASE_5_SUMMARY.md)

## Build Status (by phase)

- [x] **Phase 1 — Foundation:** project config, folder structure, design system, DI, navigation, TabView shell.
- [x] **Phase 2 — Core data layer + repositories:** DTOs/domain/mappers, fake API, SwiftData store, repositories, use cases, DI wiring, and a 19-test suite.
- [x] **Phase 3 — Tasks feature (list):** `TasksViewModel` + `TasksState`, list with completion toggle, pull-to-refresh, swipe-to-delete, and loading/empty/error states; observes the store and seeds on first launch.
- [x] **Phase 4 — Create/Edit + Detail:** task detail screen, a validated create/edit form (reused for both modes), delete-with-confirmation, and `+`/row/edit navigation & sheet wiring.
- [x] **Phase 5 — Settings:** appearance picker driving `preferredColorScheme` app-wide, "Reset demo data" (re-seed) with confirmation, and an About section; settings persist immediately.
- [ ] Phase 6 — Documentation & CI

## License

MIT (added in Phase 6).
