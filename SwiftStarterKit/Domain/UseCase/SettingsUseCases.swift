//
//  SettingsUseCases.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation

/// Use cases for user preferences, mirroring the task use cases. Wired to features in
/// Phase 5 (Settings).

struct ObserveSettingsUseCase: Sendable {
    private let repository: any SettingsRepository
    init(repository: any SettingsRepository) { self.repository = repository }
    func callAsFunction() -> AsyncStream<AppSettings> { repository.observeSettings() }
}

struct UpdateThemeUseCase: Sendable {
    private let repository: any SettingsRepository
    init(repository: any SettingsRepository) { self.repository = repository }
    func callAsFunction(_ theme: AppTheme) async { await repository.updateTheme(theme) }
}
