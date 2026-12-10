//
//  GameSettings.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import Combine
import SwiftUI

final class GameSettings: ObservableObject {

    static let shared = GameSettings()

    let categories: [SettingCategory]

    private let defaults = UserDefaults.standard

    @Published private var values: [String: String] = [:]

    private var definitions: [SettingDefinition] {

        categories.flatMap(\.items)
    }

    private init() {

        categories = GameDatabase.shared.settings

        load()
    }

    // MARK: - Loading

    private func load() {

        var loadedValues: [String: String] = [:]

        for setting in definitions {

            loadedValues[setting.id] =
                defaults.string(forKey: setting.id)
                ?? setting.defaultValue
        }

        values = loadedValues
    }

    // MARK: - Read

    func string(_ key: String) -> String {

        values[key]
            ?? definitions.first {
                $0.id == key
            }?.defaultValue
            ?? ""
    }

    func bool(_ key: String) -> Bool {

        string(key) == "true"
    }

    func double(_ key: String) -> Double {

        Double(string(key)) ?? 0
    }

    func integer(_ key: String) -> Int {

        Int(string(key)) ?? 0
    }

    // MARK: - Write

    func set(_ value: String, for key: String) {

        values[key] = value

        defaults.set(value, forKey: key)
    }

    func set(_ value: Bool, for key: String) {

        set(value ? "true" : "false", for: key)
    }

    func set(_ value: Double, for key: String) {

        set(String(value), for: key)
    }

    // MARK: - Reset

    func reset() {

        for setting in definitions {

            defaults.removeObject(forKey: setting.id)
        }

        load()
    }

    @MainActor
    func resetAllData() throws {
        try RecordManager.shared.deleteAllRecords()
        InventoryManager.shared.reset()
        EventManager.shared.resetRewards()
        defaults.removeObject(forKey: "event.energy")
        defaults.removeObject(forKey: "hypercarEvolutionProgress")
        for key in [
            GameStorageKey.credits, GameStorageKey.ownedCars,
            GameStorageKey.selectedCar,
        ] {
            defaults.removeObject(forKey: key)
        }
        reset()
    }

    // MARK: - Gameplay

    var steeringMode: String {
        string("steeringMode")
    }

    var frameRate: Int {
        integer("frameRate")
    }

    var speedlinesEnabled: Bool {
        bool("speedlinesEnabled")
    }

    var abilityEffectsEnabled: Bool {
        bool("abilityEffectsEnabled")
    }

    var damageFlashEnabled: Bool {
        bool("damageFlashEnabled")
    }

    var floatingRewardsEnabled: Bool {
        bool("floatingRewardsEnabled")
    }

    var speedUnit: String {
        string("speedUnit")
    }

    // MARK: - Audio

    var musicEnabled: Bool {
        bool("musicEnabled")
    }

    var musicVolume: Double {
        double("musicVolume")
    }

    var soundEnabled: Bool {
        bool("soundEnabled")
    }

    var soundVolume: Double {
        double("soundVolume")
    }

    var hapticsEnabled: Bool {
        bool("hapticsEnabled")
    }
}
