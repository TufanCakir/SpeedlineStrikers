//
//  RaceView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SpriteKit
import SwiftUI

struct RaceView: View {

    @Environment(\.scenePhase)
    private var scenePhase

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    let onExit: () -> Void

    @State private var scene: GameScene
    @State private var result: RaceRecord?
    @State private var isPersonalRecord = false
    @State private var showExitConfirmation = false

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

        ZStack {

            SpriteView(scene: scene)
                .ignoresSafeArea()
                .accessibilityHidden(result != nil)

            if let result {

                resultView(result)
                    .transition(.opacity)

            } else {

                raceControls
            }
        }
        .foregroundStyle(.white)
        .background(Color.black.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .tint(.appBlue)
        .onAppear {

            scene.onRaceFinished = { record, personalRecord in

                withAnimation(
                    reduceMotion
                        ? nil
                        : .easeInOut(duration: 0.25)
                ) {
                    showExitConfirmation = false
                    isPersonalRecord = personalRecord
                    result = record
                }
            }

            updatePauseState()
        }
        .onDisappear {

            scene.onRaceFinished = nil
        }
        .onChange(of: scenePhase, initial: true) {

            updatePauseState()
        }
        .onChange(of: showExitConfirmation) {

            updatePauseState()
        }
        .alert(
            "Leave Race?",
            isPresented: $showExitConfirmation
        ) {

            Button("Continue Racing", role: .cancel) {}

            Button("Leave Race", role: .destructive) {

                scene.leaveRace()
                onExit()
            }

        } message: {

            Text("Your current race will end.")
        }
    }

    // MARK: - Race Controls

    private var raceControls: some View {

        VStack {

            HStack {

                exitButton

                Spacer()
            }

            Spacer()

            HStack {

                Spacer()

                AbilityButton(scene: scene)
            }
        }
        .padding(16)
    }

    // MARK: - Exit Button

    private var exitButton: some View {

        Button {

            showExitConfirmation = true

        } label: {

            Image(systemName: "xmark")
                .font(.headline.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(
                    .black.opacity(0.65),
                    in: Circle()
                )
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Exit race")
    }

    // MARK: - Pause State

    private func updatePauseState() {

        scene.setRacePaused(
            scenePhase != .active || showExitConfirmation
        )
    }

    // MARK: - Result View

    private func resultView(
        _ record: RaceRecord
    ) -> some View {

        VStack(spacing: 16) {

            resultHeader

            ScrollView {

                VStack(spacing: 20) {

                    resultTitle(record)

                    distanceSection(record)

                    sectionDivider

                    statisticsSection(record)

                    sectionDivider

                    resultActions
                }
                .frame(maxWidth: 420)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
            }
            .scrollIndicators(.hidden)
            .defaultScrollAnchor(.center)

            GameFooter()
        }
        .padding(.horizontal, 16)
        .background(Color.black.ignoresSafeArea())
    }

    // MARK: - Result Header

    private var resultHeader: some View {

        HStack(spacing: 12) {

            GameIconView(id: "records")
                .frame(width: 24, height: 24)

            Text("RACE RESULTS")
                .font(.headline.weight(.black))
                .italic()
                .foregroundStyle(brandGradient)

            Spacer()

            Text(scene.raceMode.name.uppercased())
                .font(.caption2.weight(.heavy))
                .foregroundStyle(.secondary)
        }
        .frame(minHeight: 44)
    }

    // MARK: - Result Title

    private func resultTitle(
        _ record: RaceRecord
    ) -> some View {

        VStack(spacing: 10) {

            GameIconView(
                id: isPersonalRecord
                    ? "records"
                    : scene.raceMode.icon
            )
            .frame(width: 48, height: 48)
            .accessibilityHidden(true)

            Text(
                record.completed
                    ? "RACE COMPLETE"
                    : "RACE OVER"
            )
            .font(.system(size: 32, weight: .black))
            .italic()
            .multilineTextAlignment(.center)

            if isPersonalRecord {

                Label(
                    "NEW PERSONAL RECORD",
                    systemImage: "trophy.fill"
                )
                .font(.caption.weight(.heavy))
                .tracking(1)
                .foregroundStyle(brandGradient)
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Distance

    private func distanceSection(
        _ record: RaceRecord
    ) -> some View {

        VStack(spacing: 4) {

            Text("DISTANCE")
                .font(.caption2.weight(.heavy))
                .tracking(3)
                .foregroundStyle(.secondary)

            Text(record.formattedDistance)
                .font(.system(size: 44, weight: .black))
                .italic()
                .monospacedDigit()
                .foregroundStyle(brandGradient)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Statistics

    private func statisticsSection(
        _ record: RaceRecord
    ) -> some View {

        VStack(spacing: 4) {

            resultRow(
                "TIME",
                value: record.formattedDuration,
                icon: "record_duration"
            )

            resultRow(
                "LEVEL",
                value: record.level.formatted(),
                icon: "records"
            )

            resultRow(
                "OVERTAKES",
                value: record.overtakes.formatted(),
                icon: "record_overtakes"
            )

            resultRow(
                "COLLISIONS",
                value: record.collisions.formatted(),
                icon: "record_collisions"
            )

            resultRow(
                "CREDITS",
                value: "+\(record.credits.formatted()) CR",
                icon: "credits",
                color: .appBlue
            )
        }
    }

    private func resultRow(
        _ title: String,
        value: String,
        icon: String,
        color: Color = .white
    ) -> some View {

        HStack(spacing: 12) {

            GameIconView(id: icon)
                .frame(width: 22, height: 22)
                .accessibilityHidden(true)

            Text(title)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)

            Spacer(minLength: 8)

            Text(value)
                .font(.headline.weight(.heavy))
                .italic()
                .monospacedDigit()
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(minHeight: 36)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Result Actions

    private var resultActions: some View {

        VStack(spacing: 8) {

            Button {

                restartRace()

            } label: {

                Label(
                    "RACE AGAIN",
                    systemImage: "arrow.clockwise"
                )
                .font(.headline.weight(.black))
                .italic()
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .tint(.appBlue)

            Button(action: onExit) {

                Label(
                    scene.eventID == nil
                        ? "MODE MENU"
                        : "EVENT SETUP",
                    systemImage: "chevron.left"
                )
                .font(.subheadline.weight(.heavy))
                .italic()
                .foregroundStyle(Color.appBlue)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Restart

    private func restartRace() {

        isPersonalRecord = false
        result = nil

        scene.startRace()

        updatePauseState()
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

    // MARK: - Initialization

    init(
        mode: RaceMode,
        eventID: String? = nil,
        carID: String? = nil,
        onExit: @escaping () -> Void
    ) {

        self.onExit = onExit

        let scene = GameScene()

        scene.raceMode = mode
        scene.eventID = eventID
        scene.eventCarID = carID

        scene.size = CGSize(
            width: 393,
            height: 852
        )

        scene.scaleMode = .resizeFill
        scene.anchorPoint = CGPoint(x: 0.5, y: 0.5)

        _scene = State(initialValue: scene)
    }
}

// MARK: - Preview

#Preview("Race") {

    RaceView(mode: RaceMode.catalog[0]) {

        print("Exit race")
    }
    .preferredColorScheme(.dark)
}
