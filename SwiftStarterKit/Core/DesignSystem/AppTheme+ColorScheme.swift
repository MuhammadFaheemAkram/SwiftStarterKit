//
//  AppTheme+ColorScheme.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import SwiftUI

/// Maps the framework-free domain `AppTheme` to SwiftUI's `ColorScheme?`. Living in the
/// design-system (UI) layer keeps the domain model free of SwiftUI, while giving views a
/// value to hand to `.preferredColorScheme`.
extension AppTheme {
    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}
