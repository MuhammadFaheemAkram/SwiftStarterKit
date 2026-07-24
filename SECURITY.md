# Security Policy

SwiftStarterKit is a client-side starter template with no backend; it ships a *fake* network
layer and stores data locally with SwiftData and `UserDefaults`. Still, we take security
seriously and welcome reports.

## Supported versions

The template tracks the latest commit on `main`. Fixes are applied there.

## Reporting a vulnerability

Please **do not** open a public issue for security problems. Instead:

- Use GitHub's **private vulnerability reporting** ("Report a vulnerability" under the
  repository's *Security* tab), or
- Email the maintainer at `<your-security-contact@example.com>` (replace with your address
  when you adopt this template).

Include a description, reproduction steps, and the affected version/commit. We aim to
acknowledge reports within a few days and will keep you updated on remediation.

## Scope notes for adopters

When you build a real app on this template, revisit security for anything you add:
replacing the fake service with a real API (transport security, auth token storage in the
Keychain — not `UserDefaults`), input validation, and any third-party dependencies.
