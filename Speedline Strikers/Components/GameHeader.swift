//
//  GameHeader.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 10.12.26.
//

import SwiftUI

struct GameHeader: View {

    var title: String = ""
    var showCredits: Bool = true
    var showEventCurrency: Bool = true
    var onBack: (() -> Void)? = nil

    @State private var showCurrencyPopover = false

    private let eventManager = EventManager.shared
    private let inventoryManager = InventoryManager.shared

    // MARK: - Event Items

    private var eventItems: [GameItem] {

        let itemIDs = Set(
            eventManager.activeEvents.map(\.itemID)
        )

        return eventManager.items.filter {
            itemIDs.contains($0.id)
        }
    }

    // MARK: - Body

    var body: some View {

        HStack(spacing: 12) {

            if let onBack {

                backButton(action: onBack)
            }

            if !title.isEmpty {

                titleView
            }

            Spacer(minLength: 8)

            if showEventCurrency && !eventItems.isEmpty {

                eventCurrencyButton
            }

            if showCredits {

                GameCreditView()
            }
        }
        .frame(minHeight: 44)
    }

    // MARK: - Back Button

    private func backButton(
        action: @escaping () -> Void
    ) -> some View {

        Button(action: action) {

            GameIconView(
                id: "back",
                gradientColors: Color.appGradientColors
            )
            .frame(width: 24, height: 24)
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Back")
    }

    // MARK: - Title

    private var titleView: some View {

        Text(title.uppercased())
            .font(.title3.weight(.heavy))
            .italic()
            .foregroundStyle(
                LinearGradient(
                    colors: Color.appGradientColors,
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .lineLimit(1)
            .minimumScaleFactor(0.75)
            .accessibilityAddTraits(.isHeader)
    }

    // MARK: - Event Currency Button

    private var eventCurrencyButton: some View {

        Button {

            showCurrencyPopover.toggle()

        } label: {

            HStack(spacing: 4) {

                GameIconView(
                    id: "event_hyper_evolution",
                    gradientColors: Color.appGradientColors
                )
                .frame(width: 22, height: 22)

                Image(
                    systemName: showCurrencyPopover
                        ? "chevron.up"
                        : "chevron.down"
                )
                .font(.caption2.weight(.bold))
                .foregroundStyle(Color.appBlue)
            }
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Event currencies")
        .accessibilityHint("Show collected event items")
        .popover(
            isPresented: $showCurrencyPopover,
            arrowEdge: .top
        ) {

            eventCurrencyContent
                .presentationCompactAdaptation(.popover)
                .preferredColorScheme(.dark)
        }
    }

    // MARK: - Event Currency Content

    private var eventCurrencyContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("EVENT CURRENCIES")
                .font(.headline.weight(.black))
                .italic()
                .foregroundStyle(
                    LinearGradient(
                        colors: Color.appGradientColors,
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            Divider()

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 16) {
                    ForEach(eventItems) { item in
                        eventCurrencyRow(item)
                    }
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .frame(maxHeight: 350)
        }
        .padding(20)
        .frame(width: 300)
        .foregroundStyle(.white)
    }

    // MARK: - Event Currency Row

    private func eventCurrencyRow(
        _ item: GameItem
    ) -> some View {

        HStack(spacing: 12) {

            GameIconView(id: item.icon)
                .frame(width: 28, height: 28)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {

                Text(item.name.uppercased())
                    .font(.subheadline.weight(.heavy))
                    .italic()

                if let event = eventManager.activeEvents.first(
                    where: { $0.itemID == item.id }
                ) {

                    Text(event.name)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Text(
                inventoryManager
                    .quantity(of: item.id)
                    .formatted()
            )
            .font(.headline.monospacedDigit().weight(.heavy))
            .foregroundStyle(Color.appBlue)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Preview

#Preview("Game Header") {

    VStack {

        GameHeader(
            title: "GARAGE",
            onBack: {
                print("Back")
            }
        )

        Spacer()
    }
    .foregroundStyle(.white)
    .background(Color.black.ignoresSafeArea())
    .preferredColorScheme(.dark)
}
