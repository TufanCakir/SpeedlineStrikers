//
//  EventsView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct EventsView: View {
    let onBack: () -> Void
    let onSelect: (GameEvent) -> Void

    private let manager = EventManager.shared
    private let inventory = InventoryManager.shared

    var body: some View {
        VStack(spacing: 12) {
            GameHeader(title: "EVENTS", onBack: onBack)
            ScrollView {
                LazyVStack(spacing: 12) {
                    if let error = manager.rewardError ?? manager.errorMessage {
                        Label(error, systemImage: "exclamationmark.triangle")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                    if manager.activeEvents.isEmpty
                        && manager.errorMessage == nil
                    {
                        Text("NO ACTIVE EVENTS")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }
                    ForEach(manager.activeEvents) { event in
                        eventCard(event)
                    }
                }
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
            GameFooter()
        }
        .padding(16)
        .foregroundStyle(.white)
        .background(Color.black.ignoresSafeArea())
    }

    private func eventCard(_ event: GameEvent) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Button {
                onSelect(event)
            } label: {
                HStack(spacing: 10) {
                    GameIconView(id: event.icon ?? "event_hyper_evolution")
                        .frame(width: 30, height: 30)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(event.name.uppercased())
                            .font(.headline.weight(.heavy))
                            .italic()
                        Text(event.subtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 4)
                    Image(systemName: "chevron.right")
                        .font(.caption.bold())
                        .foregroundStyle(Color.appBlue)
                }
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint("Open event setup.")

            if let item = manager.item(id: event.itemID) {
                HStack(spacing: 6) {
                    GameIconView(id: item.icon)
                        .frame(width: 18, height: 18)
                    Text(item.name)
                    Spacer()
                    Text(inventory.quantity(of: item.id).formatted())
                        .monospacedDigit().bold()
                }
                .font(.caption)
                .accessibilityElement(children: .combine)
            }

            ForEach(event.objectives ?? []) { objective in
                HStack(spacing: 6) {
                    Text(objective.title)
                        .lineLimit(2)
                    Spacer(minLength: 4)
                    Text(
                        "\(manager.progress(for: objective))/\(objective.target)"
                    )
                    .monospacedDigit()
                    if let reward = objective.rewardCredits {
                        GameIconView(id: "credits")
                            .frame(width: 15, height: 15)
                        Text(reward.formatted())
                            .monospacedDigit()
                        if manager.isClaimed(
                            eventID: event.id,
                            objectiveID: objective.id
                        ) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(Color.appBlue)
                                .accessibilityLabel("Reward received")
                        }
                    }
                }
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.8))
            }
        }
        .padding(12)
        .background(
            Color.white.opacity(0.04),
            in: RoundedRectangle(cornerRadius: 10)
        )
    }
}
