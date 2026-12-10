//
//  GameEvent.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import Foundation

struct EventObjective: Codable, Identifiable, Sendable {
    let id: String
    let title: String
    let itemID: String
    let target: Int
    let rewardCredits: Int?
}

struct GameEvent: Codable, Identifiable, Sendable {

    let id: String
    let name: String
    let subtitle: String
    let description: String

    let enabled: Bool
    let isPermanent: Bool
    let accentColor: String
    let icon: String?

    let itemID: String
    let spawnInterval: TimeInterval
    let minimumLevel: Int
    let trackIDs: [String]?
    let allowedModes: [String]
    let objectives: [EventObjective]?

    func isAvailable(
        modeID: String,
        level: Int
    ) -> Bool {

        enabled
            && isPermanent
            && level >= minimumLevel
            && allowedModes.contains(modeID)
    }
}
