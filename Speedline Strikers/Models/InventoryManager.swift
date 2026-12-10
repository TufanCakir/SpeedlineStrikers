//
//  InventoryManager.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import Foundation
import Observation

@MainActor
@Observable
final class InventoryManager {

    static let shared = InventoryManager()

    private let storageKey = "game.inventory"

    private(set) var items: [String: Int] = [:]

    private init() {
        load()
    }

    func quantity(of itemID: String) -> Int {
        items[itemID, default: 0]
    }

    func collectedTotal(of itemID: String) -> Int {
        items["collected." + itemID] ?? max(0, quantity(of: itemID))
    }

    func add(
        _ itemID: String,
        amount: Int = 1
    ) {
        guard amount > 0 else { return }

        var updated = items
        updated["collected." + itemID] = collectedTotal(of: itemID) + amount
        updated[itemID, default: 0] += amount
        items = updated
        save()
    }

    @discardableResult
    func consume(
        _ itemID: String,
        amount: Int
    ) -> Bool {

        guard amount > 0,
            quantity(of: itemID) >= amount
        else {
            return false
        }

        if items["collected." + itemID] == nil {
            items["collected." + itemID] = max(0, quantity(of: itemID))
        }
        items[itemID, default: 0] -= amount

        if quantity(of: itemID) == 0 {
            items.removeValue(forKey: itemID)
        }

        save()

        return true
    }

    // Currency and the purchased level share one persisted snapshot.
    func purchaseEvolution(
        carID: String,
        expectedLevel: Int,
        newLevel: Int,
        cost: Int
    ) -> Bool {
        let key = "evolution." + carID
        guard cost >= 0, items[key, default: 1] == expectedLevel,
            newLevel == expectedLevel + 1,
            quantity(of: "striker_core") >= cost
        else { return false }
        var updated = items
        updated["collected.striker_core"] = collectedTotal(of: "striker_core")
        updated["striker_core", default: 0] -= cost
        updated[key] = newLevel
        UserDefaults.standard.set(updated, forKey: storageKey)
        items = updated
        return true
    }

    func migrateEvolutionLevels(_ levels: [String: Int], legacyCores: Int) {
        var updated = items
        // Inventory is authoritative when an inventory snapshot already exists.
        if UserDefaults.standard.object(forKey: storageKey) == nil,
            legacyCores > 0
        {
            updated["striker_core"] = legacyCores
        }
        for (id, level) in levels
        where updated["evolution." + id] == nil && level >= 1 {
            updated["evolution." + id] = level
        }
        UserDefaults.standard.set(updated, forKey: storageKey)
        items = updated
    }

    func reset() {
        UserDefaults.standard.removeObject(forKey: storageKey)
        items = [:]
    }

    private func save() {

        UserDefaults.standard.set(
            items,
            forKey: storageKey
        )
    }

    private func load() {

        items =
            UserDefaults.standard.dictionary(
                forKey: storageKey
            ) as? [String: Int] ?? [:]
    }
}
