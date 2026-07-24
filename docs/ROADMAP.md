# Roadmap

The six build phases are complete — the template is a working, tested, documented base. This
roadmap lists directions it could grow, both as template improvements and as ideas for apps
built on top of it. None are required to use the template.

## Template infrastructure

- **Real networking seam** — ship an example `URLSessionTaskService` alongside the fake to
  demonstrate the swap without changing callers.
- **Background persistence** — a `@ModelActor` variant of the store for large data sets.
- **SwiftLint** — add a `.swiftlint.yml` and a CI lint step (kept out for now to stay
  dependency-free).
- **CI enhancements** — matrix across Xcode versions, code coverage upload, build caching,
  and a dynamic simulator-selection step so the destination isn't pinned.
- **Localization** — move user-facing strings to a String Catalog; the project already has
  `LOCALIZATION_PREFERS_STRING_CATALOGS`.
- **Accessibility pass** — audit VoiceOver labels, Dynamic Type at large sizes, and contrast.
- **Snapshot/UI tests** — add a UI-test target and snapshot tests for the design system.

## Feature ideas (to exercise the architecture)

- **Deep linking / state restoration** — extend the `Route` enum and restore the navigation
  path.
- **Search & filtering** — debounced search over tasks (a good place to use Combine for the
  continuous stream), and hide/show completed.
- **Notifications** — due-date reminders via `UserNotifications` + `BGTaskScheduler`.
- **Widgets** — a home-screen widget reading the same store.
- **Sync** — CloudKit or a real backend behind the existing repository protocol.
- **Charts** — a small Swift Charts summary of completion over time.

## Housekeeping

- Add real screenshots to `docs/SCREENSHOTS.md` and the README.
- Tag a `1.0.0` release once you adopt the template for a real app.
