//
//  GameDatabase.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import Foundation

final class GameDatabase: Sendable {

    static let shared = GameDatabase()

    let hypercars: [Hypercar]
    let abilities: [HypercarAbility]
    let modes: [RaceMode]
    let icons: [GameIcon]
    let settings: [SettingCategory]
    let studioPresets: [StudioExportPreset]
    let studioBackgrounds: [StudioBackground]

    private init() {

        do {
            hypercars = try GameDataLoader.load(
                "hypercars"
            )

            abilities = try GameDataLoader.load(
                "abilities"
            )
            modes = try GameDataLoader.load("modes")
            icons = try GameDataLoader.load("icons")
            settings = try GameDataLoader.load("settings")
            studioPresets = try GameDataLoader.load(
                "studio_presets"
            )

            studioBackgrounds = try GameDataLoader.load(
                "studio_backgrounds"
            )

            guard !studioPresets.isEmpty,
                  !studioBackgrounds.isEmpty else {

                fatalError("Studio configuration is empty.")
            }
            guard !hypercars.isEmpty,
                  !abilities.isEmpty,
                  !modes.isEmpty
            else {
                fatalError("Game database is empty.")
            }

            let abilityIDs = Set(
                abilities.map(\.id)
            )

            guard
                hypercars.allSatisfy({
                    abilityIDs.contains($0.abilityID)
                })
            else {
                fatalError("Invalid Hypercar ability ID.")
            }

            print("Game database loaded.")
            print("Hypercars: \(hypercars.count)")
            print("Abilities: \(abilities.count)")

        } catch {
            fatalError(
                "Game database error: \(error)"
            )
        }
    }
}
