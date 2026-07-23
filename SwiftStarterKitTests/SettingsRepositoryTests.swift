//
//  SettingsRepositoryTests.swift
//  SwiftStarterKitTests
//
//  Created by BitFuse on 24/07/2026.
//

import Testing
import Foundation
@testable import SwiftStarterKit

/// Verifies the settings repository persists the theme and emits changes. Each test uses
/// an isolated `UserDefaults` suite so runs don't interfere with each other.
@MainActor
struct SettingsRepositoryTests {

    private func makeRepo() -> (repo: SettingsRepositoryImpl, defaults: UserDefaults) {
        let defaults = UserDefaults(suiteName: "test.settings.\(UUID().uuidString)")!
        return (SettingsRepositoryImpl(store: SettingsStore(defaults: defaults)), defaults)
    }

    @Test func defaultThemeIsSystem() async {
        let (repo, _) = makeRepo()
        var iterator = repo.observeSettings().makeAsyncIterator()
        #expect(await iterator.next()?.theme == .system)
    }

    @Test func updateThemePersistsAndEmits() async {
        let (repo, defaults) = makeRepo()
        var iterator = repo.observeSettings().makeAsyncIterator()
        _ = await iterator.next()   // consume the initial .system snapshot

        await repo.updateTheme(.dark)

        #expect(await iterator.next()?.theme == .dark)
        #expect(defaults.string(forKey: "settings.theme") == "dark")
    }
}
