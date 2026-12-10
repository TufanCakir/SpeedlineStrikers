//
//  WorkshopVehiclePreview.swift
//  Speedline Strikers
//

import SpriteKit
import SwiftUI

// MARK: - Vehicle Preview

struct WorkshopVehiclePreview: View {

    let car: Hypercar
    let evolution: HypercarEvolution

    var body: some View {
        SpriteView(
            scene: makeScene(),
            options: [.allowsTransparency]
        )
        .id("\(car.id)-\(evolution.level)")
        .frame(height: 170)
        .accessibilityLabel(
            "\(car.name), evolution level \(evolution.level)"
        )
    }

    private func makeScene() -> SKScene {
        let scene = SKScene(
            size: CGSize(width: 180, height: 170)
        )

        scene.scaleMode = .aspectFit
        scene.backgroundColor = .clear

        let vehicle = HypercarNodeFactory.makeNode(
            for: car,
            evolution: evolution
        )

        vehicle.position = CGPoint(x: 90, y: 85)
        vehicle.setScale(evolution.scale * 1.15)

        // Prevent large evolution stages from being clipped.
        let bounds = vehicle.calculateAccumulatedFrame()

        if bounds.width > 0, bounds.height > 0 {
            let fit = min(
                156 / bounds.width,
                150 / bounds.height,
                1
            )

            vehicle.setScale(vehicle.xScale * fit)
        }

        scene.addChild(vehicle)

        return scene
    }
}

// MARK: - Workshop

struct WorkshopView: View {

    let initialCarID: String

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    @AppStorage(GameStorageKey.ownedCars)
    private var ownedCars = "striker"

    @State private var selectedID: String
    @State private var upgraded = false
    @State private var showCarPicker = false

    private let evolution = EvolutionManager.shared
    private let inventory = InventoryManager.shared

    init(initialCarID: String) {
        self.initialCarID = initialCarID
        _selectedID = State(initialValue: initialCarID)
    }

    // MARK: - Data

    private var owned: [Hypercar] {
        let ids = Set(
            ownedCars.split(separator: ",").map(String.init)
        )
        .union(["striker"])

        return Hypercar.catalog
            .filter { ids.contains($0.id) }
            .sorted { $0.price < $1.price }
    }

    private var car: Hypercar {
        owned.first { $0.id == selectedID }
            ?? owned.first
            ?? Hypercar.find("striker")
    }

    private var current: HypercarEvolution {
        evolution.evolution(for: car.id)
    }

    private var next: HypercarEvolution? {
        evolution.nextEvolution(for: car.id)
    }

    private var coreBalance: Int {
        inventory.quantity(of: "striker_core")
    }

    private var canUpgrade: Bool {
        evolution.canUpgrade(car.id)
    }

    private var newComponents: [HypercarPart] {
        guard let next else { return [] }

        let existingParts = Set(current.parts)

        return next.parts.filter {
            !existingParts.contains($0)
        }
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 12) {
            GameHeader(
                title: "WORKSHOP",
                showCredits: false
            ) {
                dismiss()
            }

            ScrollView {
                VStack(spacing: 16) {
                    vehicleSelection
                    vehicleInformation
                    evolutionComparison

                    Divider()

                    performanceSection

                    if next != nil {
                        Divider()
                        componentsSection
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
            .defaultScrollAnchor(.top)

            upgradeSection

            GameFooter()
        }
        .padding(.horizontal, 16)
        .background(Color.black.ignoresSafeArea())
        .foregroundStyle(.white)
        .navigationBarBackButtonHidden()
        .preferredColorScheme(.dark)
        .onAppear {
            validateSelection()
        }
        .onChange(of: ownedCars) {
            validateSelection()
        }
        .onChange(of: selectedID) {
            upgraded = false
        }
    }

    // MARK: - Vehicle Selection

    private var vehicleSelection: some View {
        Button {
            showCarPicker.toggle()
        } label: {
            HStack(spacing: 8) {
                GameIconView(id: "car")
                    .frame(width: 24, height: 24)

                Text(car.name.uppercased())
                    .font(.subheadline.weight(.heavy))
                    .italic()

                Spacer()

                Text("\(owned.count)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)

                Image(systemName: "chevron.up.chevron.down")
                    .font(.caption.weight(.bold))
            }
            .foregroundStyle(Color.appBlue)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Select hypercar")
        .accessibilityValue(car.name)
        .popover(isPresented: $showCarPicker) {
            carPickerContent
                .presentationCompactAdaptation(.popover)
                .preferredColorScheme(.dark)
        }
    }

    private var carPickerContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("SELECT HYPERCAR")
                .font(.headline.weight(.heavy))
                .italic()
                .foregroundStyle(Color.appBlue)

            Divider()

            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(owned) { vehicle in
                        Button {
                            selectedID = vehicle.id
                            showCarPicker = false
                        } label: {
                            carPickerRow(vehicle)
                        }
                        .buttonStyle(.plain)

                        if vehicle.id != owned.last?.id {
                            Divider()
                        }
                    }
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.visible)
            .frame(
                height: min(CGFloat(owned.count) * 53, 350)
            )
        }
        .padding(16)
        .frame(width: 300)
    }

    private func carPickerRow(
        _ vehicle: Hypercar
    ) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(vehicle.name.uppercased())
                    .font(.subheadline.weight(.heavy))
                    .italic()
                    .foregroundStyle(.white)

                Text(vehicle.rarity)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(
                "MK \(evolution.evolution(for: vehicle.id).level)"
            )
            .font(.caption.weight(.bold))
            .foregroundStyle(Color.appBlue)

            if car.id == vehicle.id {
                Image(systemName: "checkmark")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color.appBlue)
            }
        }
        .frame(minHeight: 52)
        .contentShape(Rectangle())
        .accessibilityAddTraits(
            car.id == vehicle.id ? .isSelected : []
        )
    }

    // MARK: - Vehicle Information

    private var vehicleInformation: some View {
        VStack(spacing: 4) {
            Text(car.rarity.uppercased())
                .font(.caption.weight(.heavy))
                .tracking(2)
                .foregroundStyle(Color.appBlue)

            Text(car.name.uppercased())
                .font(.title.weight(.heavy))
                .italic()
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
        }
    }

    // MARK: - Evolution Comparison

    private var evolutionComparison: some View {
        HStack(spacing: 8) {
            preview(
                current,
                title: "CURRENT",
                highlighted: false
            )

            if let next {
                Image(systemName: "chevron.right")
                    .font(.title3.weight(.heavy))
                    .foregroundStyle(Color.appBlue)
                    .accessibilityHidden(true)

                preview(
                    next,
                    title: "NEXT",
                    highlighted: true
                )
            }
        }
    }

    private func preview(
        _ value: HypercarEvolution,
        title: String,
        highlighted: Bool
    ) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption2.weight(.heavy))
                .tracking(2)
                .foregroundStyle(.secondary)

            WorkshopVehiclePreview(
                car: car,
                evolution: value
            )

            Text("MK \(value.level)")
                .font(.title2.weight(.heavy))
                .italic()
                .foregroundStyle(
                    highlighted ? Color.appBlue : .white
                )

            Text(value.name.uppercased())
                .font(.caption2.weight(.bold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Performance

    private var performanceSection: some View {
        let now = evolution.stats(
            for: car,
            evolution: current
        )

        let future = evolution.stats(
            for: car,
            evolution: next ?? current
        )

        return VStack(alignment: .leading, spacing: 12) {
            sectionTitle("PERFORMANCE")

            statRow(
                "MAX SPEED",
                current: Int(now.maxSpeed * 0.24),
                next: Int(future.maxSpeed * 0.24),
                unit: "KM/H"
            )

            statRow(
                "ACCELERATION",
                current: Int(now.acceleration),
                next: Int(future.acceleration)
            )

            statRow(
                "MAX HEALTH",
                current: now.maxHealth,
                next: future.maxHealth,
                unit: "HP"
            )
        }
    }

    private func statRow(
        _ title: String,
        current: Int,
        next: Int,
        unit: String = ""
    ) -> some View {
        let difference = next - current

        return HStack(spacing: 8) {
            Text(title)
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)

            Spacer(minLength: 4)

            Text(current.formatted())
                .foregroundStyle(.white)

            if current != next {
                Image(systemName: "arrow.right")
                    .font(.caption2)
                    .foregroundStyle(.secondary)

                Text(next.formatted())
                    .foregroundStyle(Color.appBlue)
            }

            if !unit.isEmpty {
                Text(unit)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            if difference != 0 {
                Text(
                    difference > 0
                        ? "+\(difference)"
                        : "\(difference)"
                )
                .font(.caption2.weight(.heavy))
                .foregroundStyle(
                    difference > 0 ? .green : .red
                )
            }
        }
        .font(.subheadline.weight(.bold))
        .monospacedDigit()
        .accessibilityElement(children: .combine)
    }

    // MARK: - Components

    private var componentsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("NEW COMPONENTS")

            if newComponents.isEmpty {
                Label(
                    "Performance enhancement",
                    systemImage: "bolt.fill"
                )
                .font(.subheadline)
                .foregroundStyle(.secondary)
            } else {
                ForEach(newComponents, id: \.self) { part in
                    HStack(spacing: 10) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(Color.appBlue)

                        Text(part.displayName)
                            .font(.subheadline.weight(.medium))

                        Spacer()
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func componentName(_ identifier: String) -> String {
        identifier
            .replacingOccurrences(
                of: "([a-z0-9])([A-Z])",
                with: "$1 $2",
                options: .regularExpression
            )
            .replacingOccurrences(of: "_", with: " ")
            .capitalized
    }

    // MARK: - Upgrade Section

    private var upgradeSection: some View {
        VStack(spacing: 10) {
            Divider()

            if let next {
                HStack(spacing: 8) {
                    GameIconView(id: "item_striker_core")
                        .frame(width: 24, height: 24)

                    Text("STRIKER CORES")
                        .font(.caption.weight(.heavy))
                        .foregroundStyle(.secondary)

                    Spacer()

                    Text(coreBalance.formatted())
                        .foregroundStyle(
                            coreBalance >= next.cost
                                ? Color.appBlue
                                : .white
                        )

                    Text("/")
                        .foregroundStyle(.secondary)

                    Text(next.cost.formatted())
                }
                .font(.headline.monospacedDigit())

                ProgressView(
                    value: Double(
                        min(max(coreBalance, 0), next.cost)
                    ),
                    total: Double(max(next.cost, 1))
                )
                .tint(Color.appBlue)

                Button {
                    performUpgrade()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.up.circle.fill")

                        Text("EVOLVE TO MK \(next.level)")
                            .fontWeight(.heavy)
                            .italic()
                    }
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 36)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.appBlue)
                .disabled(!canUpgrade)

                if !canUpgrade {
                    let missing = max(
                        next.cost - coreBalance,
                        0
                    )

                    if missing > 0 {
                        Text(
                            "\(missing.formatted()) MORE STRIKER CORES REQUIRED"
                        )
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.secondary)
                    } else {
                        Text("UPGRADE UNAVAILABLE")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.secondary)
                    }
                }
            } else {
                Label(
                    "MAX EVOLUTION",
                    systemImage: "checkmark.seal.fill"
                )
                .font(.headline.weight(.heavy))
                .italic()
                .foregroundStyle(Color.appBlue)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
            }

            if upgraded {
                Label(
                    "EVOLUTION COMPLETE",
                    systemImage: "checkmark.circle.fill"
                )
                .font(.caption.weight(.heavy))
                .foregroundStyle(.green)
            }
        }
    }

    // MARK: - Helpers

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.subheadline.weight(.heavy))
            .italic()
            .foregroundStyle(
                LinearGradient(
                    colors: Color.appGradientColors,
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .accessibilityAddTraits(.isHeader)
    }

    private func validateSelection() {
        guard
            !owned.contains(where: {
                $0.id == selectedID
            })
        else {
            return
        }

        selectedID = owned.first?.id ?? "striker"
    }

    private func performUpgrade() {
        guard canUpgrade else { return }

        withAnimation(
            reduceMotion
                ? nil
                : .easeInOut(duration: 0.2)
        ) {
            upgraded = evolution.upgrade(car.id)
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        WorkshopView(initialCarID: "striker")
    }
    .preferredColorScheme(.dark)
}
