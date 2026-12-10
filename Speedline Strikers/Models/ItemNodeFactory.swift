//
//  ItemNodeFactory.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SpriteKit
import SwiftUI

enum ItemNodeFactory {

    static func makeNode(
        for item: GameItem
    ) -> SKNode {

        let root = SKNode()
        root.name = item.id

        let color = UIColor(
            Color(hex: item.color)
        )

        let path = CGMutablePath()

        path.move(to: CGPoint(x: 0, y: 18))
        path.addLine(to: CGPoint(x: 16, y: 9))
        path.addLine(to: CGPoint(x: 16, y: -9))
        path.addLine(to: CGPoint(x: 0, y: -18))
        path.addLine(to: CGPoint(x: -16, y: -9))
        path.addLine(to: CGPoint(x: -16, y: 9))
        path.closeSubpath()

        let outer = SKShapeNode(path: path)

        outer.fillColor = color.withAlphaComponent(0.15)
        outer.strokeColor = color
        outer.lineWidth = 2
        outer.setScale(1.3)

        root.addChild(outer)

        let core = SKShapeNode(path: path)

        core.fillColor = color
        core.strokeColor = .white
        core.lineWidth = 1.5

        root.addChild(core)

        let symbol = CGMutablePath()

        symbol.move(to: CGPoint(x: 3, y: 12))
        symbol.addLine(to: CGPoint(x: -8, y: -1))
        symbol.addLine(to: CGPoint(x: -1, y: -1))
        symbol.addLine(to: CGPoint(x: -3, y: -12))
        symbol.addLine(to: CGPoint(x: 9, y: 3))
        symbol.addLine(to: CGPoint(x: 2, y: 3))
        symbol.closeSubpath()

        let lightning = SKShapeNode(path: symbol)

        lightning.fillColor = .white
        lightning.strokeColor = .clear
        lightning.zPosition = 1

        root.addChild(lightning)

        outer.run(
            .repeatForever(
                .sequence([
                    .scale(to: 1.5, duration: 0.5),
                    .scale(to: 1.2, duration: 0.5),
                ])
            )
        )

        core.run(
            .repeatForever(
                .rotate(
                    byAngle: .pi * 2,
                    duration: 3
                )
            )
        )

        return root
    }
}
