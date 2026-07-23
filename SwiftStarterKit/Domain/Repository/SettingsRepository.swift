//
//  SettingsRepository.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation

/// Domain-owned contract for user preferences. Settings are observed as a stream so the
/// UI updates immediately when a preference changes.
protocol SettingsRepository: Sendable {
    func observeSettings() -> AsyncStream<AppSettings>
    func updateTheme(_ theme: AppTheme) async
}
