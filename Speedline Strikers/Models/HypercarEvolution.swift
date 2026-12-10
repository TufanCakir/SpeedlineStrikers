//
//  HypercarEvolution.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import Foundation

enum HypercarPart: String, Codable {
    case sideArmor
    case airIntakes
    case dualExhaust
    case hyperWings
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

    static let standard = HypercarEvolution(
        level: 1,
        name: "Standard",
        cost: 0,
        scale: 1,
        statMultiplier: 1,
        parts: []
    )

    static let catalog: [HypercarEvolution] = {
        guard
            let values: [HypercarEvolution] = try? GameDataLoader.load(
                "evolutions"
            ),
            values.count == 5,
            values.map(\.level).sorted() == [1, 2, 3, 4, 5],
            values.allSatisfy({
                $0.cost >= 0 && $0.scale.isFinite && $0.scale > 0
                    && $0.statMultiplier.isFinite && $0.statMultiplier > 0
                    && ($0.hitboxWidth ?? 38) > 0 && ($0.hitboxHeight ?? 68) > 0
            }),
            let first = values.first(where: { $0.level == 1 }), first.cost == 0
        else {
            return [.standard]
        }
        return values.sorted { $0.level < $1.level }
    }()

    static func find(_ level: Int) -> HypercarEvolution {
        catalog.first { $0.level == level } ?? .standard
    }
}
