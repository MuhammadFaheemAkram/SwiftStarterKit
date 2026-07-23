//
//  AppCard.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import SwiftUI

/// Rounded surface that groups related content with consistent padding and an adaptive
/// background. Generic over its content so any view can be wrapped in a card.
struct AppCard<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                Theme.Colors.secondaryBackground,
                in: RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous)
            )
    }
}

#Preview {
    AppCard {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Card title")
                .font(Theme.Typography.headline)
            Text("Supporting text inside a reusable card surface.")
                .font(Theme.Typography.body)
                .foregroundStyle(Theme.Colors.secondaryText)
        }
    }
    .padding()
}
