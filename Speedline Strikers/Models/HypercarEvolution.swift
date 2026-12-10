//
//  HypercarEvolution.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import Foundation

enum HypercarPart: String, Codable, Hashable {
    case sideArmor
    case airIntakes
    case dualExhaust
    case hyperWings
    case reinforcedChassis
    case aeroFins
    case quadExhaust
    case fusionEngine
    case ultimateSpoiler

    var displayName: String {
        rawValue
            .replacingOccurrences(
                of: "([a-z0-9])([A-Z])",
                with: "$1 $2",
                options: .regularExpression
            )
            .replacingOccurrences(of: "_", with: " ")
            .capitalized
    }
}

struct HypercarEvolution: Codable, Identifiable {

    var id: Int { level }

    let level: Int
    let name: String
    let cost: Int
    let scale: CGFloat
    let statMultiplier: CGFloat
    let parts: [HypercarPart]

    var hitboxWidth: CGFloat? = nil
    var hitboxHeight: CGFloat? = nil

    // MARK: - Standard

    static let standard = HypercarEvolution(
        level: 1,
        name: "Standard",
        cost: 0,
        scale: 1,
        statMultiplier: 1,
        parts: []
    )

    // MARK: - Catalog

    static let catalog: [HypercarEvolution] = {
        guard
            let values: [HypercarEvolution] =
                try? GameDataLoader.load("evolutions"),
            !values.isEmpty
        else {
            return [.standard]
        }

        let sorted = values.sorted {
            $0.level < $1.level
        }

        guard
            sorted.map(\.level) == Array(1...sorted.count),

            sorted.first?.cost == 0,

            sorted.allSatisfy({
                $0.cost >= 0
                    && $0.scale.isFinite
                    && $0.scale > 0
                    && $0.statMultiplier.isFinite
                    && $0.statMultiplier > 0
                    && ($0.hitboxWidth ?? 38).isFinite
                    && ($0.hitboxWidth ?? 38) > 0
                    && ($0.hitboxHeight ?? 68).isFinite
                    && ($0.hitboxHeight ?? 68) > 0
            })
        else {
            return [.standard]
        }

        return sorted
    }()

    // MARK: - Maximum Level

    static var maxLevel: Int {
        catalog.last?.level ?? 1
    }

    // MARK: - Find

    static func find(_ level: Int) -> HypercarEvolution {
        catalog.first { $0.level == level } ?? .standard
    }
}
