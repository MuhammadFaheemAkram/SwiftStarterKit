//
//  SettingsViewModel.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation
import Observation
import os

/// Drives the Settings screen. It observes the settings store so the selected theme
/// stays in sync (even if changed elsewhere), applies theme changes immediately, and
/// re-seeds demo data on request. All work goes through use cases.
@MainActor
@Observable
final class SettingsViewModel {
    private(set) var theme: AppTheme = .system
    private(set) var isResetting = false

    private let observeSettings: ObserveSettingsUseCase
    private let updateThemeUseCase: UpdateThemeUseCase
    private let resetDemoDataUseCase: ResetDemoDataUseCase

    init(
        observeSettings: ObserveSettingsUseCase,
        updateTheme: UpdateThemeUseCase,
        resetDemoData: ResetDemoDataUseCase
    ) {
        self.observeSettings = observeSettings
        self.updateThemeUseCase = updateTheme
        self.resetDemoDataUseCase = resetDemoData
    }

    func start() async {
        for await settings in observeSettings() {
            theme = settings.theme
        }
    }

    func setTheme(_ newTheme: AppTheme) async {
        await updateThemeUseCase(newTheme)
    }

    func resetDemoData() async {
        isResetting = true
        defer { isResetting = false }
        do {
            try await resetDemoDataUseCase()
        } catch {
            AppLog.ui.error("Failed to reset demo data: \(String(describing: error))")
        }
    }
}
