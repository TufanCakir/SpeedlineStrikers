//
//  RaceTrack.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import Foundation

struct RaceTrack: Decodable, Sendable {
    let id: String
    let name: String
    let backgroundColor: String
    let roadColor: String
    let markerColor: String
    let borderColor: String
    let speedlineColor: String
    let laneCount: Int
    let markerSpacing: CGFloat
    let length: CGFloat
    let trafficDensity: Double
}

struct RaceProgression: Decodable, Sendable {
    struct Traffic: Decodable, Sendable {
        let initialSpawnInterval: Double
        let minimumSpawnInterval: Double
        let difficultyIncrease: Double
    }

    struct Rewards: Decodable, Sendable {
        let overtake: Int
        let levelUp: Int
    }

    let levelLength: CGFloat
    let speedIncreasePerLevel: CGFloat
    let accelerationIncreasePerLevel: CGFloat
    let maximumSpeed: CGFloat
    let maximumAcceleration: CGFloat
    let traffic: Traffic
    let rewards: Rewards
}
