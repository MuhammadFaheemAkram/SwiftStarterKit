//
//  AppSettings.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation

/// User-selectable appearance. Kept framework-free (no SwiftUI import in the domain);
/// the UI layer maps it to `ColorScheme` in Phase 5.
enum AppTheme: String, CaseIterable, Sendable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }
}

/// Aggregate of persisted user preferences. A `Sendable` value type observed by the UI.
struct AppSettings: Sendable, Equatable {
    var theme: AppTheme = .system
}
