## Summary

Briefly describe what this PR changes and why.

## Type of change

- [ ] Bug fix
- [ ] New feature
- [ ] Refactor
- [ ] Documentation
- [ ] Tests / CI

## Checklist

- [ ] The project builds (`xcodebuild build -scheme SwiftStarterKit`).
- [ ] Tests pass (`xcodebuild test -scheme SwiftStarterKit`, or Cmd+U).
- [ ] Added/updated tests for the change where it makes sense.
- [ ] Followed the architecture in `docs/ARCHITECTURE.md` (views stateless, view models
      `@MainActor @Observable`, logic in use cases, data behind repository protocols).
- [ ] Domain layer stays framework-free; UI types `@MainActor`, value types `Sendable`.
- [ ] Commits follow Conventional Commits.
- [ ] Updated docs if behavior or public API changed.

## How was this tested?

Describe manual and/or automated testing.
