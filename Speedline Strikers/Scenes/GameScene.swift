//
//  GameScene.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SpriteKit
import SwiftUI
import UIKit

final class GameScene: SKScene {

    private let settings = GameSettings.shared

    // MARK: - Race Records

    private var raceID = UUID()

    private var raceTopSpeed: CGFloat = 0

    private var raceCollisions = 0

    private var raceCompleted = false

    private var isNewPersonalRecord = false

    // MARK: - Ability System

    private var abilityRemaining: TimeInterval = 0

    private var abilityCooldown: TimeInterval = 0

    private let abilityEffect = SKNode()

    var currentAbility: HypercarAbility {
        selectedHypercar.ability
    }

    var isAbilityActive: Bool {
        abilityRemaining > 0
    }

    var remainingAbilityDuration: TimeInterval {
        abilityRemaining
    }

    var remainingCooldown: TimeInterval {
        abilityCooldown
    }

    var currentHypercarColor: Color {
        selectedHypercar.color
    }

    var isAbilityReady: Bool {

        gameState == .racing
            && !currentAbility.isPassive
            && abilityCooldown <= 0
            && !isAbilityActive
    }

    var raceMode: RaceMode = .standard

    private var elapsedTime: TimeInterval = 0
    private var clockStartedAt: TimeInterval?
    private var accumulatedRaceTime: TimeInterval = 0

    private func updateRaceClock() {
        guard let startedAt = clockStartedAt else { return }
        elapsedTime =
            accumulatedRaceTime + ProcessInfo.processInfo.systemUptime
            - startedAt
    }

    func setRacePaused(_ paused: Bool) {
        guard isPaused != paused else { return }
        if paused {
            updateRaceClock()
            accumulatedRaceTime = elapsedTime
            clockStartedAt = nil
        } else if gameState == .racing {
            clockStartedAt = ProcessInfo.processInfo.systemUptime
            lastUpdateTime = 0
        }
        isPaused = paused
    }

    func leaveRace() {
        guard gameState == .racing else { return }
        updateRaceClock()
        gameState = .gameOver
        clockStartedAt = nil
        saveRaceRecord()
    }

    private let modeLabel = SKLabelNode(
        fontNamed: "HelveticaNeue-Bold"
    )

    private let timerLabel = SKLabelNode(
        fontNamed: "HelveticaNeue-Bold"
    )

    private var isAbilityEffective: Bool {
        currentAbility.isPassive || isAbilityActive
    }

    private var hasShield: Bool {

        isAbilityEffective
            && currentAbility.collisionProtection
    }

    private var boostMultiplier: CGFloat {

        isAbilityEffective
            ? currentAbility.speedMultiplier
            : 1.0
    }

    private var creditMultiplier: Double {

        isAbilityEffective
            ? currentAbility.creditMultiplier
            : 1.0
    }

    private var selectedHypercar = Hypercar.catalog[0]

    // MARK: - Configuration

    private let royalBlue = UIColor(Color.appBlue)

    private let laneCount = 3
    private let markerSpacing: CGFloat = 110
    private let levelLength: CGFloat = 800

    private var laneWidth: CGFloat {
        min(95, size.width * 0.28)
    }

    private var roadWidth: CGFloat {
        laneWidth * CGFloat(laneCount)
    }

    // MARK: - Game State

    private enum GameState {
        case ready
        case racing
        case gameOver
    }

    private var gameState: GameState = .ready

    private var currentLane = 1
    private var drivingSpeed: CGFloat = 300
    private var maxSpeed: CGFloat = 1100
    private var acceleration: CGFloat = 65
    private var raceCredits = 0
    private var distance: CGFloat = 0
    private var level = 1
    private var overtakes = 0
    private var health = 100

    private var lastUpdateTime: TimeInterval = 0
    private var spawnTimer: TimeInterval = 0
    private var damageCooldown: CGFloat = 0

    // MARK: - Layers

    private let roadLayer = SKNode()
    private let trafficLayer = SKNode()
    private let effectsLayer = SKNode()
    private let playerLayer = SKNode()
    private let hudLayer = SKNode()
    private let overlayLayer = SKNode()

    // MARK: - Nodes

    private var playerCar = SKNode()
    private var roadSurface = SKSpriteNode()

    private var roadMarkers: [SKSpriteNode] = []
    private var speedlines: [SKSpriteNode] = []
    private var enemyPool: [SKNode] = []

    private var markerLoopHeight: CGFloat = 0

    // MARK: - Traffic

    private struct TrafficCar {
        let node: SKNode
        let lane: Int
        let speedFactor: CGFloat
        var passed = false
        var collided = false
    }

    private var traffic: [TrafficCar] = []

    // MARK: - HUD

    private let speedLabel = SKLabelNode(
        fontNamed: "HelveticaNeue-BoldItalic"
    )

    private let levelLabel = SKLabelNode(
        fontNamed: "HelveticaNeue-Bold"
    )

    private let distanceLabel = SKLabelNode(
        fontNamed: "HelveticaNeue-Medium"
    )

    private let healthLabel = SKLabelNode(
        fontNamed: "HelveticaNeue-Bold"
    )

    private let overtakeLabel = SKLabelNode(
        fontNamed: "HelveticaNeue-Medium"
    )

    private let progressBar = SKSpriteNode(
        color: UIColor(Color.appBlue),
        size: .zero
    )

    // MARK: - Scene Lifecycle

    override func didMove(to view: SKView) {

        anchorPoint = CGPoint(x: 0.5, y: 0.5)

        backgroundColor = .black

        let maximumFPS =
            view.window?.windowScene?.screen.maximumFramesPerSecond
            ?? 60

        view.preferredFramesPerSecond = min(
            max(settings.frameRate, 30),
            maximumFPS
        )

        setupLayers()

        startRace()
    }

    func activateAbility() {

        guard isAbilityReady else {
            return
        }

        abilityRemaining = currentAbility.duration
        abilityCooldown = currentAbility.cooldown

        if boostMultiplier > 1 {
            GameMusicManager.shared.select("nitro")
            drivingSpeed = maxSpeed * boostMultiplier
        }

        setupAbilityEffect()
        showAbilityAnnouncement()
    }

    private func showAbilityAnnouncement() {

        let label = SKLabelNode(
            fontNamed: "HelveticaNeue-BoldItalic"
        )

        label.text = currentAbility.rawValue.uppercased()
        label.fontSize = 24
        label.fontColor = UIColor(selectedHypercar.color)

        label.position = CGPoint(
            x: 0,
            y: playerCar.position.y + 110
        )

        hudLayer.addChild(label)

        label.run(
            .sequence([
                .wait(forDuration: 0.8),
                .fadeOut(withDuration: 0.3),
                .removeFromParent(),
            ])
        )
    }

    private func updateAbility(_ dt: TimeInterval) {

        abilityCooldown = max(
            0,
            abilityCooldown - dt
        )

        guard isAbilityActive else {
            return
        }

        abilityRemaining = max(
            0,
            abilityRemaining - dt
        )

        if abilityRemaining == 0 {
            if currentAbility.speedMultiplier > 1 {
                GameMusicManager.shared.select("race")
            }
            finishAbility()
        }
    }

    private func finishAbility() {
        if gameState == .racing && isAbilityActive
            && currentAbility.speedMultiplier > 1
        {
            GameMusicManager.shared.select("race")
        }
        abilityRemaining = 0

        abilityEffect.removeAllActions()
        abilityEffect.removeAllChildren()
        abilityEffect.removeFromParent()

        drivingSpeed = min(
            drivingSpeed,
            maxSpeed
        )
    }

    private func setupLayers() {
        let layers = [
            roadLayer,
            effectsLayer,
            trafficLayer,
            playerLayer,
            hudLayer,
            overlayLayer,
        ]

        for (index, layer) in layers.enumerated() {
            layer.zPosition = CGFloat(index * 10)

            if layer.parent == nil {
                addChild(layer)
            }
        }
    }

    private func updateRaceMode() {

        updateRaceClock()

        if let timeLimit = raceMode.timeLimit {

            let remaining = max(
                0,
                timeLimit - elapsedTime
            )

            timerLabel.text = "\(Int(ceil(remaining))) SEC"

            if remaining <= 0 {

                elapsedTime = timeLimit

                raceCompleted = true

                finishRace()

                return
            }
        }

        if let distanceGoal = raceMode.distanceGoal {

            if distance >= distanceGoal {

                distance = distanceGoal

                raceCompleted = true

                finishRace()
            }
        }
    }

    // MARK: - Save Race Record

    private func saveRaceRecord() {

        let manager = RecordManager.shared

        let record = RaceRecord(
            id: raceID,
            date: Date(),
            modeID: raceMode.id,
            hypercarID: selectedHypercar.id,
            distance: Double(distance),
            duration: elapsedTime,
            level: level,
            overtakes: overtakes,
            collisions: raceCollisions,
            topSpeed: Double(raceTopSpeed),
            credits: raceCredits,
            completed: raceCompleted
        )

        manager.add(record)

        isNewPersonalRecord =
            manager.bestRecord(for: raceMode.id)?.id
            == record.id
    }

    // MARK: - Start / Restart

    private func startRace() {
        raceID = UUID()

        raceTopSpeed = 0

        raceCollisions = 0

        raceCompleted = false

        isNewPersonalRecord = false

        roadLayer.removeAllChildren()
        trafficLayer.removeAllChildren()
        effectsLayer.removeAllChildren()
        playerLayer.removeAllChildren()
        hudLayer.removeAllChildren()
        overlayLayer.removeAllChildren()

        roadMarkers.removeAll()
        speedlines.removeAll()
        traffic.removeAll()
        enemyPool.removeAll()

        // Selected Hypercar

        let selectedID =
            UserDefaults.standard.string(
                forKey: GameStorageKey.selectedCar
            ) ?? "striker"

        selectedHypercar = Hypercar.find(selectedID)

        // Vehicle Stats

        currentLane = 1
        drivingSpeed = 300

        maxSpeed = selectedHypercar.maxSpeed
        acceleration = selectedHypercar.acceleration
        health = selectedHypercar.maxHealth

        // Reset Race
        raceCredits = 0
        distance = 0
        level = 1
        overtakes = 0
        elapsedTime = 0
        lastUpdateTime = 0
        spawnTimer = 0
        damageCooldown = 0

        touchStart = nil

        // Generate World

        setupRoad()
        finishAbility()

        abilityRemaining = 0
        abilityCooldown = 0
        setupPlayer()
        setupSpeedlines()
        setupHUD()

        gameState = .racing
        GameMusicManager.shared.select("race")
        accumulatedRaceTime = 0
        clockStartedAt = isPaused ? nil : ProcessInfo.processInfo.systemUptime
    }

    // MARK: - Game Loop

    override func update(_ currentTime: TimeInterval) {

        guard gameState == .racing else {
            return
        }

        guard lastUpdateTime > 0 else {

            lastUpdateTime = currentTime
            return
        }

        let deltaTime = min(
            max(currentTime - lastUpdateTime, 0),
            1.0 / 30.0
        )

        lastUpdateTime = currentTime

        let dt = CGFloat(deltaTime)

        damageCooldown = max(
            0,
            damageCooldown - dt
        )

        updateAbility(deltaTime)
        updateSpeed(dt)
        updateDistance(dt)

        updateRaceMode()

        guard gameState == .racing else {
            return
        }

        updateLevel()
        updateRoad(dt)
        updateSpeedlines(dt)
        updateTraffic(dt)

        checkCollisions()

        guard gameState == .racing else {
            return
        }

        updateSpawner(deltaTime)
        updateHUD()
    }

    // MARK: - Driving

    private func updateSpeed(_ dt: CGFloat) {

        let targetSpeed = maxSpeed * boostMultiplier

        drivingSpeed = min(
            drivingSpeed + acceleration * dt,
            targetSpeed
        )

        raceTopSpeed = max(
            raceTopSpeed,
            drivingSpeed * 0.24
        )
    }

    private func updateDistance(_ dt: CGFloat) {
        distance += drivingSpeed * dt * 0.1
    }
    private func lanePosition(_ lane: Int) -> CGFloat {
        CGFloat(lane - 1) * laneWidth
    }

    private func setupPlayer() {

        playerCar = createHypercarNode(
            primaryColor: UIColor(selectedHypercar.color),
            stripeColor: UIColor(selectedHypercar.stripes),
            spoilerColor: UIColor(selectedHypercar.spoiler),
            cockpitColor: UIColor(selectedHypercar.cockpit),
            wheelColor: UIColor(selectedHypercar.wheels),
            frontWidth: selectedHypercar.frontWidth,
            spoilerWidth: selectedHypercar.spoilerWidth
        )

        playerCar.position = CGPoint(
            x: lanePosition(currentLane),
            y: -size.height * 0.28
        )

        playerLayer.addChild(playerCar)
    }

    private func movePlayer(to lane: Int) {
        guard gameState == .racing else {
            return
        }

        guard (0..<laneCount).contains(lane) else {
            return
        }

        guard lane != currentLane else {
            return
        }

        let direction: CGFloat =
            lane < currentLane ? 1 : -1

        currentLane = lane

        playerCar.removeAction(forKey: "steering")

        let movement = SKAction.moveTo(
            x: lanePosition(lane),
            duration: 0.16
        )

        movement.timingMode = .easeOut

        let tilt = SKAction.rotate(
            toAngle: direction * 0.18,
            duration: 0.07
        )

        let straighten = SKAction.rotate(
            toAngle: 0,
            duration: 0.09
        )

        let steering = SKAction.sequence([
            tilt,
            straighten,
        ])

        playerCar.run(
            .group([movement, steering]),
            withKey: "steering"
        )
    }

    // MARK: - Touch Controls

    private var touchStart: CGPoint?

    override func touchesBegan(
        _ touches: Set<UITouch>,
        with event: UIEvent?
    ) {
        touchStart = nil

        if gameState == .gameOver {
            startRace()
            return
        }

        touchStart = touches.first?.location(in: self)
    }

    override func touchesEnded(
        _ touches: Set<UITouch>,
        with event: UIEvent?
    ) {

        defer {
            touchStart = nil
        }

        guard gameState == .racing,
            let start = touchStart,
            let end = touches.first?.location(in: self)
        else {
            return
        }

        let difference = end.x - start.x

        let isSwipe = abs(difference) > 25

        switch settings.steeringMode {

        case "tap":

            guard !isSwipe else {
                return
            }

            movePlayer(
                to: currentLane + (end.x > 0 ? 1 : -1)
            )

        case "swipe":

            guard isSwipe else {
                return
            }

            movePlayer(
                to: currentLane + (difference > 0 ? 1 : -1)
            )

        default:

            if isSwipe {

                movePlayer(
                    to: currentLane + (difference > 0 ? 1 : -1)
                )

            } else {

                movePlayer(
                    to: currentLane + (end.x > 0 ? 1 : -1)
                )
            }
        }
    }

    override func touchesCancelled(
        _ touches: Set<UITouch>,
        with event: UIEvent?
    ) {
        touchStart = nil
    }

    // MARK: - Procedural Road

    private func setupRoad() {
        roadSurface = SKSpriteNode(
            color: UIColor(white: 0.065, alpha: 1),
            size: CGSize(
                width: roadWidth,
                height: size.height
            )
        )

        roadSurface.zPosition = -1
        roadLayer.addChild(roadSurface)

        let markerCount =
            Int(
                ceil(size.height / markerSpacing)
            ) + 3

        markerLoopHeight =
            CGFloat(markerCount) * markerSpacing

        // Lane markings

        for lane in [-0.5, 0.5] {
            for index in 0..<markerCount {
                let marker = SKSpriteNode(
                    color: royalBlue,
                    size: CGSize(width: 3, height: 48)
                )

                marker.position = CGPoint(
                    x: CGFloat(lane) * laneWidth,
                    y: -size.height / 2
                        + CGFloat(index) * markerSpacing
                )

                marker.alpha = 0.65

                roadMarkers.append(marker)
                roadLayer.addChild(marker)
            }
        }

        // Road borders

        for side in [-1.0, 1.0] {
            let border = SKSpriteNode(
                color: .white,
                size: CGSize(
                    width: 3,
                    height: size.height
                )
            )

            border.position.x =
                CGFloat(side) * roadWidth / 2

            roadLayer.addChild(border)

            // Moving roadside elements

            for index in 0..<markerCount {
                let element = SKSpriteNode(
                    color: royalBlue,
                    size: CGSize(width: 7, height: 35)
                )

                element.position = CGPoint(
                    x: CGFloat(side) * (roadWidth / 2 + 8),
                    y: -size.height / 2
                        + CGFloat(index) * markerSpacing
                )

                roadMarkers.append(element)
                roadLayer.addChild(element)
            }
        }
    }

    private func updateRoad(_ dt: CGFloat) {
        for marker in roadMarkers {
            marker.position.y -= drivingSpeed * dt

            while marker.position.y < -size.height / 2 - 60 {
                marker.position.y += markerLoopHeight
            }
        }
    }

    // MARK: - Procedural Levels

    private func updateLevel() {

        let nextLevel = Int(distance / levelLength) + 1

        guard nextLevel != level else {
            return
        }

        level = nextLevel

        maxSpeed = min(
            selectedHypercar.maxSpeed
                + CGFloat(level - 1) * 90,
            2800
        )

        acceleration = min(
            selectedHypercar.acceleration
                + CGFloat(level - 1) * 5,
            220
        )

        updateTrackTheme()
        showLevelAnnouncement()
        earnCredits(50)
    }

    private func updateTrackTheme() {
        let roadColors: [UIColor] = [
            UIColor(white: 0.065, alpha: 1),
            UIColor(red: 0.025, green: 0.045, blue: 0.09, alpha: 1),
            UIColor(red: 0.04, green: 0.04, blue: 0.12, alpha: 1),
            UIColor(white: 0.025, alpha: 1),
        ]

        let index = (level - 1) % roadColors.count

        roadSurface.color = roadColors[index]

        for marker in roadMarkers {
            marker.color =
                level.isMultiple(of: 3)
                ? .white
                : royalBlue
        }
    }

    private func showLevelAnnouncement() {
        hudLayer.childNode(
            withName: "levelAnnouncement"
        )?.removeFromParent()

        let label = SKLabelNode(
            fontNamed: "HelveticaNeue-BoldItalic"
        )

        label.name = "levelAnnouncement"
        label.text = "LEVEL \(level)"
        label.fontSize = 34
        label.fontColor = .white
        label.position.y = size.height * 0.15
        label.alpha = 0

        hudLayer.addChild(label)

        label.run(
            .sequence([
                .fadeIn(withDuration: 0.2),
                .wait(forDuration: 0.8),
                .fadeOut(withDuration: 0.3),
                .removeFromParent(),
            ])
        )
    }

    // MARK: - Traffic Generator

    private func updateSpawner(_ dt: TimeInterval) {

        spawnTimer += dt

        let baseInterval = max(
            0.65,
            2.0 - Double(level - 1) * 0.09
        )

        let interval =
            baseInterval
            / max(
                0.1,
                raceMode.trafficMultiplier
            )

        if spawnTimer >= interval {

            spawnTimer = 0

            spawnTraffic()
        }
    }

    private func spawnTraffic() {
        let spawnY = size.height / 2 + 70

        // Avoid spawning overlapping cars.

        let availableLanes = (0..<laneCount).filter { lane in
            !traffic.contains { car in
                car.lane == lane && abs(car.node.position.y - spawnY) < 240
            }
        }

        guard let lane = availableLanes.randomElement() else {
            return
        }

        // Reduce the chance of blocking every lane.

        let occupiedLanes = Set(
            traffic.filter {
                abs($0.node.position.y - spawnY) < 220
            }.map(\.lane)
        )

        guard occupiedLanes.count < 2 else {
            return
        }

        let enemy = dequeueEnemy()

        enemy.position = CGPoint(
            x: lanePosition(lane),
            y: spawnY
        )

        enemy.alpha = 1
        enemy.zRotation = 0

        trafficLayer.addChild(enemy)

        traffic.append(
            TrafficCar(
                node: enemy,
                lane: lane,
                speedFactor: CGFloat.random(
                    in: 0.45...0.75
                )
            )
        )
    }

    private func dequeueEnemy() -> SKNode {
        if let enemy = enemyPool.popLast() {
            return enemy
        }

        let colors: [UIColor] = [
            .systemRed,
            .systemOrange,
            .systemPurple,
            .systemGreen,
            .white,
        ]

        return createHypercarNode(
            primaryColor: colors.randomElement() ?? .red
        )
    }

    private func updateTraffic(_ dt: CGFloat) {
        for index in traffic.indices {
            let enemy = traffic[index].node

            enemy.position.y -=
                drivingSpeed * traffic[index].speedFactor * dt

            let passedPlayer =
                enemy.position.y < playerCar.position.y - 90

            if passedPlayer && !traffic[index].passed {
                traffic[index].passed = true

                if !traffic[index].collided {
                    overtakes += 1
                    earnCredits(10)
                }
            }
        }

        traffic.removeAll { car in
            if car.node.position.y < -size.height / 2 - 100 {
                car.node.removeFromParent()

                if enemyPool.count < 12 {
                    enemyPool.append(car.node)
                }

                return true
            }

            return false
        }
    }

    // MARK: - Speedlines

    private func setupSpeedlines() {
        guard settings.speedlinesEnabled else {
            return
        }
        for index in 0..<24 {
            let line = SKSpriteNode(
                color: index.isMultiple(of: 2)
                    ? royalBlue
                    : .white,
                size: CGSize(width: 2, height: 45)
            )

            resetSpeedline(line, randomY: true)

            speedlines.append(line)
            effectsLayer.addChild(line)
        }
    }

    private func resetSpeedline(
        _ line: SKSpriteNode,
        randomY: Bool = false
    ) {
        let side: CGFloat = Bool.random() ? 1 : -1

        let minimumX = roadWidth / 2 + 14
        let maximumX = max(
            minimumX,
            size.width / 2 - 4
        )

        line.position.x =
            side
            * CGFloat.random(
                in: minimumX...maximumX
            )

        line.position.y =
            randomY
            ? CGFloat.random(
                in: -size.height / 2...size.height / 2
            )
            : size.height / 2 + 120

        line.alpha = CGFloat.random(in: 0.15...0.65)
    }

    private func showCreditReward(_ amount: Int) {
        guard settings.floatingRewardsEnabled else {
            return
        }

        let label = SKLabelNode(
            fontNamed: "HelveticaNeue-BoldItalic"
        )

        label.text = "+\(amount) CR"
        label.fontSize = 18
        label.fontColor = royalBlue

        label.position = CGPoint(
            x: playerCar.position.x,
            y: playerCar.position.y + 65
        )

        hudLayer.addChild(label)

        label.run(
            .sequence([
                .group([
                    .moveBy(
                        x: 0,
                        y: 65,
                        duration: 0.8
                    ),
                    .fadeOut(withDuration: 0.8),
                ]),
                .removeFromParent(),
            ])
        )
    }

    private func updateSpeedlines(_ dt: CGFloat) {

        let intensity = min(drivingSpeed / 1800, 2)
        let isBoosting = boostMultiplier > 1

        for (index, line) in speedlines.enumerated() {

            line.position.y -= drivingSpeed * 1.6 * dt

            line.size.height = 20 + intensity * 110
            line.size.width = isBoosting ? 3 : 2

            if isAbilityActive {
                line.color =
                    index.isMultiple(of: 2)
                    ? UIColor(selectedHypercar.color)
                    : .white
            } else {
                line.color =
                    index.isMultiple(of: 2)
                    ? royalBlue
                    : .white
            }

            if line.position.y < -size.height / 2 - 250 {
                resetSpeedline(line)
            }
        }
    }

    // MARK: - Collision System

    private func checkCollisions() {

        guard !hasShield else {
            return
        }

        guard damageCooldown <= 0 else {
            return
        }

        let playerFrame = CGRect(
            x: playerCar.position.x - 19,
            y: playerCar.position.y - 34,
            width: 38,
            height: 68
        )

        for index in traffic.indices {
            guard !traffic[index].collided else {
                continue
            }

            let enemy = traffic[index].node

            let enemyFrame = CGRect(
                x: enemy.position.x - 19,
                y: enemy.position.y - 34,
                width: 38,
                height: 68
            )

            if playerFrame.intersects(enemyFrame) {
                traffic[index].collided = true
                applyDamage()
                break
            }
        }
    }

    private func applyDamage() {

        guard raceMode.collisionDamage > 0 else {
            return
        }

        raceCollisions += 1

        health = max(
            0,
            health - raceMode.collisionDamage
        )

        drivingSpeed = max(
            300,
            drivingSpeed * 0.55
        )

        damageCooldown = 1.2

        playerCar.removeAction(forKey: "damage")
        playerCar.alpha = 1

        if settings.damageFlashEnabled {

            playerCar.run(
                .repeat(
                    .sequence([
                        .fadeAlpha(
                            to: 0.25,
                            duration: 0.1
                        ),
                        .fadeAlpha(
                            to: 1,
                            duration: 0.1
                        ),
                    ]),
                    count: 6
                ),
                withKey: "damage"
            )
        }

        if health == 0 {

            finishRace()
        }
    }

    // MARK: - HUD

    private func setupHUD() {
        let top = size.height / 2 - 55

        configureLabel(
            speedLabel,
            fontSize: 32,
            position: CGPoint(x: 0, y: top - 40)
        )

        configureLabel(
            levelLabel,
            fontSize: 16,
            position: CGPoint(x: 0, y: top)
        )

        configureLabel(
            distanceLabel,
            fontSize: 13,
            position: CGPoint(
                x: -size.width / 2 + 65,
                y: top - 85
            )
        )

        configureLabel(
            healthLabel,
            fontSize: 13,
            position: CGPoint(
                x: size.width / 2 - 65,
                y: top - 85
            )
        )

        configureLabel(
            overtakeLabel,
            fontSize: 14,
            position: CGPoint(
                x: 0,
                y: -size.height / 2 + 45
            )
        )

        configureLabel(
            modeLabel,
            fontSize: 12,
            position: CGPoint(
                x: 0,
                y: top - 108
            )
        )

        modeLabel.text = raceMode.name.uppercased()

        modeLabel.fontColor = UIColor(
            Color(hex: raceMode.accentColor)
        )

        if let timeLimit = raceMode.timeLimit {

            configureLabel(
                timerLabel,
                fontSize: 22,
                position: CGPoint(
                    x: 0,
                    y: top - 140
                )
            )

            timerLabel.text = "\(Int(ceil(timeLimit))) SEC"
            timerLabel.fontColor = .white
        }

        let barWidth = size.width * 0.7

        let barBackground = SKSpriteNode(
            color: UIColor(white: 0.2, alpha: 1),
            size: CGSize(width: barWidth, height: 4)
        )

        barBackground.position.y = top - 58
        hudLayer.addChild(barBackground)

        progressBar.removeFromParent()
        progressBar.anchorPoint = CGPoint(x: 0, y: 0.5)
        progressBar.position = CGPoint(
            x: -barWidth / 2,
            y: top - 58
        )

        progressBar.size = CGSize(width: 0, height: 4)

        hudLayer.addChild(progressBar)

        updateHUD()
    }

    private func configureLabel(
        _ label: SKLabelNode,
        fontSize: CGFloat,
        position: CGPoint
    ) {
        label.removeFromParent()
        label.fontSize = fontSize
        label.fontColor = .white
        label.position = position
        label.verticalAlignmentMode = .center

        hudLayer.addChild(label)
    }

    private func earnCredits(_ amount: Int) {

        let reward = Int(
            Double(amount)
                * creditMultiplier
                * raceMode.creditMultiplier
        )

        guard reward > 0 else {
            return
        }

        let defaults = UserDefaults.standard

        let currentCredits = defaults.integer(
            forKey: GameStorageKey.credits
        )

        defaults.set(
            currentCredits + reward,
            forKey: GameStorageKey.credits
        )

        raceCredits += reward

        showCreditReward(reward)
    }

    private func setupAbilityEffect() {
        abilityEffect.removeAllActions()
        abilityEffect.removeAllChildren()
        abilityEffect.removeFromParent()

        guard settings.abilityEffectsEnabled else {
            return
        }

        abilityEffect.zPosition = -1

        playerCar.addChild(abilityEffect)

        // MARK: - Shield

        if hasShield {

            let shield = SKShapeNode(
                ellipseOf: CGSize(
                    width: 76,
                    height: 110
                )
            )

            shield.strokeColor = UIColor(
                selectedHypercar.color
            )

            shield.fillColor = UIColor(
                selectedHypercar.color
            ).withAlphaComponent(0.08)

            shield.lineWidth = 2

            abilityEffect.addChild(shield)

            shield.run(
                .repeatForever(
                    .sequence([
                        .fadeAlpha(
                            to: 0.4,
                            duration: 0.25
                        ),
                        .fadeAlpha(
                            to: 1,
                            duration: 0.25
                        ),
                    ])
                )
            )
        }

        // MARK: - Nitro

        if boostMultiplier > 1 {

            for x in [-10.0, 10.0] {

                let flame = SKSpriteNode(
                    color: UIColor(Color.appBlue),
                    size: CGSize(
                        width: 7,
                        height: 35
                    )
                )

                flame.anchorPoint = CGPoint(
                    x: 0.5,
                    y: 1
                )

                flame.position = CGPoint(
                    x: x,
                    y: -42
                )

                abilityEffect.addChild(flame)

                flame.run(
                    .repeatForever(
                        .sequence([
                            .scaleY(
                                to: 1.6,
                                duration: 0.08
                            ),
                            .scaleY(
                                to: 0.7,
                                duration: 0.08
                            ),
                        ])
                    )
                )
            }
        }
    }

    private func updateHUD() {

        let speedKMH = drivingSpeed * 0.24

        if settings.speedUnit == "mph" {

            let speedMPH = Int(speedKMH * 0.621371)

            speedLabel.text = "\(speedMPH) MPH"

        } else {

            speedLabel.text = "\(Int(speedKMH)) KM/H"
        }

        levelLabel.text = "LEVEL \(level)"

        distanceLabel.text = "\(Int(distance)) M"

        healthLabel.text = "HP \(health)/\(selectedHypercar.maxHealth)"

        overtakeLabel.text = "OVERTAKES \(overtakes)"

        healthLabel.fontColor =
            health <= 25
            ? .systemRed
            : .white

        let progress =
            distance.truncatingRemainder(
                dividingBy: levelLength
            ) / levelLength

        progressBar.size.width =
            size.width * 0.7 * progress
    }

    // MARK: - Game Over

    private func finishRace() {

        guard gameState == .racing else {
            return
        }

        updateRaceClock()
        if raceCompleted, let timeLimit = raceMode.timeLimit {
            elapsedTime = min(elapsedTime, timeLimit)
        }
        clockStartedAt = nil
        gameState = .gameOver
        GameMusicManager.shared.select("gameOver")

        saveRaceRecord()

        finishAbility()

        playerCar.removeAllActions()
        playerCar.alpha = 1

        overlayLayer.removeAllChildren()
        showPersonalRecord()

        // Background

        let background = SKSpriteNode(
            color: UIColor(white: 0, alpha: 0.88),
            size: size
        )

        background.zPosition = 0

        overlayLayer.addChild(background)

        // Title

        let title = SKLabelNode(
            fontNamed: "HelveticaNeue-BoldItalic"
        )

        title.text =
            raceCompleted
            ? "RACE COMPLETE"
            : "RACE OVER"
        title.fontSize = 38
        title.fontColor = .white
        title.position.y = 90
        title.zPosition = 1

        overlayLayer.addChild(title)

        // Level and Distance

        let result = SKLabelNode(
            fontNamed: "HelveticaNeue-Bold"
        )

        result.text = "LEVEL \(level) / \(Int(distance)) M"
        result.fontSize = 17
        result.fontColor = royalBlue
        result.position.y = 25
        result.zPosition = 1

        overlayLayer.addChild(result)

        // Overtakes

        let overtakesResult = SKLabelNode(
            fontNamed: "HelveticaNeue-Medium"
        )

        overtakesResult.text = "OVERTAKES: \(overtakes)"
        overtakesResult.fontSize = 16
        overtakesResult.fontColor = .white
        overtakesResult.position.y = -10
        overtakesResult.zPosition = 1

        overlayLayer.addChild(overtakesResult)

        // Credits

        let creditsResult = SKLabelNode(
            fontNamed: "HelveticaNeue-Bold"
        )

        creditsResult.text = "+\(raceCredits) CR"
        creditsResult.fontSize = 28
        creditsResult.fontColor = royalBlue
        creditsResult.position.y = -50
        creditsResult.zPosition = 1

        overlayLayer.addChild(creditsResult)

        // Restart

        let restart = SKLabelNode(
            fontNamed: "HelveticaNeue-Medium"
        )

        restart.text = "TAP TO RESTART"
        restart.fontSize = 16
        restart.fontColor = .white
        restart.position.y = -110
        restart.zPosition = 1

        overlayLayer.addChild(restart)
    }

    private func showPersonalRecord() {

        guard isNewPersonalRecord else {
            return
        }

        let label = SKLabelNode(
            fontNamed: "HelveticaNeue-BoldItalic"
        )

        label.text = "NEW PERSONAL RECORD"

        label.fontSize = 18

        label.fontColor = royalBlue

        label.position = CGPoint(
            x: 0,
            y: 145
        )

        label.zPosition = 2

        label.alpha = 0

        overlayLayer.addChild(label)

        label.run(
            .sequence([
                .fadeIn(withDuration: 0.3),
                .repeatForever(
                    .sequence([
                        .fadeAlpha(
                            to: 0.5,
                            duration: 0.6
                        ),
                        .fadeAlpha(
                            to: 1,
                            duration: 0.6
                        ),
                    ])
                ),
            ])
        )
    }

    // MARK: - Hypercar Generator

    private func createHypercarNode(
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
