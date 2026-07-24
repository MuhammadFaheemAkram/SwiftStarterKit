//
//  ConfirmationDialog.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import SwiftUI

extension View {
    /// Presents a destructive confirmation dialog (a destructive action + Cancel).
    /// Centralizing it keeps "are you sure?" flows — delete a task, reset demo data —
    /// consistent instead of re-implementing `confirmationDialog` at each call site.
    func destructiveConfirmation(
        _ title: String,
        isPresented: Binding<Bool>,
        confirmLabel: String,
        message: String? = nil,
        action: @escaping () -> Void
    ) -> some View {
        confirmationDialog(title, isPresented: isPresented, titleVisibility: .visible) {
            Button(confirmLabel, role: .destructive, action: action)
            Button("Cancel", role: .cancel) {}
        } message: {
            if let message {
                Text(message)
            }
        }
    }
}
