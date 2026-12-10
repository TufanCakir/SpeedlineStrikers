//
//  EvolutionManager.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import Foundation
import Observation

@MainActor
@Observable
final class EvolutionManager {
    static let shared = EvolutionManager()
    private let inventory = InventoryManager.shared
    private let legacyKey = "hypercarEvolutionProgress"

    private struct LegacyProgress: Decodable {
        let levels: [String: Int]
        let cores: Int?
    }

    private init() {
        let defaults = UserDefaults.standard
        if let data = defaults.data(forKey: legacyKey),
            let legacy = try? JSONDecoder().decode(
                LegacyProgress.self,
                from: data
            )
        {
            inventory.migrateEvolutionLevels(
                legacy.levels,
                legacyCores: legacy.cores ?? 0
            )
            defaults.removeObject(forKey: legacyKey)
        }
    }

    var cores: Int { inventory.quantity(of: "striker_core") }

    func level(for carID: String) -> Int {
        let saved = inventory.quantity(of: "evolution." + carID)
        return HypercarEvolution.catalog.contains { $0.level == saved }
            ? saved : 1
    }

    func evolution(for carID: String) -> HypercarEvolution {
        HypercarEvolution.find(level(for: carID))
    }

    func nextEvolution(for carID: String) -> HypercarEvolution? {
        HypercarEvolution.catalog.first { $0.level == level(for: carID) + 1 }
    }

    func owns(_ carID: String) -> Bool {
        let stored =
            UserDefaults.standard.string(forKey: GameStorageKey.ownedCars)
            ?? "striker"
        return GameDatabase.shared.hypercar(id: carID) != nil
            && (carID == "striker"
                || stored.split(separator: ",").contains(Substring(carID)))
    }

    func canUpgrade(_ carID: String) -> Bool {
        guard owns(carID), let next = nextEvolution(for: carID) else {
            return false
        }
        return cores >= next.cost
    }

    @discardableResult
    func upgrade(_ carID: String) -> Bool {
        guard canUpgrade(carID), let next = nextEvolution(for: carID) else {
            return false
        }
        return inventory.purchaseEvolution(
            carID: carID,
            expectedLevel: level(for: carID),
            newLevel: next.level,
            cost: next.cost
        )
    }

    func stats(for car: Hypercar, evolution: HypercarEvolution? = nil)
        -> EvolutionStats
    {
        let multiplier = (evolution ?? self.evolution(for: car.id))
            .statMultiplier
        return EvolutionStats(
            maxSpeed: car.maxSpeed * multiplier,
            acceleration: car.acceleration * multiplier,
            maxHealth: Int((CGFloat(car.maxHealth) * multiplier).rounded())
        )
    }
}

struct EvolutionStats {
    let maxSpeed: CGFloat
    let acceleration: CGFloat
    let maxHealth: Int
}
