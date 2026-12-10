//
//  HypercarNodeFactory.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SpriteKit
import SwiftUI
import UIKit

@MainActor
enum HypercarNodeFactory {
    static func makeNode(for car: Hypercar) -> SKNode {
        makeNode(for: car, evolution: .standard)
    }

    static func makeNode(for car: Hypercar, evolution: HypercarEvolution)
        -> SKNode
    {
        let node = makeNode(
            primaryColor: UIColor(car.color),
            stripeColor: UIColor(car.stripes),
            spoilerColor: UIColor(car.spoiler),
            cockpitColor: UIColor(car.cockpit),
            wheelColor: UIColor(car.wheels),
            frontWidth: car.frontWidth,
            spoilerWidth: car.spoilerWidth
        )
        for part in evolution.parts {
            HypercarPartFactory.add(part, to: node, hypercar: car)
        }
        node.setScale(evolution.scale)
        return node
    }

    private static func makeNode(
        primaryColor: UIColor,
        stripeColor: UIColor = .white,
        spoilerColor: UIColor = .white,
        cockpitColor: UIColor = .black,
        wheelColor: UIColor = UIColor(
            white: 0.15,
            alpha: 1
        ),
        frontWidth: CGFloat = 13,
        spoilerWidth: CGFloat = 46
    ) -> SKNode {

        let car = SKNode()

        // MARK: - Wheels

        let wheelPositions = [
            CGPoint(x: -22, y: 22),
            CGPoint(x: 22, y: 22),
            CGPoint(x: -23, y: -22),
            CGPoint(x: 23, y: -22),
        ]

        for position in wheelPositions {
            let wheel = SKSpriteNode(
                color: wheelColor,
                size: CGSize(width: 9, height: 19)
            )

            wheel.position = position
            wheel.zPosition = 0

            car.addChild(wheel)
        }

        // MARK: - Body

        let bodyPath = CGMutablePath()

        bodyPath.move(to: CGPoint(x: -frontWidth, y: 42))
        bodyPath.addLine(to: CGPoint(x: frontWidth, y: 42))

        bodyPath.addLine(to: CGPoint(x: 22, y: 22))
        bodyPath.addLine(to: CGPoint(x: 19, y: -8))
        bodyPath.addLine(to: CGPoint(x: 23, y: -37))
        bodyPath.addLine(to: CGPoint(x: 17, y: -42))
        bodyPath.addLine(to: CGPoint(x: -17, y: -42))
        bodyPath.addLine(to: CGPoint(x: -23, y: -37))
        bodyPath.addLine(to: CGPoint(x: -19, y: -8))
        bodyPath.addLine(to: CGPoint(x: -22, y: 22))

        bodyPath.closeSubpath()

        let body = SKShapeNode(path: bodyPath)

        body.fillColor = primaryColor
        body.strokeColor = .white
        body.lineWidth = 2
        body.isAntialiased = false
        body.zPosition = 1

        car.addChild(body)

        // Racing stripes

        for x in [-4.0, 4.0] {
            let stripe = SKSpriteNode(
                color: stripeColor,
                size: CGSize(width: 3, height: 76)
            )

            stripe.position.x = CGFloat(x)
            stripe.zPosition = 2

            car.addChild(stripe)
        }

        // Cockpit

        let cockpitPath = CGMutablePath()

        cockpitPath.move(to: CGPoint(x: -10, y: 18))
        cockpitPath.addLine(to: CGPoint(x: 10, y: 18))
        cockpitPath.addLine(to: CGPoint(x: 14, y: 5))
        cockpitPath.addLine(to: CGPoint(x: 11, y: -13))
        cockpitPath.addLine(to: CGPoint(x: -11, y: -13))
        cockpitPath.addLine(to: CGPoint(x: -14, y: 5))
        cockpitPath.closeSubpath()

        let cockpit = SKShapeNode(path: cockpitPath)

        cockpit.fillColor = cockpitColor
        cockpit.strokeColor = .darkGray
        cockpit.lineWidth = 2
        cockpit.isAntialiased = false
        cockpit.zPosition = 3

        car.addChild(cockpit)

        // Side air intakes

        for side in [-1.0, 1.0] {
            let intake = SKSpriteNode(
                color: .black,
                size: CGSize(width: 5, height: 18)
            )

            intake.position = CGPoint(
                x: CGFloat(side) * 17,
                y: -10
            )

            intake.zPosition = 3

            car.addChild(intake)
        }

        // Rear wing

        let spoiler = SKSpriteNode(
            color: spoilerColor,
            size: CGSize(
                width: spoilerWidth,
                height: 5
            )
        )

        spoiler.position.y = -37
        spoiler.zPosition = 4

        car.addChild(spoiler)

        // Headlights and rear lights

        for side in [-1.0, 1.0] {
            let headlight = SKSpriteNode(
                color: .white,
                size: CGSize(width: 9, height: 4)
            )

            headlight.position = CGPoint(
                x: CGFloat(side) * 11,
                y: 37
            )

            headlight.zPosition = 4

            car.addChild(headlight)

            let rearLight = SKSpriteNode(
                color: .red,
                size: CGSize(width: 10, height: 3)
            )

            rearLight.position = CGPoint(
                x: CGFloat(side) * 13,
                y: -32
            )

            rearLight.zPosition = 4

            car.addChild(rearLight)
        }

        return car
    }
}
