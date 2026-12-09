//
//  StudioExportPreset.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//


import Foundation

struct StudioExportPreset: Codable, Identifiable, Sendable {

    let id: String
    let name: String
    let width: Int
    let height: Int

    var aspectRatio: CGFloat {
        CGFloat(width) / CGFloat(height)
    }

    var resolution: String {
        "\(width) × \(height)"
    }

    static var catalog: [StudioExportPreset] {
        GameDatabase.shared.studioPresets
    }
}
