//
//  ShopView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct ShopView: View {

    var onBack: (() -> Void)? = nil

    @AppStorage(GameStorageKey.credits)
    private var credits = 0

    @AppStorage(GameStorageKey.ownedCars)
    private var ownedCars = "striker"

    @AppStorage(GameStorageKey.selectedCar)
    private var selectedCar = "striker"

    @State private var currentIndex = 0
    @State private var showAbility = false

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    private let evolution = EvolutionManager.shared
    @State private var showCarSelector = false

    // MARK: - Catalog

    private var cars: [Hypercar] {
        Hypercar.catalog.sorted {
            $0.price < $1.price
        }
    }

    private var car: Hypercar {
        cars[currentIndex]
    }

    private var ownedIDs: Set<String> {
        Set(ownedCars.components(separatedBy: ","))
    }

    private var isOwned: Bool {
        ownedIDs.contains(car.id)
    }

    private var isEquipped: Bool {
        isOwned && selectedCar == car.id
    }

    private var currentEvolution: HypercarEvolution {
        isOwned
            ? evolution.evolution(for: car.id)
            : .standard
    }

    private var effectiveStats: EvolutionStats {
        evolution.stats(
            for: car,
            evolution: currentEvolution
        )
    }

    // MARK: - Body

    var body: some View {

        NavigationStack {

            VStack(spacing: 12) {

                GameHeader(
                    title: "GARAGE",
                    onBack: onBack
                )

                ScrollView {

                    VStack(spacing: 16) {

                        vehicleView

                        navigationView

                        sectionDivider

                        statsView

                        sectionDivider

                        abilityView

                        purchaseButton

                        workshopButton
                    }
                    .frame(maxWidth: .infinity)
                }
                .scrollIndicators(.hidden)
                .defaultScrollAnchor(.top)

                GameFooter()
            }
            .foregroundStyle(.white)
            .background(Color.black.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
        .tint(.appBlue)
        .onAppear {

            if let index = cars.firstIndex(
                where: { $0.id == selectedCar }
            ) {
                currentIndex = index
            }
        }
    }

    // MARK: - Vehicle

    private var vehicleView: some View {

        VStack(spacing: 6) {

            Text(car.rarity)
                .font(.caption.weight(.heavy))
                .tracking(4)
                .foregroundStyle(car.color)

            Text(car.name.uppercased())
                .font(.system(size: 26, weight: .black))
                .italic()
                .lineLimit(1)
                .minimumScaleFactor(0.65)

            Text("MK \(currentEvolution.level)")
                .font(.caption2.weight(.heavy))
                .tracking(3)
                .foregroundStyle(Color.appBlue)

            WorkshopVehiclePreview(
                car: car,
                evolution: currentEvolution
            )
            .frame(height: 180)
            .id(
                "\(car.id)-\(currentEvolution.level)"
            )
        }
        .frame(maxWidth: .infinity)
    }

    private func carSelectorRow(index: Int) -> some View {

        let vehicle = cars[index]
        let owned = ownedIDs.contains(vehicle.id)
        let selected = currentIndex == index

        return Button {

            withAnimation(
                reduceMotion
                    ? nil
                    : .easeInOut(duration: 0.18)
            ) {
                currentIndex = index
            }

            showCarSelector = false

        } label: {

            HStack(spacing: 12) {

                Circle()
                    .fill(vehicle.color)
                    .frame(width: 10, height: 10)

                VStack(alignment: .leading, spacing: 4) {

                    Text(vehicle.name.uppercased())
                        .font(.subheadline.weight(.heavy))
                        .italic()
                        .foregroundStyle(.white)

                    Text(vehicle.rarity)
                        .font(.caption2.bold())
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if selected {

                    Image(systemName: "checkmark")
                        .foregroundStyle(Color.appBlue)

                } else if owned {

                    Text("OWNED")
                        .font(.caption2.bold())
                        .foregroundStyle(.green)

                } else {

                    Text("\(vehicle.price.formatted()) CR")
                        .font(.caption2.monospacedDigit().bold())
                        .foregroundStyle(.secondary)
                }
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    // MARK: - Car Selector

    private var carSelectorView: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("SELECT HYPERCAR")
                .font(.headline.weight(.black))
                .italic()
                .foregroundStyle(Color.appBlue)
                .padding(.horizontal)
                .padding(.top)

            List {

                ForEach(cars.indices, id: \.self) { index in

                    carSelectorRow(index: index)
                }
            }
            .listStyle(.plain)
        }
        .frame(width: 300, height: 380)
    }

    // MARK: - Navigation

    private var navigationView: some View {

        HStack {

            navigationButton(
                icon: "chevron.left",
                direction: -1
            )

            Spacer()

            Button {
                showCarSelector.toggle()
            } label: {

                HStack(spacing: 8) {

                    Text("\(currentIndex + 1) / \(cars.count)")
                        .font(
                            .headline
                                .monospacedDigit()
                                .weight(.heavy)
                        )

                    Image(systemName: "chevron.down")
                        .font(.caption2.bold())
                }
                .foregroundStyle(Color.appBlue)
                .frame(minHeight: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Select hypercar")
            .accessibilityValue(
                "\(currentIndex + 1) of \(cars.count)"
            )
            .popover(isPresented: $showCarSelector) {

                carSelectorView
                    .presentationCompactAdaptation(.popover)
                    .preferredColorScheme(.dark)
            }

            Spacer()

            navigationButton(
                icon: "chevron.right",
                direction: 1
            )
        }
    }

    private func navigationButton(
        icon: String,
        direction: Int
    ) -> some View {

        Button {

            withAnimation(
                reduceMotion
                    ? nil
                    : .easeInOut(duration: 0.18)
            ) {

                currentIndex =
                    (currentIndex + direction + cars.count)
                    % cars.count
            }

        } label: {

            Image(systemName: icon)
                .font(.headline.weight(.heavy))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            direction < 0
                ? "Previous hypercar"
                : "Next hypercar"
        )
    }

    // MARK: - Stats

    private var statsView: some View {

        VStack(spacing: 10) {

            statRow(
                title: "TOP SPEED",
                value: "\(Int(effectiveStats.maxSpeed * 0.24)) KM/H",
                progress: effectiveStats.maxSpeed / 4100
            )

            statRow(
                title: "ACCELERATION",
                value: "\(Int(effectiveStats.acceleration))",
                progress: effectiveStats.acceleration / 350
            )

            statRow(
                title: "DURABILITY",
                value: "\(effectiveStats.maxHealth) HP",
                progress: CGFloat(effectiveStats.maxHealth) / 500
            )
        }
    }

    private func statRow(
        title: String,
        value: String,
        progress: CGFloat
    ) -> some View {

        VStack(alignment: .leading, spacing: 5) {

            HStack {

                Text(title)
                    .font(.caption2.weight(.bold))
                    .tracking(1)
                    .foregroundStyle(.secondary)

                Spacer()

                Text(value)
                    .font(.caption.monospacedDigit().bold())
            }

            ProgressView(
                value: Double(
                    min(max(progress, 0), 1)
                )
            )
            .tint(car.color)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Ability

    private var abilityView: some View {

        Button {

            showAbility.toggle()

        } label: {

            HStack(spacing: 12) {

                GameIconView(id: car.ability.icon)
                    .frame(width: 30, height: 30)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 4) {

                    Text("SPECIAL ABILITY")
                        .font(.caption2.weight(.bold))
                        .tracking(2)
                        .foregroundStyle(.secondary)

                    Text(car.ability.rawValue.uppercased())
                        .font(.headline.weight(.heavy))
                        .italic()
                        .foregroundStyle(.white)
                }

                Spacer()

                Image(systemName: "info.circle")
                    .font(.title3)
                    .foregroundStyle(Color.appBlue)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint("Show ability details")
        .popover(isPresented: $showAbility) {

            abilityDetails
                .presentationCompactAdaptation(.popover)
                .preferredColorScheme(.dark)
        }
    }

    // MARK: - Ability Popover

    private var abilityDetails: some View {

        VStack(alignment: .leading, spacing: 12) {

            HStack(spacing: 12) {

                GameIconView(id: car.ability.icon)
                    .frame(width: 32, height: 32)

                Text(car.ability.rawValue.uppercased())
                    .font(.headline.weight(.black))
                    .italic()
            }

            Divider()

            Text(car.ability.description)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(
                    horizontal: false,
                    vertical: true
                )

            if car.ability.cooldown > 0 {

                Label(
                    "\(Int(car.ability.duration))s Duration",
                    systemImage: "bolt.fill"
                )

                Label(
                    "\(Int(car.ability.cooldown))s Cooldown",
                    systemImage: "timer"
                )

            } else {

                Label(
                    "PASSIVE ABILITY",
                    systemImage: "infinity"
                )
            }
        }
        .font(.caption.weight(.bold))
        .foregroundStyle(Color.appBlue)
        .padding(20)
        .frame(width: 260, alignment: .leading)
    }

    // MARK: - Purchase

    private var purchaseButton: some View {

        Button {

            purchaseOrEquip()

        } label: {

            Text(buttonTitle)
                .font(.headline.weight(.black))
                .italic()
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
        }
        .buttonStyle(.borderedProminent)
        .tint(Color.appBlue)
        .disabled(
            isEquipped || (!isOwned && credits < car.price)
        )
    }

    private var buttonTitle: String {

        if isEquipped {
            return "EQUIPPED"
        }

        if isOwned {
            return "EQUIP HYPERCAR"
        }

        if credits < car.price {
            return "NEED \((car.price - credits).formatted()) MORE CR"
        }

        return "BUY — \(car.price.formatted()) CR"
    }

    private func purchaseOrEquip() {

        if isOwned {

            selectedCar = car.id
            return
        }

        guard credits >= car.price else {
            return
        }

        credits -= car.price

        var updatedIDs = ownedIDs
        updatedIDs.insert(car.id)

        ownedCars =
            updatedIDs
            .sorted()
            .joined(separator: ",")

        selectedCar = car.id
    }

    // MARK: - Workshop

    private var workshopButton: some View {

        NavigationLink {

            WorkshopView(
                initialCarID: isOwned
                    ? car.id
                    : selectedCar
            )
            .toolbar(.visible, for: .navigationBar)

        } label: {

            HStack(spacing: 8) {

                Image(systemName: "wrench.and.screwdriver")

                Text("HYPER WORKSHOP")
                    .fontWeight(.heavy)
                    .italic()

                Image(systemName: "chevron.right.2")
                    .font(.caption.bold())
            }
            .font(.subheadline)
            .foregroundStyle(Color.appBlue)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 44)
        }
        .buttonStyle(.plain)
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

#Preview("Garage") {

    ShopView()
        .preferredColorScheme(.dark)
}
