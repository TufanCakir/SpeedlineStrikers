//
//  WorkshopVehiclePreview.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SpriteKit
import SwiftUI

struct WorkshopVehiclePreview: View {
    let car: Hypercar
    let evolution: HypercarEvolution

    var body: some View {
        SpriteView(scene: makeScene(), options: [.allowsTransparency])
            // SpriteView retains its scene; replace it when the displayed car or level changes.
            .id("\(car.id)-\(evolution.level)")
            .frame(height: 170)
            .accessibilityLabel(
                "\(car.name), evolution level \(evolution.level)"
            )
    }

    private func makeScene() -> SKScene {
        let scene = SKScene(size: CGSize(width: 180, height: 170))
        scene.scaleMode = .aspectFit
        scene.backgroundColor = .clear
        let vehicle = HypercarNodeFactory.makeNode(
            for: car,
            evolution: evolution
        )
        vehicle.position = CGPoint(x: 90, y: 85)
        vehicle.setScale(evolution.scale * 1.15)
        scene.addChild(vehicle)
        return scene
    }
}

struct WorkshopView: View {
    var initialCarID: String
    @Environment(\.dismiss) private var dismiss
    @AppStorage(GameStorageKey.ownedCars) private var ownedCars = "striker"
    @State private var selectedID: String
    @State private var upgraded = false
    private let evolution = EvolutionManager.shared
    private let inventory = InventoryManager.shared

    init(initialCarID: String) {
        self.initialCarID = initialCarID
        _selectedID = State(initialValue: initialCarID)
    }

    private var owned: [Hypercar] {
        let ids = Set(ownedCars.split(separator: ",").map(String.init)).union([
            "striker"
        ])
        return Hypercar.catalog.filter { ids.contains($0.id) }
    }
    private var car: Hypercar { Hypercar.find(selectedID) }
    private var current: HypercarEvolution { evolution.evolution(for: car.id) }
    private var next: HypercarEvolution? {
        evolution.nextEvolution(for: car.id)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                GameHeader(title: "HYPER WORKSHOP", showCredits: false) {
                    dismiss()
                }
                HStack {
                    GameIconView(id: "item_striker_core")
                        .frame(width: 24, height: 24)
                    Text(
                        "\(inventory.quantity(of: "striker_core").formatted()) STRIKER CORES"
                    )
                }
                .foregroundStyle(Color.appBlue)
                .font(.headline)
                Picker("Hypercar", selection: $selectedID) {
                    ForEach(owned) { vehicle in
                        Text(vehicle.name).tag(vehicle.id)
                    }
                }
                .pickerStyle(.menu)
                Text(car.name.uppercased()).font(.title.bold().italic())
                Text(car.rarity).font(.caption.bold()).foregroundStyle(
                    .secondary
                )
                HStack(alignment: .top) {
                    preview(current, title: "CURRENT")
                    if let next { preview(next, title: "NEXT") }
                }
                VStack(alignment: .leading, spacing: 10) {
                    Text("PERFORMANCE").font(.headline)
                    let now = evolution.stats(for: car, evolution: current)
                    let future = evolution.stats(
                        for: car,
                        evolution: next ?? current
                    )
                    stat(
                        "MAX SPEED",
                        Int(now.maxSpeed * 0.24),
                        Int(future.maxSpeed * 0.24),
                        "KM/H"
                    )
                    stat(
                        "ACCELERATION",
                        Int(now.acceleration),
                        Int(future.acceleration),
                        ""
                    )
                    stat("MAX HEALTH", now.maxHealth, future.maxHealth, "HP")
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    .white.opacity(0.06),
                    in: RoundedRectangle(cornerRadius: 12)
                )

                if let next {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("NEW COMPONENTS").font(.headline)
                        Text(componentDescription(next.level)).foregroundStyle(
                            .secondary
                        )
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Button("EVOLVE — \(next.cost) STRIKER CORES") {
                        upgraded = evolution.upgrade(car.id)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!evolution.canUpgrade(car.id))
                    if !evolution.canUpgrade(car.id) {
                        Text("Not enough Striker Cores").font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text("MAX EVOLUTION").font(.headline).foregroundStyle(
                        Color.appBlue
                    )
                }
                if upgraded {
                    Text("EVOLUTION COMPLETE").font(.caption.bold())
                        .foregroundStyle(Color.appBlue)
                }
            }
            .padding(16)
        }
        .background(.black)
        .foregroundStyle(.white)
        .navigationBarBackButtonHidden()
        .onChange(of: selectedID) { upgraded = false }
    }

    private func preview(_ value: HypercarEvolution, title: String) -> some View
    {
        VStack {
            Text(title).font(.caption).foregroundStyle(.secondary)
            WorkshopVehiclePreview(car: car, evolution: value)
            Text("MK \(value.level) — \(value.name.uppercased())")
                .font(.caption.bold()).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    private func stat(
        _ label: String,
        _ current: Int,
        _ next: Int,
        _ unit: String
    ) -> some View {
        HStack {
            Text(label).foregroundStyle(.secondary)
            Spacer()
            Text(
                current == next
                    ? "\(current) \(unit)" : "\(current) → \(next) \(unit)"
            )
            .monospacedDigit()
        }
        .font(.caption)
    }

    private func componentDescription(_ level: Int) -> String {
        switch level {
        case 2: "Side armor and front bumper"
        case 3: "Air intakes, side skirts, wheel arches and spoiler"
        case 4: "Dual exhaust, fins and secondary spoiler"
        case 5: "Hyper wings, front aerodynamics and engine housing"
        default: "Standard chassis"
        }
    }
}
