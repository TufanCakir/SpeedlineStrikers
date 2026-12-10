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

    @AppStorage(GameStorageKey.ownedCars)
    private var ownedCars = "striker"

    @AppStorage(GameStorageKey.selectedCar)
    private var equippedCar = "striker"

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    @State private var selectedCarID = ""
    @State private var showCarSelector = false

    @State private var tracks: [RaceTrack] = []

    private let eventManager = EventManager.shared
    private let evolutionManager = EvolutionManager.shared

    // MARK: - Data

    private var cars: [Hypercar] {

        let ids = Set(
            ownedCars.split(separator: ",")
                .map(String.init)
        )
        .union(["striker"])

        return Hypercar.catalog
            .filter { ids.contains($0.id) }
            .sorted { $0.price < $1.price }
    }

    private var selectedCar: Hypercar? {

        cars.first {
            $0.id == selectedCarID
        }
    }

    private var eventMode: RaceMode? {

        event.allowedModes.lazy.compactMap { id in

            RaceMode.catalog.first {
                $0.id == id
            }

        }.first
    }

    private var eventItem: GameItem? {

        eventManager.item(id: event.itemID)
    }

    private var trackNames: [String] {

        (event.trackIDs ?? []).compactMap { id in

            tracks.first {
                $0.id == id
            }?.name
        }
    }

    private var canStart: Bool {

        eventMode != nil && selectedCar != nil
    }

    // MARK: - Appearance

    private var brandGradient: LinearGradient {

        LinearGradient(
            colors: Color.appGradientColors,
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    // MARK: - Body

    var body: some View {

        VStack(spacing: 12) {

            GameHeader(
                title: event.name,
                onBack: onBack
            )

            ScrollView {

                VStack(spacing: 16) {

                    eventInformation

                    sectionDivider

                    raceInformation

                    sectionDivider

                    vehicleSection
                }
            }
            .scrollIndicators(.hidden)

            sectionDivider

            startButton

            GameFooter()
        }
        .foregroundStyle(Color.appWhite)
        .background(Color.black.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .tint(.appBlue)
        .onAppear {

            configureSelection()

            tracks =
                (try? GameDataLoader.load("tracks")) ?? []
        }
        .onChange(of: ownedCars) { _, _ in

            if selectedCar == nil {
                configureSelection()
            }
        }
    }

    // MARK: - Event Information

    private var eventInformation: some View {

        VStack(alignment: .leading, spacing: 8) {

            sectionTitle("EVENT RACE")

            Text(event.subtitle.uppercased())
                .font(.title.weight(.black))
                .italic()
                .foregroundStyle(brandGradient)

            Text(event.description)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if let item = eventItem {

                HStack(spacing: 8) {

                    GameIconView(id: item.icon)
                        .frame(width: 24, height: 24)

                    Text("COLLECT \(item.name.uppercased())")
                        .font(.caption.weight(.heavy))
                        .italic()
                        .foregroundStyle(Color.appBlue)
                }
                .frame(minHeight: 32)
                .accessibilityElement(children: .combine)
            }
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
    }

    // MARK: - Race Information

    private var raceInformation: some View {

        VStack(spacing: 12) {

            if let mode = eventMode {

                HStack(spacing: 8) {

                    sectionTitle("RACE MODE")

                    Spacer()

                    GameIconView(id: mode.icon)
                        .frame(width: 20, height: 20)

                    Text(mode.name.uppercased())
                        .font(.subheadline.weight(.heavy))
                        .italic()
                }

            } else {

                Label(
                    "Race mode unavailable",
                    systemImage: "exclamationmark.triangle"
                )
                .font(.caption)
                .foregroundStyle(.orange)
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
            }

            if !trackNames.isEmpty {

                HStack(alignment: .top, spacing: 12) {

                    sectionTitle("TRACKS")

                    Spacer(minLength: 8)

                    VStack(alignment: .trailing, spacing: 4) {

                        ForEach(
                            Array(trackNames.enumerated()),
                            id: \.offset
                        ) { _, name in

                            Text(name)
                                .font(.caption.weight(.medium))
                                .multilineTextAlignment(.trailing)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Vehicle Section

    private var vehicleSection: some View {

        VStack(spacing: 12) {

            sectionTitle("SELECT HYPERCAR")
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )

            if let car = selectedCar {

                vehiclePreview(car)

                carSelector(car)

                vehicleStatistics(car)

            } else {

                ContentUnavailableView(
                    "NO HYPERCAR",
                    systemImage: "car",
                    description: Text(
                        "No owned hypercar is available."
                    )
                )
            }
        }
    }

    // MARK: - Vehicle Preview

    private func vehiclePreview(
        _ car: Hypercar
    ) -> some View {

        let evolution = evolutionManager.evolution(
            for: car.id
        )

        return VStack(spacing: 6) {

            Text(car.rarity.uppercased())
                .font(.caption2.weight(.heavy))
                .tracking(3)
                .foregroundStyle(.secondary)

            Text(car.name.uppercased())
                .font(.title2.weight(.black))
                .italic()
                .multilineTextAlignment(.center)

            Text("MK \(evolution.level)")
                .font(.caption.weight(.heavy))
                .foregroundStyle(Color.appBlue)

            WorkshopVehiclePreview(
                car: car,
                evolution: evolution
            )
            .frame(height: 180)
            .id("\(car.id)-\(evolution.level)")
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Car Selector

    private func carSelector(
        _ car: Hypercar
    ) -> some View {

        Button {

            showCarSelector = true

        } label: {

            HStack(spacing: 10) {

                GameIconView(id: "garage")
                    .frame(width: 24, height: 24)

                Text(car.name.uppercased())
                    .font(.subheadline.weight(.heavy))
                    .italic()

                Spacer()

                Text("\(cars.count)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)

                Image(systemName: "chevron.down")
                    .font(.caption.bold())
                    .foregroundStyle(Color.appBlue)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Select hypercar")
        .accessibilityValue(car.name)
        .popover(isPresented: $showCarSelector) {

            carSelectorContent
                .presentationCompactAdaptation(.popover)
                .preferredColorScheme(.dark)
        }
    }

    // MARK: - Car Selector Content

    private var carSelectorContent: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("SELECT HYPERCAR")
                .padding(.horizontal)
                .padding(.top)

            List {

                ForEach(cars) { car in

                    carSelectorRow(car)
                }
            }
            .listStyle(.plain)
        }
        .frame(width: 300, height: 340)
    }

    private func carSelectorRow(
        _ car: Hypercar
    ) -> some View {

        let evolution = evolutionManager.evolution(
            for: car.id
        )

        return Button {

            withAnimation(
                reduceMotion
                    ? nil
                    : .easeInOut(duration: 0.2)
            ) {

                selectedCarID = car.id
            }

            showCarSelector = false

        } label: {

            HStack(spacing: 12) {

                WorkshopVehiclePreview(
                    car: car,
                    evolution: evolution
                )
                .frame(width: 30, height: 48)

                VStack(alignment: .leading, spacing: 4) {

                    Text(car.name.uppercased())
                        .font(.subheadline.weight(.heavy))
                        .italic()

                    Text("\(car.rarity) · MK \(evolution.level)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if selectedCarID == car.id {

                    Image(systemName: "checkmark")
                        .fontWeight(.bold)
                        .foregroundStyle(Color.appBlue)

                } else if equippedCar == car.id {

                    Text("EQUIPPED")
                        .font(.caption2.bold())
                        .foregroundStyle(.secondary)
                }
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(
            selectedCarID == car.id
                ? .isSelected
                : []
        )
    }

    // MARK: - Vehicle Statistics

    private func vehicleStatistics(
        _ car: Hypercar
    ) -> some View {

        HStack(spacing: 12) {

            statistic(
                car.displayedSpeed.formatted(),
                title: "KM/H"
            )

            statistic(
                Int(car.acceleration).formatted(),
                title: "ACC"
            )

            statistic(
                car.maxHealth.formatted(),
                title: "HP"
            )
        }
    }

    private func statistic(
        _ value: String,
        title: String
    ) -> some View {

        VStack(spacing: 4) {

            Text(value)
                .font(.title2.weight(.black))
                .italic()
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(title)
                .font(.caption2.weight(.heavy))
                .tracking(1)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Start Button

    private var startButton: some View {

        Button {

            guard let mode = eventMode,
                let car = selectedCar
            else {
                return
            }

            onStart(mode, car.id)

        } label: {

            HStack(spacing: 10) {

                GameIconView(
                    id: "play",
                    gradientColors: [.white]
                )
                .frame(width: 20, height: 20)

                Text("START EVENT RACE")
                    .font(.headline.weight(.black))
                    .italic()
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 44)
        }
        .buttonStyle(.borderedProminent)
        .disabled(!canStart)
    }

    // MARK: - Selection

    private func configureSelection() {

        selectedCarID =
            cars.contains {
                $0.id == equippedCar
            }
            ? equippedCar
            : (cars.first?.id ?? "")
    }

    // MARK: - Section Title

    private func sectionTitle(
        _ title: String
    ) -> some View {

        Text(title)
            .font(.caption2.weight(.heavy))
            .tracking(3)
            .foregroundStyle(brandGradient)
    }

    // MARK: - Section Divider

    private var sectionDivider: some View {

        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        Color.appBlue,
                        Color.white.opacity(0.15),
                        Color.clear,
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: 1)
    }
}

// MARK: - Preview

#Preview("Event Race Setup") {

    if let event = EventManager.shared.activeEvents.first {

        EventRaceSetupView(
            event: event,
            onBack: {
                print("Back")
            },
            onStart: { mode, carID in

                print("Mode: \(mode.name)")
                print("Hypercar: \(carID)")
            }
        )

    } else {

        ContentUnavailableView(
            "No Events",
            systemImage: "flag"
        )
    }
}
