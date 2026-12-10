//
//  EventEnergyManager.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import Foundation
import Observation

@MainActor
@Observable
final class EventEnergyManager {
    static let shared = EventEnergyManager()
    static let capacity = 5
    static let rechargeInterval: TimeInterval = 15 * 60

    private struct Storage: Codable {
        var energy: Int
        var lastUpdate: Date
    }

    private let key = "event.energy"
    private var storage: Storage

    private init() {
        let defaults = UserDefaults.standard
        if let data = defaults.data(forKey: key),
            let saved = try? JSONDecoder().decode(Storage.self, from: data)
        {
            storage = saved
        } else {
            storage = Storage(energy: Self.capacity, lastUpdate: Date())
        }
    }

    func available(at now: Date = Date()) -> Int {
        let elapsed = max(0, now.timeIntervalSince(storage.lastUpdate))
        return min(
            Self.capacity,
            max(0, storage.energy) + Int(elapsed / Self.rechargeInterval)
        )
    }

    func nextRecharge(at now: Date = Date()) -> Date? {
        guard available(at: now) < Self.capacity else { return nil }
        let elapsed = max(0, now.timeIntervalSince(storage.lastUpdate))
        return now.addingTimeInterval(
            Self.rechargeInterval
                - elapsed.truncatingRemainder(dividingBy: Self.rechargeInterval)
        )
    }

    @discardableResult
    func consume(at now: Date = Date()) -> Bool {
        let amount = available(at: now)
        guard amount > 0 else { return false }
        let elapsed = max(0, now.timeIntervalSince(storage.lastUpdate))
        let remainder =
            amount == Self.capacity
            ? 0 : elapsed.truncatingRemainder(dividingBy: Self.rechargeInterval)
        storage = Storage(
            energy: amount - 1,
            lastUpdate: now.addingTimeInterval(-remainder)
        )
        persist()
        return true
    }

    func reset() {
        storage = Storage(energy: Self.capacity, lastUpdate: Date())
        UserDefaults.standard.removeObject(forKey: key)
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(storage) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
