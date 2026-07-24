//
//  SettingsView.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import SwiftUI

/// Settings screen: an appearance picker (which drives the whole app's color scheme via
/// `RootView`), a confirmed "Reset demo data" action, and an About section. Backed by
/// the settings store through `SettingsViewModel`.
struct SettingsView: View {
    @Environment(AppEnvironment.self) private var environment
    @State private var viewModel: SettingsViewModel?
    @State private var isConfirmingReset = false

    var body: some View {
        NavigationStack {
            Group {
                if let viewModel {
                    content(for: viewModel)
                } else {
                    LoadingView()
                }
            }
            .navigationTitle("Settings")
        }
        .task {
            let model = viewModel ?? environment.makeSettingsViewModel()
            if viewModel == nil { viewModel = model }
            await model.start()
        }
    }

    private func content(for viewModel: SettingsViewModel) -> some View {
        Form {
            Section("Appearance") {
                Picker("Theme", selection: themeSelection(viewModel)) {
                    ForEach(AppTheme.allCases) { theme in
                        Text(theme.displayName).tag(theme)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("Demo Data") {
                Button {
                    isConfirmingReset = true
                } label: {
                    if viewModel.isResetting {
                        HStack(spacing: Theme.Spacing.sm) {
                            ProgressView()
                            Text("Resetting…")
                        }
                    } else {
                        Text("Reset Demo Data")
                    }
                }
                .disabled(viewModel.isResetting)
            }

            Section("About") {
                LabeledContent("App", value: AppInfo.name)
                LabeledContent("Version", value: "\(AppInfo.version) (\(AppInfo.build))")
            }
        }
        .destructiveConfirmation(
            "Reset demo data?",
            isPresented: $isConfirmingReset,
            confirmLabel: "Reset",
            message: "This replaces your tasks with the original sample data."
        ) {
            Task { await viewModel.resetDemoData() }
        }
    }

    private func themeSelection(_ viewModel: SettingsViewModel) -> Binding<AppTheme> {
        Binding(
            get: { viewModel.theme },
            set: { newTheme in Task { await viewModel.setTheme(newTheme) } }
        )
    }
}

#Preview {
    SettingsView()
        .environment(AppEnvironment.preview())
}
