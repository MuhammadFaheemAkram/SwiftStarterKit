//
//  SettingsStore.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation

/// Persists simple preferences in `UserDefaults` (the storage that backs `@AppStorage`)
/// and broadcasts changes as `AppSettings` snapshots. Views never read `UserDefaults`
/// directly — they observe through the settings repository — and injecting a custom
/// `UserDefaults` suite makes the store fully testable.
@MainActor
final class SettingsStore {
    private let defaults: UserDefaults
    private var observers: [UUID: AsyncStream<AppSettings>.Continuation] = [:]

    private enum Key {
        static let theme = "settings.theme"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func register(_ continuation: AsyncStream<AppSettings>.Continuation) {
        let id = UUID()
        observers[id] = continuation
        continuation.yield(current())
        continuation.onTermination = { [weak self] _ in
            Task { @MainActor in self?.observers[id] = nil }
        }
    }

    func observe() -> AsyncStream<AppSettings> {
        let (stream, continuation) = AsyncStream.makeStream(of: AppSettings.self)
        register(continuation)
        return stream
    }

    func current() -> AppSettings {
        let rawTheme = defaults.string(forKey: Key.theme) ?? ""
        return AppSettings(theme: AppTheme(rawValue: rawTheme) ?? .system)
    }

    func updateTheme(_ theme: AppTheme) {
        defaults.set(theme.rawValue, forKey: Key.theme)
        broadcast()
    }

    private func broadcast() {
        let snapshot = current()
        for continuation in observers.values {
            continuation.yield(snapshot)
        }
    }
}
