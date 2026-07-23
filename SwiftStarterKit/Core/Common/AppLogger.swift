//
//  AppLogger.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import OSLog

/// Thin, consistent wrapper over `os.Logger`. Prefer this over `print` so logs are
/// categorized and visible in Console/Instruments. Categories mirror the app's layers.
enum AppLog {
    private static let subsystem = "BitFuse.SwiftStarterKit"

    static let app = Logger(subsystem: subsystem, category: "app")
    static let data = Logger(subsystem: subsystem, category: "data")
    static let ui = Logger(subsystem: subsystem, category: "ui")
}
