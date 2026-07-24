# Phase 5 — Settings

## Phase Goal

Wire the second tab end to end: a Settings screen that changes the app's appearance, resets the sample data, and shows an About section — all persisted immediately and observed as the single source of truth. This phase closes the loop on the settings half of the data layer (built in Phase 2) and shows how an app-global concern (theme) flows from a store to every screen.

## What Was Implemented

- **`SettingsViewModel`** (`@MainActor @Observable`) — observes the settings store for the current theme, applies theme changes via `UpdateThemeUseCase`, and re-seeds via `ResetDemoDataUseCase` (with an `isResetting` flag).
- **`SettingsView`** — a `Form` with: a segmented **Appearance** picker (System / Light / Dark), a **Reset Demo Data** button guarded by the `destructiveConfirmation` helper, and an **About** section reading name/version from the bundle.
- **App-wide appearance** — `RootView` observes the settings store and applies `.preferredColorScheme(theme.colorScheme)`, so a change on the Settings tab restyles the whole app immediately.
- **`AppTheme.colorScheme`** — a UI-layer extension mapping the framework-free domain theme to SwiftUI's `ColorScheme?`.
- **`AppInfo`** — reads `CFBundleName` / version / build so the About section isn't hardcoded.
- **DI** — `AppEnvironment.makeSettingsViewModel()` factory.
- **Tests** — `SettingsViewModelTests` (observes default theme, set-theme persists + emits, reset re-seeds). Suite is now **33 tests in 9 suites**.

## iOS / Swift Concepts Demonstrated

- **App-global state from a store** — two independent observers (RootView for appearance, SettingsView for the picker) watch the same `AsyncStream`; a single write updates both.
- **`preferredColorScheme`** driven by persisted, observed state rather than a local toggle.
- **`Picker` bound to an `@Observable`** via a custom `Binding` that dispatches an async update.
- **Keeping the domain framework-free** — `AppTheme` has no SwiftUI import; the `ColorScheme` mapping lives in the UI layer.
- **`Form` + `LabeledContent`** for a settings/about layout; segmented `Picker` styling.
- **Reusing a design-system affordance** — the same `destructiveConfirmation` used for delete now guards "reset".
- **Reading bundle metadata** with safe fallbacks.

## Data Flow

```
SettingsView picker ─▶ SettingsViewModel.setTheme() ─▶ UpdateThemeUseCase ─▶ SettingsRepository ─▶ SettingsStore
                                                                                        │ (UserDefaults write + broadcast)
                          ┌─────────────────────────────────────────────────────────────┤
                          ▼                                                               ▼
          RootView.observeSettings → .preferredColorScheme       SettingsViewModel.observeSettings → picker selection

Reset Demo Data ─▶ SettingsViewModel.resetDemoData() ─▶ ResetDemoDataUseCase ─▶ TaskRepository ─▶ store.replaceAll
                   (Tasks list, observing the same store, updates automatically)
```

## Important Files Added

| Path | Purpose |
|---|---|
| `Feature/Settings/SettingsViewModel.swift` | Observe theme, update theme, reset demo data. |
| `Core/DesignSystem/AppTheme+ColorScheme.swift` | Domain theme → SwiftUI `ColorScheme?`. |
| `Core/Common/AppInfo.swift` | Bundle name/version/build for About. |
| `SwiftStarterKitTests/SettingsViewModelTests.swift` | Settings view-model tests. |

(`SettingsView` and `RootView` were fleshed out from their placeholders.)

## Important Types Added

- **`SettingsViewModel`** (`@MainActor @Observable`) — the settings feature's brain; the only place theme changes and demo resets are coordinated.
- **`AppInfo`** (`enum`, `Core/Common/`) — a tiny facade over the bundle's Info dictionary.
- **`AppTheme.colorScheme`** (extension, `Core/DesignSystem/`) — the UI-layer bridge that keeps the domain clean.

## Folder Structure Changes

`Feature/Settings/` gained its view model (view already existed as a placeholder). No new top-level folders.

## Interview Notes

- **How does changing the theme on the Settings tab restyle the whole app?** The theme is persisted to a store; `RootView` observes that store and applies `preferredColorScheme`. Nothing is passed between tabs — both read the same source of truth.
- **Why keep `AppTheme` free of SwiftUI?** The domain shouldn't depend on the UI framework; the `ColorScheme` mapping is an extension in the design-system layer, so the domain stays portable and testable.
- **Do settings persist immediately?** Yes — `UpdateThemeUseCase` writes to `UserDefaults` synchronously in the store, then broadcasts; the test asserts both the emitted value and the stored key.
- **Why a view model for such a simple screen?** Consistency and testability: the same `View → ViewModel → UseCase → Repository` seam applies, and reset/observe logic is unit-tested without the UI.
- **What does "Reset Demo Data" actually do?** It runs `ResetDemoDataUseCase`, which re-fetches from the service and replaces the store; because the Tasks list observes that store, it refreshes on its own.

## Learning Checklist

- [x] Drive `preferredColorScheme` from persisted, observed state
- [x] Share one store between multiple observers (root + feature)
- [x] Bind a `Picker` to an `@Observable` via a custom `Binding`
- [x] Keep the domain framework-free and map to SwiftUI in the UI layer
- [x] Read bundle metadata for an About section
- [x] Reuse a destructive-confirmation affordance
- [x] Unit-test settings persistence and reset
- [ ] Finalize docs, CI, and template-usage guide (Phase 6)

## Future Improvements

- Add more preferences (e.g. default sort, notifications) behind the same store.
- Offer a per-screen appearance override, or accent-color selection.
- Show a confirmation/toast after a successful reset.
