//
//  EventRaceSetupView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct EventRaceSetupView: View {
    let event: GameEvent
    let onBack: () -> Void
    let onStart: (RaceMode, String) -> Void

    @AppStorage(GameStorageKey.ownedCars) private var ownedCars = "striker"
    @AppStorage(GameStorageKey.selectedCar) private var equippedCar = "striker"
    @State private var selectedCarID = ""
    private let energy = EventEnergyManager.shared

    private var cars: [Hypercar] {
        let ids = Set(ownedCars.split(separator: ",").map(String.init)).union([
            "striker"
        ])
        return Hypercar.catalog.filter { ids.contains($0.id) }
    }

    // The event configuration determines its race mode; no player selection is needed.
    private var eventMode: RaceMode? {
        event.allowedModes.lazy.compactMap { id in
            RaceMode.catalog.first { $0.id == id }
        }.first
    }

    var body: some View {
        VStack(spacing: 20) {
            GameHeader(title: event.name, onBack: onBack)
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("EVENT RACE").font(.title.bold().italic())
                    Text(event.description).foregroundStyle(.secondary)
                    if let item = EventManager.shared.item(id: event.itemID) {
                        Label(
                            "Collect \(item.name)",
                            systemImage: "hexagon.fill"
                        )
                        .foregroundStyle(Color.appBlue)
                    }
                    if let ids = event.trackIDs, !ids.isEmpty {
                        let tracks: [RaceTrack] =
                            (try? GameDataLoader.load("tracks")) ?? []
                        let names = ids.compactMap { id in
                            tracks.first { $0.id == id }?.name
                        }
                        Text("Tracks: \(names.formatted(.list(type: .and)))")
                            .font(.caption).foregroundStyle(.secondary)
                    }

                    Text("SELECT HYPERCAR").font(.headline)
                    Picker("Hypercar", selection: $selectedCarID) {
                        ForEach(cars) { car in Text(car.name).tag(car.id) }
                    }
                    .pickerStyle(.menu)
                    if let car = cars.first(where: { $0.id == selectedCarID }) {
                        WorkshopVehiclePreview(
                            car: car,
                            evolution: EvolutionManager.shared.evolution(
                                for: car.id
                            )
                        )
                    }

                    EventEnergyStatus(
                        energy: energy,
                        selectionValid: eventMode != nil
                            && cars.contains(where: { $0.id == selectedCarID })
                    ) {
                        if let mode = eventMode,
                            cars.contains(where: { $0.id == selectedCarID })
                        {
                            onStart(mode, selectedCarID)
                        }
                    }
                }
                .frame(maxWidth: 520, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            GameFooter()
        }
        .padding(24)
        .foregroundStyle(.white)
        .background(Color.black.ignoresSafeArea())
        .onAppear {
            selectedCarID =
                cars.contains { $0.id == equippedCar }
                ? equippedCar : (cars.first?.id ?? "")
        }
    }
}
