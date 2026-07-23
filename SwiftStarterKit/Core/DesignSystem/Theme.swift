//
//  Theme.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import SwiftUI
import UIKit

/// Central design tokens. Components and features read spacing, radius, color, and
/// typography from here instead of hardcoding values, so the whole app can be restyled
/// from one place. System colors are used so light/dark adapt automatically and the
/// type ramp stays Dynamic Type friendly.
enum Theme {
    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
    }

    enum Radius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 20
    }

    enum Colors {
        static let accent = Color.accentColor
        static let background = Color(uiColor: .systemBackground)
        static let secondaryBackground = Color(uiColor: .secondarySystemBackground)
        static let primaryText = Color.primary
        static let secondaryText = Color.secondary
        static let separator = Color(uiColor: .separator)
        static let error = Color.red
    }

    enum Typography {
        static let title = Font.title2.weight(.semibold)
        static let headline = Font.headline
        static let body = Font.body
        static let caption = Font.caption
    }
}
