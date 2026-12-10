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
    static func add(_ part: HypercarPart, to node: SKNode, hypercar: Hypercar) {
        let body = UIColor(hypercar.color)
        let accent = UIColor(hypercar.spoiler)
        let stripe = UIColor(hypercar.stripes)
        let wing = hypercar.spoilerWidth / 2

        func polygon(_ points: [CGPoint], color: UIColor, depth: CGFloat) {
            guard let first = points.first else { return }
            let path = CGMutablePath()
            path.move(to: first)
            for point in points.dropFirst() { path.addLine(to: point) }
            path.closeSubpath()
            let shape = SKShapeNode(path: path)
            shape.fillColor = color
            shape.strokeColor = stripe.withAlphaComponent(0.7)
            shape.lineWidth = 0.8
            shape.zPosition = depth
            node.addChild(shape)
        }

        func plate(
            _ x: CGFloat,
            _ y: CGFloat,
            _ width: CGFloat,
            _ height: CGFloat,
            _ color: UIColor,
            _ depth: CGFloat = 2
        ) {
            let piece = SKSpriteNode(
                color: color,
                size: CGSize(width: width, height: height)
            )
            piece.position = CGPoint(x: x, y: y)
            piece.zPosition = depth
            node.addChild(piece)
        }

        switch part {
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
            plate(0, 42, hypercar.frontWidth * 2 + 8, 4, accent, 4)
        case .airIntakes:
            for side: CGFloat in [-1, 1] {
                plate(side * 22, 8, 5, 18, .black, 4)
                plate(side * 26, -8, 5, 40, accent, 1)
                plate(side * 24, 21, 8, 4, stripe, 4)
                plate(side * 25, -24, 7, 4, stripe, 4)
            }
            plate(0, -39, hypercar.spoilerWidth + 8, 5, accent, 4)
        case .dualExhaust:
            for side: CGFloat in [-1, 1] {
                plate(side * 10, -45, 7, 15, .darkGray, 0)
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
            plate(0, -33, hypercar.spoilerWidth * 0.8, 3, stripe, 5)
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
                        CGPoint(x: side * hypercar.frontWidth, y: 40),
                        CGPoint(x: side * (hypercar.frontWidth + 10), y: 48),
                        CGPoint(x: side * 8, y: 30),
                    ],
                    color: body,
                    depth: 2
                )
                plate(side * 8, -20, 3, 17, stripe, 5)
            }
            plate(0, -23, 16, 20, .darkGray, 4)
            plate(0, -21, 8, 12, stripe, 5)
        }
    }
}
