//
//  RootView.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import SwiftUI

/// Root tab host. Each tab owns its own navigation; detail screens live inside a tab and
/// are never tab roots. Uses `.tabItem` (rather than the iOS 18 `Tab` API) to keep the
/// iOS 17 deployment target. Observes the settings store and applies the chosen appearance
/// to the whole app via `preferredColorScheme`.
struct RootView: View {
    @Environment(AppEnvironment.self) private var environment
    @State private var theme: AppTheme = .system

    var body: some View {
        TabView {
            TasksView()
                .tabItem {
                    Label("Tasks", systemImage: "checklist")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
        }
        .preferredColorScheme(theme.colorScheme)
        .task {
            let observeSettings = ObserveSettingsUseCase(repository: environment.settingsRepository)
            for await settings in observeSettings() {
                theme = settings.theme
            }
        }
    }
}

#Preview {
    RootView()
        .environment(AppEnvironment.preview())
}
