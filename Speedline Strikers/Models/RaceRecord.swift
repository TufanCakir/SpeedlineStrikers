//
//  RaceRecord.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import Foundation

struct RaceRecord: Codable, Identifiable, Sendable {

    let id: UUID
    let date: Date

    let modeID: String
    let hypercarID: String

    let distance: Double
    let duration: TimeInterval

    let level: Int
    let overtakes: Int
    let collisions: Int

    let topSpeed: Double
    let credits: Int

    let completed: Bool
    let eventID: String?

    var formattedDuration: String {
        Self.formatDuration(duration)
    }

    var formattedDistance: String {

        if distance >= 1000 {
            return String(
                format: "%.2f KM",
                distance / 1000
            )
        }

        return "\(Int(distance)) M"
    }

    static func formatDuration(
        _ duration: TimeInterval
    ) -> String {

        let total = Int(max(0, duration) * 100)

        return String(
            format: "%02d:%02d.%02d",
            total / 6000,
            (total / 100) % 60,
            total % 100
        )
    }
}
