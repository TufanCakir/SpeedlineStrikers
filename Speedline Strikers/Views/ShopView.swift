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
    private let evolution = EvolutionManager.shared

    private var currentEvolution: HypercarEvolution {
        isOwned ? evolution.evolution(for: car.id) : .standard
    }

    private var effectiveStats: EvolutionStats {
        evolution.stats(for: car, evolution: currentEvolution)
    }

    private var car: Hypercar {
        Hypercar.catalog[currentIndex]
    }

    private var ownedIDs: [String] {
        ownedCars.components(separatedBy: ",")
    }

    private var isOwned: Bool {
        ownedIDs.contains(car.id)
    }

    private var isEquipped: Bool {
        selectedCar == car.id
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    GameHeader(title: "GARAGE", onBack: onBack)
                    vehicleView
                    navigationView
                    statsView
                    abilityView
                    purchaseButton
                    NavigationLink("HYPER WORKSHOP") {
                        WorkshopView(
                            initialCarID: isOwned ? car.id : selectedCar
                        )
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
            }
            .navigationTitle("Hypercars")
            .navigationBarTitleDisplayMode(.inline)
            .background(.black)
        }
        .preferredColorScheme(.dark)
        .tint(.appBlue)
    }

    // MARK: - Vehicle

    private var vehicleView: some View {
        VStack(spacing: 12) {

            Text(car.rarity)
                .font(.caption.bold())
                .tracking(4)
                .foregroundStyle(car.color)

            Text(car.name)
                .font(.largeTitle.bold().italic())

            Text(
                "MK \(currentEvolution.level) — \(currentEvolution.name.uppercased())"
            )
            .font(.caption.bold())
            .foregroundStyle(Color.appBlue)
            WorkshopVehiclePreview(car: car, evolution: currentEvolution)
                .frame(height: 240)

        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            .white.opacity(0.04),
            in: RoundedRectangle(cornerRadius: 24)
        )
    }

    // MARK: - Navigation

    private var navigationView: some View {
        HStack {

            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    currentIndex =
                        (currentIndex - 1
                            + Hypercar.catalog.count) % Hypercar.catalog.count
                }
            } label: {
                Image(systemName: "chevron.left")
                    .frame(width: 44, height: 44)
            }

            Spacer()

            ForEach(Hypercar.catalog.indices, id: \.self) { index in
                Circle()
                    .fill(
                        currentIndex == index
                            ? Color.appBlue
                            : Color.gray.opacity(0.4)
                    )
                    .frame(width: 7, height: 7)
            }

            Spacer()

            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    currentIndex = (currentIndex + 1) % Hypercar.catalog.count
                }
            } label: {
                Image(systemName: "chevron.right")
                    .frame(width: 44, height: 44)
            }
        }
        .buttonStyle(.plain)
    }

    private var abilityView: some View {
        VStack(alignment: .leading, spacing: 16) {

            Text("SPECIAL ABILITY")
                .font(.caption.bold())
                .tracking(3)
                .foregroundStyle(.secondary)

            HStack(spacing: 16) {

                Image(systemName: car.ability.icon)
                    .font(.system(size: 28))
                    .foregroundStyle(car.color)
                    .frame(width: 60, height: 60)
                    .background(
                        car.color.opacity(0.12),
                        in: RoundedRectangle(cornerRadius: 12)
                    )

                VStack(alignment: .leading, spacing: 6) {

                    Text(car.ability.rawValue)
                        .font(.title3.bold().italic())

                    Text(car.ability.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }

            Divider()

            if car.ability.cooldown > 0 {

                HStack {
                    Label(
                        "\(Int(car.ability.duration))s Duration",
                        systemImage: "bolt.fill"
                    )

                    Spacer()

                    Label(
                        "\(Int(car.ability.cooldown))s Cooldown",
                        systemImage: "timer"
                    )
                }
                .font(.caption.monospaced())
                .foregroundStyle(car.color)

            } else {

                Label(
                    "PASSIVE ABILITY",
                    systemImage: "infinity"
                )
                .font(.caption.bold())
                .foregroundStyle(car.color)
            }
        }
        .padding()
        .background(
            .white.opacity(0.04),
            in: RoundedRectangle(cornerRadius: 16)
        )
    }

    // MARK: - Stats

    private var statsView: some View {
        VStack(spacing: 16) {

            statRow(
                title: "TOP SPEED",
                value: "\(Int(effectiveStats.maxSpeed * 0.24)) KM/H",
                progress: effectiveStats.maxSpeed / 3600
            )

            statRow(
                title: "ACCELERATION",
                value: "\(Int(effectiveStats.acceleration))",
                progress: effectiveStats.acceleration / 320
            )

            statRow(
                title: "DURABILITY",
                value: "\(effectiveStats.maxHealth) HP",
                progress: CGFloat(effectiveStats.maxHealth) / 450
            )
        }
    }

    private func statRow(
        title: String,
        value: String,
        progress: CGFloat
    ) -> some View {

        VStack(alignment: .leading, spacing: 8) {

            HStack {
                Text(title)
                    .foregroundStyle(.secondary)

                Spacer()

                Text(value)
                    .bold()
            }
            .font(.caption)

            ProgressView(
                value: Double(min(max(progress, 0), 1))
            )
            .tint(car.color)
        }
    }

    // MARK: - Purchase

    private var purchaseButton: some View {
        Button {
            purchaseOrEquip()
        } label: {
            Text(buttonTitle)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(8)
        }
        .buttonStyle(.borderedProminent)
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
            return "NOT ENOUGH CREDITS"
        }

        return "BUY — \(car.price) CR"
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
        ownedCars += ",\(car.id)"
        selectedCar = car.id
    }
}

#Preview {
    ShopView()
}
