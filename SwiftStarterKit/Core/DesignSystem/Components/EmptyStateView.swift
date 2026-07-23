//
//  EmptyStateView.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import SwiftUI

/// Reusable empty state built on `ContentUnavailableView` (iOS 17+). Used when a screen
/// loads successfully but has no data to show.
struct EmptyStateView: View {
    let systemImage: String
    let title: String
    var message: String? = nil

    var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: systemImage)
        } description: {
            if let message {
                Text(message)
            }
        }
    }
}

#Preview {
    EmptyStateView(
        systemImage: "checklist",
        title: "No Tasks Yet",
        message: "Tap + to create your first task."
    )
}
