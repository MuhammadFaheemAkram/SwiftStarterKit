//
//  SettingsRepositoryImpl.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation

/// Concrete `SettingsRepository` delegating to the `SettingsStore`. Thin by design — it
/// exists so the domain depends on an abstraction while the storage mechanism
/// (`UserDefaults`) stays hidden and swappable.
final class SettingsRepositoryImpl: SettingsRepository {
    private let store: SettingsStore

    init(store: SettingsStore) {
        self.store = store
    }

    func observeSettings() -> AsyncStream<AppSettings> {
        let store = self.store
        return AsyncStream { continuation in
            Task { @MainActor in
                store.register(continuation)
            }
        }
    }

    func updateTheme(_ theme: AppTheme) async {
        await store.updateTheme(theme)
    }
}
