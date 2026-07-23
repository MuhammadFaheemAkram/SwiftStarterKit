//
//  BundleJSON.swift
//  SwiftStarterKit
//
//  Created by BitFuse on 24/07/2026.
//

import Foundation

/// Small helper for decoding bundled JSON resources with a consistent decoder
/// configuration (ISO-8601 dates). Used by the fake service to load seed data.
enum BundleJSON {
    static func decode<T: Decodable>(
        _ type: T.Type,
        from resource: String,
        in bundle: Bundle = .main
    ) throws -> T {
        guard let url = bundle.url(forResource: resource, withExtension: "json") else {
            throw AppError.notFound
        }
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(type, from: data)
    }
}
