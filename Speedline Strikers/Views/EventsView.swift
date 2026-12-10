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

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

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
                title: "EVENTS",
                onBack: onBack
            )

            ScrollView {

                LazyVStack(spacing: 20) {

                    errorSection

                    if manager.activeEvents.isEmpty {

                        if manager.errorMessage == nil {
                            emptyView
                        }

                    } else {

                        ForEach(manager.activeEvents) { event in

                            eventSection(event)

                            if event.id != manager.activeEvents.last?.id {
                                sectionDivider
                            }
                        }
                    }
                }
            }
            .scrollIndicators(.hidden)

            GameFooter()
        }
        .foregroundStyle(Color.appWhite)
        .background(Color.black.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .tint(.appBlue)
    }

    // MARK: - Event Section

    private func eventSection(
        _ event: GameEvent
    ) -> some View {

        VStack(alignment: .leading, spacing: 16) {

            eventHeader(event)

            if let item = manager.item(id: event.itemID) {

                currencyRow(item)
            }

            if let objectives = event.objectives,
                !objectives.isEmpty
            {

                sectionDivider

                sectionTitle("EVENT OBJECTIVES")

                VStack(spacing: 14) {

                    ForEach(objectives) { objective in

                        objectiveRow(
                            objective,
                            eventID: event.id
                        )
                    }
                }
            }

            sectionDivider

            eventButton(event)
        }
    }

    // MARK: - Event Header

    private func eventHeader(
        _ event: GameEvent
    ) -> some View {

        Button {

            onSelect(event)

        } label: {

            HStack(spacing: 12) {

                Rectangle()
                    .fill(Color.appBlue)
                    .frame(width: 3, height: 40)

                GameIconView(
                    id: event.icon ?? "event_hyper_evolution"
                )
                .frame(width: 36, height: 36)

                VStack(alignment: .leading, spacing: 4) {

                    Text(event.name.uppercased())
                        .font(.title2.weight(.black))
                        .italic()
                        .foregroundStyle(brandGradient)

                    Text(event.subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.caption.bold())
                    .foregroundStyle(Color.appBlue)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint("Open event setup")
    }

    // MARK: - Event Currency

    private func currencyRow(
        _ item: GameItem
    ) -> some View {

        let quantity = inventory.quantity(of: item.id)

        return HStack(spacing: 10) {

            GameIconView(id: item.icon)
                .frame(width: 22, height: 22)

            Text(item.name.uppercased())
                .font(.caption.weight(.heavy))

            Spacer()

            Text(quantity.formatted())
                .font(.headline.weight(.heavy))
                .italic()
                .monospacedDigit()
                .foregroundStyle(Color.appBlue)
                .contentTransition(
                    reduceMotion ? .identity : .numericText()
                )
                .animation(
                    reduceMotion
                        ? nil
                        : .easeInOut(duration: 0.2),
                    value: quantity
                )
        }
        .frame(minHeight: 32)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Objective

    private func objectiveRow(
        _ objective: EventObjective,
        eventID: String
    ) -> some View {

        let current = manager.progress(for: objective)

        let completed = current >= objective.target

        let claimed = manager.isClaimed(
            eventID: eventID,
            objectiveID: objective.id
        )

        let progress = min(
            max(
                Double(current)
                    / Double(max(1, objective.target)),
                0
            ),
            1
        )

        let color: Color =
            completed
            ? .green
            : .appBlue

        return VStack(alignment: .leading, spacing: 8) {

            HStack(spacing: 8) {

                Text(objective.title)
                    .font(.subheadline.weight(.medium))

                Spacer(minLength: 8)

                if completed {

                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                        .accessibilityLabel("Objective completed")

                } else {

                    Text(
                        progress.formatted(
                            .percent.precision(
                                .fractionLength(0)
                            )
                        )
                    )
                    .font(.caption.weight(.heavy))
                    .monospacedDigit()
                    .foregroundStyle(Color.appBlue)
                }
            }

            ProgressView(value: progress)
                .tint(color)
                .animation(
                    reduceMotion
                        ? nil
                        : .easeInOut(duration: 0.2),
                    value: progress
                )
                .accessibilityLabel("Objective progress")

            HStack(spacing: 6) {

                Text(
                    "\(current.formatted()) / \(objective.target.formatted())"
                )
                .monospacedDigit()
                .foregroundStyle(.secondary)

                Spacer()

                if let reward = objective.rewardCredits {

                    rewardView(
                        reward,
                        claimed: claimed
                    )
                }
            }
            .font(.caption2.weight(.medium))
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Reward

    private func rewardView(
        _ reward: Int,
        claimed: Bool
    ) -> some View {

        HStack(spacing: 4) {

            GameIconView(
                id: "credits",
                gradientColors: [
                    claimed ? .green : .appBlue
                ]
            )
            .frame(width: 14, height: 14)

            Text(
                claimed
                    ? "+\(reward.formatted()) CR"
                    : "\(reward.formatted()) CR"
            )
            .monospacedDigit()
            .fontWeight(.heavy)

            if claimed {

                Text("RECEIVED")
                    .fontWeight(.bold)
            }
        }
        .foregroundStyle(
            claimed ? Color.green : Color.appBlue
        )
    }

    // MARK: - Event Button

    private func eventButton(
        _ event: GameEvent
    ) -> some View {

        Button {

            onSelect(event)

        } label: {

            HStack(spacing: 8) {

                Spacer()

                Text("ENTER EVENT")
                    .font(.subheadline.weight(.black))
                    .italic()

                Image(systemName: "chevron.right")
                    .font(.caption.bold())
            }
            .foregroundStyle(Color.appBlue)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint("Open event setup")
    }

    // MARK: - Empty State

    private var emptyView: some View {

        ContentUnavailableView {

            VStack(spacing: 12) {

                GameIconView(id: "event_hyper_evolution")
                    .frame(width: 48, height: 48)
                    .opacity(0.5)

                Text("NO ACTIVE EVENTS")
                    .font(.headline.weight(.black))
                    .italic()
            }

        } description: {

            Text("Available events will appear here.")
                .font(.caption)
        }
    }

    // MARK: - Error

    @ViewBuilder
    private var errorSection: some View {

        if let error = manager.rewardError
            ?? manager.errorMessage
        {

            Label(
                error,
                systemImage: "exclamationmark.triangle"
            )
            .font(.caption)
            .foregroundStyle(.orange)
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
        }
    }

    // MARK: - Section Title

    private func sectionTitle(
        _ title: String
    ) -> some View {

        Text(title)
            .font(.caption2.weight(.heavy))
            .tracking(3)
            .foregroundStyle(brandGradient)
            .accessibilityAddTraits(.isHeader)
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

#Preview("Events") {

    EventsView(
        onBack: {
            print("Back")
        },
        onSelect: { event in
            print("Selected event: \(event.name)")
        }
    )
    .preferredColorScheme(.dark)
}
