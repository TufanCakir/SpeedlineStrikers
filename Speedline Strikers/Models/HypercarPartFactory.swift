//
//  HypercarPartFactory.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SpriteKit
import SwiftUI

@MainActor
enum HypercarPartFactory {

    // MARK: - Add Component

    static func add(
        _ part: HypercarPart,
        to node: SKNode,
        hypercar: Hypercar
    ) {
        let name = "part_\(part.rawValue)"

        // Prevent duplicate components.
        guard node.childNode(withName: name) == nil else {
            return
        }

        // Replace previous component variants.
        switch part {
        case .quadExhaust:
            node.childNode(
                withName: "part_dualExhaust"
            )?.removeFromParent()

        case .ultimateSpoiler:
            break

        case .dualExhaust:
            guard
                node.childNode(
                    withName: "part_quadExhaust"
                ) == nil
            else {
                return
            }

        default:
            break
        }

        let container = SKNode()
        container.name = name

        let body = UIColor(hypercar.color)
        let accent = UIColor(hypercar.spoiler)
        let stripe = UIColor(hypercar.stripes)

        let wing = hypercar.spoilerWidth / 2
        let front = hypercar.frontWidth

        // MARK: - Geometry Helpers

        func polygon(
            _ points: [CGPoint],
            color: UIColor,
            depth: CGFloat = 2,
            outline: Bool = true
        ) {
            guard points.count >= 3,
                let first = points.first
            else {
                return
            }

            let path = CGMutablePath()
            path.move(to: first)

            for point in points.dropFirst() {
                path.addLine(to: point)
            }

            path.closeSubpath()

            let shape = SKShapeNode(path: path)

            shape.fillColor = color
            shape.strokeColor =
                outline
                ? stripe.withAlphaComponent(0.7)
                : .clear

            shape.lineWidth = outline ? 0.8 : 0
            shape.zPosition = depth
            shape.isAntialiased = true

            container.addChild(shape)
        }

        func plate(
            _ x: CGFloat,
            _ y: CGFloat,
            _ width: CGFloat,
            _ height: CGFloat,
            _ color: UIColor,
            _ depth: CGFloat = 2
        ) {
            guard width > 0, height > 0 else {
                return
            }

            let piece = SKSpriteNode(
                color: color,
                size: CGSize(
                    width: width,
                    height: height
                )
            )

            piece.position = CGPoint(x: x, y: y)
            piece.zPosition = depth

            container.addChild(piece)
        }

        // MARK: - Components

        switch part {

        // MARK: MK 2 - Side Armor

        case .sideArmor:

            for side: CGFloat in [-1, 1] {
                polygon(
                    [
                        CGPoint(x: side * 19, y: 29),
                        CGPoint(x: side * 27, y: 21),
                        CGPoint(x: side * 27, y: -25),
                        CGPoint(x: side * 19, y: -34),
                    ],
                    color: body,
                    depth: -1
                )
            }

            plate(
                0,
                42,
                front * 2 + 8,
                4,
                accent,
                4
            )

        // MARK: MK 3 - Air Intakes

        case .airIntakes:

            for side: CGFloat in [-1, 1] {
                plate(side * 22, 8, 5, 18, .black, 4)
                plate(side * 26, -8, 5, 40, accent, 1)
                plate(side * 24, 21, 8, 4, stripe, 4)
                plate(side * 25, -24, 7, 4, stripe, 4)
            }

            plate(
                0,
                -39,
                hypercar.spoilerWidth + 8,
                5,
                accent,
                4
            )

        // MARK: MK 4 - Dual Exhaust

        case .dualExhaust:

            for side: CGFloat in [-1, 1] {
                plate(
                    side * 10,
                    -45,
                    7,
                    15,
                    .darkGray,
                    0
                )

                plate(
                    side * 10,
                    -51,
                    5,
                    4,
                    .black,
                    1
                )

                polygon(
                    [
                        CGPoint(x: side * 20, y: -5),
                        CGPoint(x: side * (wing + 5), y: -32),
                        CGPoint(x: side * 20, y: -25),
                    ],
                    color: accent,
                    depth: 0
                )
            }

            plate(0, -45, 32, 9, body, 0)

            plate(
                0,
                -33,
                hypercar.spoilerWidth * 0.8,
                3,
                stripe,
                5
            )

        // MARK: MK 5 - Hyper Wings

        case .hyperWings:

            for side: CGFloat in [-1, 1] {
                polygon(
                    [
                        CGPoint(x: side * 20, y: -10),
                        CGPoint(x: side * (wing + 11), y: -39),
                        CGPoint(x: side * (wing + 7), y: -49),
                        CGPoint(x: side * 17, y: -34),
                    ],
                    color: accent,
                    depth: 0
                )

                polygon(
                    [
                        CGPoint(x: side * front, y: 40),
                        CGPoint(x: side * (front + 10), y: 48),
                        CGPoint(x: side * 8, y: 30),
                    ],
                    color: body,
                    depth: 2
                )

                plate(side * 8, -20, 3, 17, stripe, 5)
            }

            plate(0, -23, 16, 20, .darkGray, 4)
            plate(0, -21, 8, 12, stripe, 5)

        // MARK: MK 6 - Reinforced Chassis

        case .reinforcedChassis:

            for side: CGFloat in [-1, 1] {
                polygon(
                    [
                        CGPoint(x: side * 24, y: 34),
                        CGPoint(x: side * 32, y: 24),
                        CGPoint(x: side * 32, y: -29),
                        CGPoint(x: side * 23, y: -40),
                        CGPoint(x: side * 20, y: -28),
                        CGPoint(x: side * 20, y: 25),
                    ],
                    color: body,
                    depth: -2
                )

                plate(
                    side * 30,
                    0,
                    3,
                    36,
                    accent,
                    3
                )

                plate(
                    side * 26,
                    29,
                    9,
                    4,
                    stripe,
                    4
                )

                plate(
                    side * 26,
                    -31,
                    9,
                    4,
                    stripe,
                    4
                )
            }

            plate(
                0,
                46,
                front * 2 + 14,
                5,
                body,
                3
            )

        // MARK: MK 7 - Aero Fins

        case .aeroFins:

            for side: CGFloat in [-1, 1] {
                polygon(
                    [
                        CGPoint(x: side * 20, y: 32),
                        CGPoint(x: side * 37, y: 43),
                        CGPoint(x: side * 32, y: 12),
                        CGPoint(x: side * 23, y: 4),
                    ],
                    color: accent,
                    depth: 1
                )

                polygon(
                    [
                        CGPoint(x: side * 24, y: -3),
                        CGPoint(x: side * 37, y: -20),
                        CGPoint(x: side * 31, y: -39),
                        CGPoint(x: side * 24, y: -24),
                    ],
                    color: body,
                    depth: 1
                )

                plate(
                    side * 30,
                    17,
                    3,
                    15,
                    stripe,
                    4
                )
            }

        // MARK: MK 8 - Quad Exhaust

        case .quadExhaust:

            // Four exhaust pipes.
            for x: CGFloat in [-15, -5, 5, 15] {
                plate(
                    x,
                    -47,
                    8,
                    19,
                    .darkGray,
                    0
                )

                plate(
                    x,
                    -54,
                    6,
                    5,
                    .black,
                    2
                )

                plate(
                    x,
                    -42,
                    6,
                    3,
                    accent,
                    3
                )
            }

            // Rear diffuser.
            polygon(
                [
                    CGPoint(x: -23, y: -37),
                    CGPoint(x: 23, y: -37),
                    CGPoint(x: 27, y: -49),
                    CGPoint(x: -27, y: -49),
                ],
                color: body,
                depth: 1
            )

            for x: CGFloat in [-20, 0, 20] {
                plate(x, -49, 3, 12, stripe, 2)
            }

            // Preserve the earlier aerodynamic fins.
            for side: CGFloat in [-1, 1] {
                polygon(
                    [
                        CGPoint(x: side * 20, y: -5),
                        CGPoint(x: side * (wing + 5), y: -32),
                        CGPoint(x: side * 20, y: -25),
                    ],
                    color: accent,
                    depth: 0
                )
            }

        // MARK: MK 9 - Fusion Engine

        case .fusionEngine:

            polygon(
                [
                    CGPoint(x: -12, y: -9),
                    CGPoint(x: 12, y: -9),
                    CGPoint(x: 17, y: -20),
                    CGPoint(x: 12, y: -37),
                    CGPoint(x: -12, y: -37),
                    CGPoint(x: -17, y: -20),
                ],
                color: .darkGray,
                depth: 6
            )

            // Central engine core.
            polygon(
                [
                    CGPoint(x: 0, y: -12),
                    CGPoint(x: 9, y: -22),
                    CGPoint(x: 0, y: -34),
                    CGPoint(x: -9, y: -22),
                ],
                color: accent,
                depth: 7
            )

            plate(0, -22, 4, 12, stripe, 8)

            for side: CGFloat in [-1, 1] {
                plate(
                    side * 13,
                    -22,
                    4,
                    18,
                    stripe,
                    7
                )

                plate(
                    side * 19,
                    -20,
                    5,
                    24,
                    body,
                    3
                )

                plate(
                    side * 19,
                    -20,
                    2,
                    16,
                    accent,
                    4
                )
            }

        // MARK: MK 10 - Ultimate Spoiler

        case .ultimateSpoiler:

            let ultimateWidth = max(
                hypercar.spoilerWidth + 24,
                76
            )

            let halfWidth = ultimateWidth / 2

            // Spoiler supports.
            for side: CGFloat in [-1, 1] {
                plate(
                    side * 17,
                    -38,
                    5,
                    22,
                    .darkGray,
                    6
                )
            }

            // Main spoiler.
            polygon(
                [
                    CGPoint(x: -halfWidth, y: -42),
                    CGPoint(x: -halfWidth + 5, y: -36),
                    CGPoint(x: halfWidth - 5, y: -36),
                    CGPoint(x: halfWidth, y: -42),
                    CGPoint(x: halfWidth - 5, y: -49),
                    CGPoint(x: -halfWidth + 5, y: -49),
                ],
                color: accent,
                depth: 7
            )

            // Secondary spoiler.
            plate(
                0,
                -32,
                ultimateWidth * 0.78,
                4,
                body,
                7
            )

            // Central accent stripe.
            plate(
                0,
                -43,
                ultimateWidth - 14,
                2,
                stripe,
                8
            )

            // Wing endplates.
            for side: CGFloat in [-1, 1] {
                polygon(
                    [
                        CGPoint(x: side * halfWidth, y: -31),
                        CGPoint(x: side * (halfWidth + 4), y: -36),
                        CGPoint(x: side * (halfWidth + 4), y: -53),
                        CGPoint(x: side * halfWidth, y: -57),
                        CGPoint(x: side * (halfWidth - 4), y: -48),
                    ],
                    color: body,
                    depth: 8
                )
            }
        }

        node.addChild(container)
    }
}
