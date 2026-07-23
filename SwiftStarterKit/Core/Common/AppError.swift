//
//  AppError.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation

/// App-wide error type. Kept small and `Sendable` so it can be thrown by a background
/// service and safely surfaced on the main actor. Screens map it to their `.error` state.
enum AppError: Error, Equatable, Sendable {
    case network
    case notFound
    case persistence(String)
    case validation(String)
    case unknown

    /// A user-facing, non-technical description suitable for display in the UI.
    var userMessage: String {
        switch self {
        case .network:
            "Something went wrong while loading data. Please try again."
        case .notFound:
            "We couldn't find what you were looking for."
        case .persistence:
            "We couldn't save your changes. Please try again."
        case .validation(let message):
            message
        case .unknown:
            "An unexpected error occurred."
        }
    }
}
