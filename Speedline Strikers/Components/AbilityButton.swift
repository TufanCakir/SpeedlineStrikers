//
//  AbilityButton.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct AbilityButton: View {

    let scene: GameScene

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    private let buttonSize: CGFloat = 64
    private let ringWidth: CGFloat = 3

    // MARK: - State

    private enum AbilityState: Equatable {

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

            abilityControl
                .sensoryFeedback(
                    .impact(weight: .medium),
                    trigger: scene.isAbilityActive
                ) { oldValue, newValue in

                    !oldValue && newValue
                }
        }
    }

    // MARK: - Ability Control

    @ViewBuilder
    private var abilityControl: some View {

        if state == .passive {

            abilityContent
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(ability.name)
                .accessibilityValue(status)
                .accessibilityHint(ability.description)

        } else {

            Button {

                guard state == .ready else {
                    return
                }

                scene.activateAbility()

            } label: {

                abilityContent
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(state != .ready)
            .accessibilityLabel(ability.name)
            .accessibilityValue(status)
            .accessibilityHint(ability.description)
        }
    }

    // MARK: - Content

    private var abilityContent: some View {

        VStack(spacing: 4) {

            abilityRing

            Text(ability.name.uppercased())
                .font(.caption2.weight(.heavy))
                .italic()
                .foregroundStyle(.white.opacity(0.8))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(width: 90)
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

            progressRing

            VStack(spacing: 3) {

                GameIconView(
                    id: ability.icon,
                    gradientColors: [tintColor]
                )
                .frame(width: 26, height: 26)
                .scaleEffect(
                    state == .active && !reduceMotion
                        ? 1.08
                        : 1
                )

                statusView
            }
        }
        .frame(
            width: buttonSize,
            height: buttonSize
        )
        .animation(
            reduceMotion
                ? nil
                : .easeInOut(duration: 0.15),
            value: state
        )
    }

    // MARK: - Progress Ring

    private var progressRing: some View {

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
            .animation(
                reduceMotion
                    ? nil
                    : .linear(duration: 0.1),
                value: progress
            )
    }

    // MARK: - Status View

    private var statusView: some View {

        Text(status)
            .font(
                .system(
                    size: 9,
                    weight: .heavy,
                    design: .monospaced
                )
            )
            .foregroundStyle(tintColor)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .contentTransition(
                reduceMotion
                    ? .identity
                    : .numericText(countsDown: true)
            )
            .animation(
                reduceMotion
                    ? nil
                    : .easeInOut(duration: 0.1),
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
                max(0, scene.remainingAbilityDuration)
            )

        case .cooldown:

            return "\(Int(ceil(scene.remainingCooldown)))s"

        case .unavailable:

            return "OFF"
        }
    }

    // MARK: - Appearance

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

        guard value.isFinite else {
            return 0
        }

        return CGFloat(
            min(max(value, 0), 1)
        )
    }
}
