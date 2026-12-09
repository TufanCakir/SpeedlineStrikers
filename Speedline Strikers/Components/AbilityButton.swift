//
//  AbilityButton.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct AbilityButton: View {

    let scene: GameScene

    private let buttonSize: CGFloat = 64
    private let ringWidth: CGFloat = 3

    // MARK: - State

    private enum AbilityState {
        case passive
        case ready
        case active
        case cooldown
        case unavailable
    }

    private var ability: HypercarAbility {
        scene.currentAbility
    }

    private var state: AbilityState {

        if ability.isPassive {
            return .passive
        }

        if scene.isAbilityActive {
            return .active
        }

        if scene.remainingCooldown > 0 {
            return .cooldown
        }

        return scene.isAbilityReady
            ? .ready
            : .unavailable
    }

    // MARK: - Body

    var body: some View {

        TimelineView(
            .periodic(from: .now, by: 0.1)
        ) { _ in

            Button {
                scene.activateAbility()
            } label: {

                VStack(spacing: 6) {

                    abilityRing

                    statusView

                    Text(ability.name.uppercased())
                        .font(
                            .system(
                                size: 9,
                                weight: .semibold
                            )
                        )
                        .tracking(0.8)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                .frame(minWidth: 90)
            }
            .buttonStyle(.plain)
            .disabled(state != .ready)
            .sensoryFeedback(
                .impact(weight: .medium),
                trigger: scene.isAbilityActive
            ) { oldValue, newValue in
                !oldValue && newValue
            }
            .accessibilityLabel(ability.name)
            .accessibilityValue(status)
            .accessibilityHint(ability.description)
        }
    }

    // MARK: - Ability Ring

    private var abilityRing: some View {

        ZStack {

            Circle()
                .fill(.black.opacity(0.9))

            Circle()
                .strokeBorder(
                    .white.opacity(0.12),
                    lineWidth: ringWidth
                )

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    tintColor,
                    style: StrokeStyle(
                        lineWidth: ringWidth,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
                .padding(ringWidth / 2)

            GameIconView(id: ability.icon)
                .frame(width: 28, height: 28)
                .font(
                    .system(
                        size: 25,
                        weight: .semibold
                    )
                )
                .foregroundStyle(tintColor)
                .scaleEffect(
                    state == .active ? 1.12 : 1
                )
        }
        .frame(
            width: buttonSize,
            height: buttonSize
        )
        .animation(
            .linear(duration: 0.1),
            value: progress
        )
        .animation(
            .easeInOut(duration: 0.2),
            value: state
        )
    }

    // MARK: - Status View

    private var statusView: some View {

        Text(status)
            .font(
                .system(
                    size: 11,
                    weight: .bold,
                    design: .monospaced
                )
            )
            .foregroundStyle(tintColor)
            .contentTransition(.numericText())
            .animation(
                .easeInOut(duration: 0.15),
                value: status
            )
    }

    // MARK: - Progress

    private var progress: CGFloat {

        switch state {

        case .passive, .ready:
            return 1

        case .active:

            guard ability.duration > 0 else {
                return 0
            }

            return normalized(
                scene.remainingAbilityDuration
                    / ability.duration
            )

        case .cooldown:

            guard ability.cooldown > 0 else {
                return 0
            }

            return normalized(
                1 - scene.remainingCooldown
                    / ability.cooldown
            )

        case .unavailable:
            return 0
        }
    }

    // MARK: - Status

    private var status: String {

        switch state {

        case .passive:
            return "PASSIVE"

        case .ready:
            return "READY"

        case .active:
            return String(
                format: "%.1fs",
                scene.remainingAbilityDuration
            )

        case .cooldown:
            return "\(Int(ceil(scene.remainingCooldown)))s"

        case .unavailable:
            return "UNAVAILABLE"
        }
    }

    // MARK: - Colors

    private var tintColor: Color {

        switch state {

        case .passive, .ready, .active:
            return scene.currentHypercarColor

        case .cooldown:
            return .gray

        case .unavailable:
            return .gray.opacity(0.5)
        }
    }

    // MARK: - Helpers

    private func normalized(
        _ value: Double
    ) -> CGFloat {

        CGFloat(min(max(value, 0), 1))
    }
}
