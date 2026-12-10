//
//  RaceSystems.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import CoreGraphics
import Foundation

/// Tracks the current level and the distance at which its track began.
struct RaceLevelState {
    private(set) var level = 1
    private(set) var startDistance: CGFloat = 0

    mutating func reset() {
        level = 1
        startDistance = 0
    }

    mutating func advance(distance: CGFloat, trackLength: CGFloat) -> Bool {
        let length = max(1, trackLength)
        guard distance - startDistance >= length else { return false }
        startDistance += length
        level += 1
        return true
    }

    func progress(distance: CGFloat, trackLength: CGFloat) -> CGFloat {
        min(max((distance - startDistance) / max(1, trackLength), 0), 1)
    }
}

/// Geometry shared by road drawing, player controls, and traffic placement.
struct RoadLayout {
    let laneCount: Int
    let sceneWidth: CGFloat

    var laneWidth: CGFloat {
        min(95, sceneWidth * 0.72 / CGFloat(laneCount))
    }

    var roadWidth: CGFloat {
        laneWidth * CGFloat(laneCount)
    }

    func lanePosition(_ lane: Int) -> CGFloat {
        (CGFloat(lane) - CGFloat(laneCount - 1) / 2) * laneWidth
    }

    func markerPosition(_ boundary: Int) -> CGFloat {
        (CGFloat(boundary) - CGFloat(laneCount) / 2) * laneWidth
    }
}

enum TrafficRules {
    static func spawnInterval(
        level: Int,
        modeMultiplier: Double,
        trackDensity: Double,
        progression: RaceProgression?
    ) -> TimeInterval {
        let base = max(
            progression?.traffic.minimumSpawnInterval ?? 0.65,
            (progression?.traffic.initialSpawnInterval ?? 2.0)
                - Double(level - 1)
                * (progression?.traffic.difficultyIncrease ?? 0.09)
        )
        return base / max(0.1, modeMultiplier * trackDensity)
    }
}
