//
//  ItemSpawner.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SpriteKit

@MainActor
final class ItemSpawner {

    let layer = SKNode()

    private var items: [RaceItem] = []

    private var spawnTimers: [String: TimeInterval] = [:]

    private let eventManager = EventManager.shared
    private let inventory = InventoryManager.shared

    private(set) var collectedItems: [String: Int] = [:]

    var onCollect: ((GameItem, Int) -> Void)?

    init() {
        layer.name = "itemLayer"
    }

    var activeItemCount: Int {
        items.count
    }

    var totalCollected: Int {
        collectedItems.values.reduce(0, +)
    }

    // MARK: - Update

    func update(
        deltaTime: TimeInterval,
        drivingSpeed: CGFloat,
        sceneHeight: CGFloat,
        laneCount: Int,
        modeID: String,
        eventID: String?,
        level: Int,
        playerFrame: CGRect,
        lanePosition: (Int) -> CGFloat,
        isLaneAvailable: (Int, CGFloat) -> Bool
    ) {

        updateMovement(
            deltaTime: CGFloat(deltaTime),
            drivingSpeed: drivingSpeed,
            sceneHeight: sceneHeight,
            playerFrame: playerFrame
        )

        let events = eventManager.availableEvents(
            modeID: modeID,
            level: level
        ).filter { $0.id == eventID }

        for event in events {

            spawnTimers[event.id, default: 0] += deltaTime

            guard
                spawnTimers[event.id, default: 0]
                    >= event.spawnInterval
            else {
                continue
            }

            let didSpawn = spawn(
                event: event,
                sceneHeight: sceneHeight,
                laneCount: laneCount,
                lanePosition: lanePosition,
                isLaneAvailable: isLaneAvailable
            )

            if didSpawn {
                spawnTimers[event.id] = 0
            }
        }
    }

    // MARK: - Spawn

    @discardableResult
    private func spawn(
        event: GameEvent,
        sceneHeight: CGFloat,
        laneCount: Int,
        lanePosition: (Int) -> CGFloat,
        isLaneAvailable: (Int, CGFloat) -> Bool
    ) -> Bool {

        guard laneCount > 0,
            items.count < 8,
            let item = eventManager.item(id: event.itemID)
        else {
            return false
        }

        let spawnY = sceneHeight / 2 + 60

        let availableLanes = (0..<laneCount).filter { lane in

            let itemOverlap = items.contains {

                $0.lane == lane
                    && abs($0.node.position.y - spawnY) < 160
            }

            return !itemOverlap
                && isLaneAvailable(lane, spawnY)
        }

        guard let lane = availableLanes.randomElement()
        else {
            return false
        }

        let node = ItemNodeFactory.makeNode(
            for: item
        )

        node.position = CGPoint(
            x: lanePosition(lane),
            y: spawnY
        )

        layer.addChild(node)

        items.append(
            RaceItem(
                item: item,
                node: node,
                lane: lane,
                amount: 1
            )
        )

        return true
    }

    // MARK: - Movement & Collection

    private func updateMovement(
        deltaTime: CGFloat,
        drivingSpeed: CGFloat,
        sceneHeight: CGFloat,
        playerFrame: CGRect
    ) {

        items.removeAll { raceItem in

            let node = raceItem.node

            let previousY = node.position.y

            node.position.y -= drivingSpeed * deltaTime

            let itemFrame = CGRect(
                x: node.position.x - 18,
                y: node.position.y - 18,
                width: 36,
                height: previousY - node.position.y + 36
            )

            if playerFrame.intersects(itemFrame) {

                collect(raceItem)

                return true
            }

            if node.position.y < -sceneHeight / 2 - 60 {

                node.removeFromParent()

                return true
            }

            return false
        }
    }

    // MARK: - Collect

    private func collect(
        _ raceItem: RaceItem
    ) {

        inventory.add(
            raceItem.item.id,
            amount: raceItem.amount
        )

        eventManager.grantCompletedRewards()

        collectedItems[
            raceItem.item.id,
            default: 0
        ] += raceItem.amount

        raceItem.node.removeFromParent()

        onCollect?(
            raceItem.item,
            raceItem.amount
        )
    }

    // MARK: - Reset

    func clearTrack() {

        layer.removeAllChildren()
        items.removeAll()
    }

    func reset() {

        clearTrack()

        spawnTimers.removeAll()
        collectedItems.removeAll()
    }
}
