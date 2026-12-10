//
//  SpeedlineStrikersTests.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import Foundation
import Testing

@testable import Speedline_Strikers

struct SpeedlineStrikersTests {
    @Test func starterVehicleIsAvailable() {
        let starter = GameDatabase.shared.hypercar(id: "striker")
        #expect(starter != nil)
        #expect(starter?.price == 0)
    }

    @Test func vehicleIDsAndAbilitiesAreValid() {
        let database = GameDatabase.shared
        #expect(
            Set(database.hypercars.map(\.id)).count == database.hypercars.count
        )
        for car in database.hypercars {
            #expect(database.ability(id: car.abilityID) != nil)
            #expect(car.maxSpeed > 0)
            #expect(car.acceleration > 0)
            #expect(car.maxHealth > 0)
        }
    }

    @MainActor
    @Test func permanentEventsHavePlayableContent() throws {
        let manager = EventManager.shared
        let tracks: [RaceTrack] = try GameDataLoader.load("tracks")
        #expect(manager.errorMessage == nil)
        #expect(!manager.activeEvents.isEmpty)
        for event in manager.activeEvents {
            #expect(manager.item(id: event.itemID) != nil)
            #expect(
                event.allowedModes.contains {
                    GameDatabase.shared.mode(id: $0) != nil
                }
            )
            for trackID in event.trackIDs ?? [] {
                #expect(tracks.contains { $0.id == trackID })
            }
            for objective in event.objectives ?? [] {
                #expect(manager.item(id: objective.itemID) != nil)
                #expect(objective.target > 0)
            }
        }
    }
}
