# Phase 4 — Create / Edit + Detail

## Phase Goal

Complete the Tasks CRUD loop: a detail screen, a validated create/edit form reused for both modes, and a confirmed delete — all wired through type-safe navigation and sheets. This phase exercises the mutation side of the architecture (add / update / delete) and the two-way binding story, closing the gap left by the read-only list in Phase 3.

## What Was Implemented

- **Task Detail** — `TaskDetailState` (loading / loaded / notFound), `TaskDetailViewModel` (observes the store and resolves the task by id, so edits appear live and a deletion flips to `notFound`), and `TaskDetailView` (title, notes, status, due date, created/updated timestamps; Edit + Delete).
- **Create / Edit** — `CreateTaskViewModel` (one model for both modes: title validation, optional due date, completed toggle, `isSaving`, and a one-shot `didSave` dismiss signal) and `CreateTaskView` (a `Form` presented as a sheet).
- **Delete with confirmation** — a reusable `destructiveConfirmation` design-system helper wrapping `confirmationDialog`.
- **Navigation & sheets** — the Tasks list gained a `+` toolbar button presenting the create sheet; rows push the real `TaskDetailView`; the detail's Edit button presents the create sheet in edit mode.
- **DI** — `AppEnvironment.makeTaskDetailViewModel(taskID:)` and `makeCreateTaskViewModel(editing:)` factories.
- **Tests** — `CreateTaskViewModelTests` (empty/whitespace validation, create-saves, edit prefills, edit-updates-without-duplicating) and `TaskDetailViewModelTests` (loads by id, delete → notFound). Suite is now **30 tests in 8 suites**.

## iOS / Swift Concepts Demonstrated

- **`@Bindable`** — deriving two-way bindings (`$viewModel.title`) from an `@Observable` view model owned via `@State`.
- **Custom `Binding`s** — bridging an optional `Date?` to a `Toggle` + `DatePicker`.
- **One view model, two modes** — an optional "editing" task selects create vs. update at the use-case level.
- **Effect-style dismissal** — the view model exposes `didSave`; the view reacts with `.onChange` and calls `@Environment(\.dismiss)`.
- **Sheets & type-safe push navigation together** — `.sheet(isPresented:)` for create/edit; `navigationDestination(for: Route.self)` for detail.
- **`confirmationDialog`** for a destructive action, extracted into a reusable modifier.
- **`Form`, `LabeledContent`, multiline `TextField(axis:)`** — idiomatic detail/form building blocks.
- **Live detail via observation** — the detail screen observes the same store as the list, so there's a single source of truth.

## Data Flow

```
Tasks list ──(＋)──▶ .sheet ─▶ CreateTaskView ─▶ CreateTaskViewModel.save()
                                                     └─ AddTaskUseCase ─▶ repository ─▶ store
row tap ─▶ Route.taskDetail(id) ─▶ TaskDetailView ─▶ TaskDetailViewModel
                                                     ├─ observeTasks() ← store (live)
                                                     ├─ Edit ─▶ .sheet ─▶ CreateTaskView (edit) ─▶ UpdateTaskUseCase
                                                     └─ Delete ─▶ confirm ─▶ DeleteTaskUseCase ─▶ store ─▶ dismiss
every store write broadcasts → list AND detail update automatically.
```

## Important Files Added

| Path | Purpose |
|---|---|
| `Core/DesignSystem/Components/ConfirmationDialog.swift` | `destructiveConfirmation` reusable modifier. |
| `Feature/TaskDetail/TaskDetailState.swift` | Detail screen state enum. |
| `Feature/TaskDetail/TaskDetailViewModel.swift` | Observes the store by id; delete. |
| `Feature/TaskDetail/TaskDetailView.swift` | Detail UI + Edit/Delete. |
| `Feature/CreateTask/CreateTaskViewModel.swift` | Validated create/edit form model. |
| `Feature/CreateTask/CreateTaskView.swift` | The create/edit sheet. |
| `SwiftStarterKitTests/CreateTaskViewModelTests.swift` | Validation + create/edit tests. |
| `SwiftStarterKitTests/TaskDetailViewModelTests.swift` | Detail load + delete tests. |

## Important Types Added

- **`CreateTaskViewModel`** (`@MainActor @Observable`) — the only place that knows the create-vs-edit rule and title validation; keeps that logic out of the view.
- **`TaskDetailViewModel`** (`@MainActor @Observable`) — resolves and watches one task from the store; deletes.
- **`TaskDetailState`** (`enum`) — the detail screen's contract, including the deleted (`notFound`) case.
- **`destructiveConfirmation`** (`View` extension) — a design-system affordance reused for delete (and reset-demo-data in Phase 5).

## Folder Structure Changes

`Feature/TaskDetail/` and `Feature/CreateTask/` went from scaffolds to full features (State/ViewModel/View, minus a state enum for the form). No new top-level folders.

## Interview Notes

- **Why one view model for create and edit?** The screens are identical except for initial values and which use case runs; a single model avoids duplication and keeps validation in one place. An optional `editingTask` chooses `AddTaskUseCase` vs. `UpdateTaskUseCase`.
- **How does the form get two-way bindings from an `@Observable`?** `@State` owns the model; `@Bindable var vm = vm` in `body` vends `$vm.field` bindings. (`@Observable` replaces `@Published`; `@Bindable` replaces the old `$`-on-`ObservableObject`.)
- **How do you bind a `DatePicker` to an optional date?** A computed `Binding` maps `Date?` ↔ the picker: a toggle sets/clears it, the picker edits the non-nil value.
- **How does the sheet dismiss itself on success?** The model sets `didSave = true`; the view watches it with `.onChange` and calls the environment `dismiss` action — the model never touches the view hierarchy.
- **Why does the detail screen observe the store instead of taking a snapshot?** Single source of truth: an edit or deletion made anywhere flows back through the same `AsyncStream`, so the detail can't show stale data.
- **Why validate in the view model, not the view?** Business rules belong out of the view so they're reusable and unit-testable — `CreateTaskViewModelTests` asserts the empty-title rule with no UI involved.

## Learning Checklist

- [x] Build a validated form with an `@Observable` view model and `@Bindable`
- [x] Reuse one screen/model for create and edit
- [x] Bind a `DatePicker` to an optional `Date` via a custom `Binding`
- [x] Signal view dismissal from the model (`didSave` + `.onChange` + `dismiss`)
- [x] Combine sheet presentation with type-safe push navigation
- [x] Add a confirmed destructive action as a reusable modifier
- [x] Keep a detail screen live by observing the store
- [x] Unit-test validation and create/edit/delete paths
- [ ] Wire the Settings screen and appearance switching (Phase 5)

## Future Improvements

- Live-clear the title error as the user types (currently validated on save).
- Surface save failures more prominently (inline `saveError` is shown; a toast/alert could be added).
- Add field-level validation for other fields as the model grows.
