//
//  SettingsView.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import SwiftUI

/// Placeholder for the Settings feature (implemented in Phase 5: an appearance picker
/// driving `preferredColorScheme`, a "Reset demo data" action, and an About section),
/// backed by the settings store.
struct SettingsView: View {
    var body: some View {
        NavigationStack {
            EmptyStateView(
                systemImage: "gearshape",
                title: "Settings",
                message: "Appearance and demo-data controls are implemented in a later phase."
            )
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView()
}
