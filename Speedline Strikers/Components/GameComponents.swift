//
//  GameComponents.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

enum GameStorageKey {

    // MARK: - Player

    static let credits = "credits"
    static let ownedCars = "ownedCars"
    static let selectedCar = "selectedCar"

    // MARK: - Audio

    static let musicEnabled = "musicEnabled"
    static let musicVolume = "musicVolume"
    static let soundEnabled = "soundEnabled"
    static let soundVolume = "soundVolume"

    // MARK: - Controls

    static let steeringMode = "steeringMode"
    static let hapticsEnabled = "hapticsEnabled"

    // MARK: - Graphics

    static let frameRate = "frameRate"
    static let speedlinesEnabled = "speedlinesEnabled"
    static let abilityEffectsEnabled = "abilityEffectsEnabled"
    static let damageFlashEnabled = "damageFlashEnabled"

    // MARK: - Gameplay

    static let speedUnit = "speedUnit"
    static let floatingRewardsEnabled = "floatingRewardsEnabled"

    // MARK: - General

    static let language = "language"
}

#Preview {

    VStack(spacing: 24) {

        GameHeader()

        GameHeader(title: "Garage") {}

        GameHeader(title: "Select Mode") {}

        GameHeader(
            title: "Settings",
            showCredits: false
        ) {}
    }
    .padding()
    .preferredColorScheme(.dark)
}
