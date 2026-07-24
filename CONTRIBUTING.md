# Contributing to SwiftStarterKit

Thanks for your interest! SwiftStarterKit is a learning-oriented starter template, so
contributions that improve clarity, correctness, documentation, or the reusability of the
architecture are especially welcome.

## Getting set up

- **Xcode 16+** (developed on Xcode 26), **iOS 17+** deployment target, **Swift 6** language mode.
- Open `SwiftStarterKit.xcodeproj` and build/run the `SwiftStarterKit` scheme, or use the CLI:

```bash
xcodebuild build -scheme SwiftStarterKit -destination 'platform=iOS Simulator,name=iPhone 16'
```

## Running the tests

Run in Xcode with **Cmd+U**, or:

```bash
xcodebuild test -scheme SwiftStarterKit -destination 'platform=iOS Simulator,name=iPhone 16'
```

All tests must pass before a PR is merged; CI runs them on every push and pull request.

## Architecture & code style

- Follow the layering described in [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md): views are
  stateless, view models are `@MainActor @Observable`, business logic lives in use cases, and
  data sources hide behind repository protocols.
- Keep the domain layer framework-free (`Sendable` value types, no SwiftUI/SwiftData imports).
- Mark UI-facing types `@MainActor`; make shared value types `Sendable`.
- Add comments to explain *why* (architecture decisions), not to narrate obvious code.
- Match the existing file header format: `// Created by BitFuse on DD/MM/YYYY.`
- Add tests for new behavior — see [`docs/TESTING.md`](docs/TESTING.md).

## Commits & pull requests

- Use [Conventional Commits](https://www.conventionalcommits.org/): `feat(scope): …`,
  `fix(scope): …`, `docs(scope): …`, `test(scope): …`, `refactor(scope): …`.
- Keep pull requests focused; fill out the PR template.
- Describe the change, the reasoning, and how you tested it.

## Reporting bugs / requesting features

Open an issue using the provided templates. For security issues, see
[`SECURITY.md`](SECURITY.md) instead of filing a public issue.
