//
//  RootView.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import SwiftUI

/// Root tab host. Each tab owns its own navigation stack; detail screens live inside a
/// tab and are never tab roots. Uses `.tabItem` (rather than the iOS 18 `Tab` API) to
/// keep the iOS 17 deployment target.
struct RootView: View {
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
    }
}

#Preview {
    RootView()
        .environment(AppEnvironment.preview())
}
