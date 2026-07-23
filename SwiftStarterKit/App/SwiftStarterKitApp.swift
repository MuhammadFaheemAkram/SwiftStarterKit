//
//  SwiftStarterKitApp.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import SwiftUI

/// App entry point. Builds the composition root once and injects it into the SwiftUI
/// environment so every feature resolves its dependencies from a single source.
@main
struct SwiftStarterKitApp: App {
    @State private var appEnvironment = AppEnvironment.live()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appEnvironment)
        }
    }
}
