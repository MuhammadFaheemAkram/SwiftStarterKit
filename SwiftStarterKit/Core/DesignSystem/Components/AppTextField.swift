//
//  AppTextField.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import SwiftUI

/// Labeled text field with an optional inline validation error. Used by the sample
/// create/edit form; demonstrates how form fields surface validation in this template.
struct AppTextField: View {
    let title: String
    @Binding var text: String
    var placeholder: String = ""
    var error: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typography.caption)
                .foregroundStyle(Theme.Colors.secondaryText)

            TextField(placeholder, text: $text)
                .textFieldStyle(.roundedBorder)

            if let error {
                Text(error)
                    .font(Theme.Typography.caption)
                    .foregroundStyle(Theme.Colors.error)
            }
        }
    }
}

#Preview {
    @Previewable @State var text = ""
    AppTextField(
        title: "Title",
        text: $text,
        placeholder: "Enter a title",
        error: "Title is required"
    )
    .padding()
}
