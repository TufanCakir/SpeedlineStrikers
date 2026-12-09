//
//  Hypercar.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct Hypercar: Codable, Identifiable, Sendable {

    let id: String
    let name: String
    let rarity: String
    let price: Int

    // MARK: - Stats

    let maxSpeed: CGFloat
    let acceleration: CGFloat
    let maxHealth: Int

    // MARK: - Appearance

    let bodyColor: String
    let stripeColor: String
    let spoilerColor: String
    let cockpitColor: String
    let wheelColor: String

    let frontWidth: CGFloat
    let spoilerWidth: CGFloat

    // MARK: - Ability

    let abilityID: String

    var ability: HypercarAbility {
        HypercarAbility.find(abilityID)
    }

    // MARK: - Colors

    var color: Color {
        Color(hex: bodyColor)
    }

    var stripes: Color {
        Color(hex: stripeColor)
    }

    var spoiler: Color {
        Color(hex: spoilerColor)
    }

    var cockpit: Color {
        Color(hex: cockpitColor)
    }

    var wheels: Color {
        Color(hex: wheelColor)
    }

    var displayedSpeed: Int {
        Int(maxSpeed * 0.24)
    }

    // MARK: - Catalog

    static var catalog: [Hypercar] {
        GameDatabase.shared.hypercars
    }

    static func find(_ id: String) -> Hypercar {
        catalog.first { $0.id == id } ?? catalog[0]
    }
}
