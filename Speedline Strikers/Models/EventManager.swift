//
//  EventManager.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import Foundation
import Observation

@MainActor
@Observable
final class EventManager {

    static let shared = EventManager()

    private(set) var events: [GameEvent] = []
    private(set) var items: [GameItem] = []

    private(set) var errorMessage: String?
    private(set) var rewardError: String?
    private(set) var claimedRewards: [String: [String: Bool]] = [:]

    private let claimsKey = "event.rewardClaims"
    private let pendingKey = "event.pendingReward"

    private struct PendingReward: Codable {
        let eventID: String
        let objectiveID: String
        let creditsBefore: Int
        let creditsAfter: Int
    }

    private init() {
        load()
        loadRewardState()
        grantCompletedRewards()
    }

    var activeEvents: [GameEvent] {
        events.filter {
            $0.enabled && $0.isPermanent
        }
    }

    func availableEvents(
        modeID: String,
        level: Int
    ) -> [GameEvent] {

        activeEvents.filter {
            $0.isAvailable(
                modeID: modeID,
                level: level
            )
        }
    }

    func progress(for objective: EventObjective) -> Int {
        min(
            max(
                InventoryManager.shared.collectedTotal(of: objective.itemID),
                0
            ),
            objective.target
        )
    }

    func isClaimed(eventID: String, objectiveID: String) -> Bool {
        claimedRewards[eventID]?[objectiveID] == true
    }

    @discardableResult
    func claimReward(eventID: String, objectiveID: String) -> Bool {
        guard rewardError == nil,
            let event = activeEvents.first(where: { $0.id == eventID }),
            let objective = event.objectives?.first(where: {
                $0.id == objectiveID
            }),
            let reward = objective.rewardCredits, reward > 0,
            progress(for: objective) >= objective.target,
            !isClaimed(eventID: eventID, objectiveID: objectiveID)
        else { return false }

        let defaults = UserDefaults.standard
        let before = defaults.integer(forKey: GameStorageKey.credits)
        let (after, overflow) = before.addingReportingOverflow(reward)
        guard !overflow, before >= 0 else {
            rewardError = "Unable to add credits."
            return false
        }
        let pending = PendingReward(
            eventID: eventID,
            objectiveID: objectiveID,
            creditsBefore: before,
            creditsAfter: after
        )
        do {
            defaults.set(try JSONEncoder().encode(pending), forKey: pendingKey)
            return finishPendingReward(pending)
        } catch {
            rewardError = error.localizedDescription
            return false
        }
    }

    func grantCompletedRewards() {
        guard rewardError == nil else { return }
        for event in activeEvents {
            for objective in event.objectives ?? []
            where objective.rewardCredits != nil {
                if progress(for: objective) >= objective.target {
                    _ = claimReward(
                        eventID: event.id,
                        objectiveID: objective.id
                    )
                    if rewardError != nil { return }
                }
            }
        }
    }

    private func loadRewardState() {
        let defaults = UserDefaults.standard
        claimedRewards =
            defaults.dictionary(forKey: claimsKey) as? [String: [String: Bool]]
            ?? [:]
        guard let data = defaults.data(forKey: pendingKey) else { return }
        do {
            let pending = try JSONDecoder().decode(
                PendingReward.self,
                from: data
            )
            _ = finishPendingReward(pending)
        } catch {
            rewardError = error.localizedDescription
        }
    }

    @discardableResult
    private func finishPendingReward(_ pending: PendingReward) -> Bool {
        let defaults = UserDefaults.standard
        if isClaimed(eventID: pending.eventID, objectiveID: pending.objectiveID)
        {
            defaults.removeObject(forKey: pendingKey)
            return true
        }
        let current = defaults.integer(forKey: GameStorageKey.credits)
        guard
            current == pending.creditsBefore || current == pending.creditsAfter
        else {
            rewardError = "Could not safely restore a pending reward."
            return false
        }
        if current == pending.creditsBefore {
            defaults.set(pending.creditsAfter, forKey: GameStorageKey.credits)
        }
        claimedRewards[pending.eventID, default: [:]][pending.objectiveID] =
            true
        defaults.set(claimedRewards, forKey: claimsKey)
        defaults.removeObject(forKey: pendingKey)
        rewardError = nil
        return true
    }

    func resetRewards() {
        UserDefaults.standard.removeObject(forKey: claimsKey)
        UserDefaults.standard.removeObject(forKey: pendingKey)
        claimedRewards = [:]
        rewardError = nil
    }

    func item(id: String) -> GameItem? {
        items.first { $0.id == id }
    }

    private func load() {

        do {
            let loadedEvents: [GameEvent] =
                try GameDataLoader.load("events")

            let loadedItems: [GameItem] =
                try GameDataLoader.load("items")

            items = loadedItems

            events = loadedEvents.filter { event in

                event.spawnInterval.isFinite
                    && event.spawnInterval > 0
                    && loadedItems.contains { $0.id == event.itemID }
                    && (event.objectives ?? []).allSatisfy { objective in
                        objective.target > 0
                            && (objective.rewardCredits == nil
                                || (objective.rewardCredits ?? 0) > 0)
                            && loadedItems.contains {
                                $0.id == objective.itemID
                            }
                    }
                    && Set((event.objectives ?? []).map(\.id)).count
                        == (event.objectives ?? []).count
            }

            errorMessage = nil

        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
