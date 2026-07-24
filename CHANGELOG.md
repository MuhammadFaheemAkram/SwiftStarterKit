# Changelog

All notable changes to this project are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

The initial template was built in six phases (see `docs/PHASE_*_SUMMARY.md` for details).

### Added

- **Foundation** — Swift 6 / iOS 17 project configuration, the full layered folder
  structure, a reusable design system (`Theme` + components), the `AppEnvironment`
  composition root, type-safe `Route`/`Router` navigation, and the `TabView` app shell.
- **Data layer** — DTO / domain / SwiftData `@Model` representations with mappers, a
  protocol-based fake network layer (bundled JSON), a SwiftData store as the single source
  of truth, a `UserDefaults`-backed settings store, repository protocols + implementations,
  and use cases.
- **Tasks feature** — a list screen with completion toggle, pull-to-refresh,
  swipe-to-delete, and explicit loading/empty/error states, observing the store and seeding
  on first launch.
- **Task detail + create/edit** — a detail screen and a validated create/edit form (reused
  for both modes), delete-with-confirmation, and full navigation/sheet wiring.
- **Settings** — an appearance picker that drives `preferredColorScheme` app-wide, a
  "Reset demo data" action, and an About section; preferences persist immediately.
- **Tests** — a Swift Testing suite (33 tests across 9 suites) covering the store,
  repositories, use cases, mappers, and all feature view models.
- **Docs & CI** — architecture, testing, template-usage, learning, interview, and roadmap
  docs; GitHub issue/PR templates; and a GitHub Actions iOS build+test workflow.

[Unreleased]: https://github.com/your-org/SwiftStarterKit
