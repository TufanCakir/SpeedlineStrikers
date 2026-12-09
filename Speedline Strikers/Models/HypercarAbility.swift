//
//  HypercarAbility.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import Foundation

struct HypercarAbility: Codable, Identifiable, Sendable {

    let id: String
    let name: String
    let description: String
    let icon: String

    let duration: TimeInterval
    let cooldown: TimeInterval

    let isPassive: Bool

    let creditMultiplier: Double
    let speedMultiplier: CGFloat
    let collisionProtection: Bool

    var rawValue: String {
        name
    }

    static var catalog: [HypercarAbility] {

        GameDatabase.shared.abilities
    }

    static func find(_ id: String) -> HypercarAbility {

        GameDatabase.shared.ability(id: id)
            ?? catalog[0]
    }
}
