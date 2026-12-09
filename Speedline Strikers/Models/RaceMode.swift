//
//  RaceMode.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import Foundation

struct RaceMode: Codable, Identifiable, Sendable {

    let id: String
    let name: String
    let description: String
    let icon: String
    let accentColor: String

    let timeLimit: TimeInterval?
    let distanceGoal: CGFloat?

    let collisionDamage: Int
    let trafficMultiplier: Double
    let creditMultiplier: Double

    static var catalog: [RaceMode] {
        GameDatabase.shared.modes
    }

    static var standard: RaceMode {
        RaceMode(
            id: "endless",
            name: "Endless",
            description: "Drive without limits.",
            icon: "mode_endless",
            accentColor: "#0047FF",
            timeLimit: nil,
            distanceGoal: nil,
            collisionDamage: 25,
            trafficMultiplier: 1,
            creditMultiplier: 1
        )
    }
}
