//
//  RaceView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SpriteKit
import SwiftUI

struct RaceView: View {

    @Environment(\.scenePhase) private var scenePhase

    let onExit: () -> Void
    let onRestart: () -> Bool
    @State private var insufficientEnergy = false

    @State private var scene: GameScene
    @State private var result: RaceRecord?
    @State private var isPersonalRecord = false

    var body: some View {
        ZStack {
            SpriteView(scene: scene)
                .ignoresSafeArea()
        }
        .overlay(alignment: .bottomTrailing) {
            if result == nil {
                AbilityButton(scene: scene)
                    .padding(20)
            }
        }
        .overlay {
            if let result {
                resultView(result)
            }
        }
        .overlay(alignment: .topLeading) {
            Button {
                scene.leaveRace()
                onExit()
            } label: {
                Image(systemName: "xmark")
                    .padding()
                    .background(.black.opacity(0.7), in: Circle())
            }
            .accessibilityLabel("Exit race")
            .padding()
        }
        .onAppear {
            scene.onRaceFinished = { record, personalRecord in
                result = record
                isPersonalRecord = personalRecord
            }
        }
        .onDisappear {
            scene.onRaceFinished = nil
        }
        .onChange(of: scenePhase, initial: true) {
            scene.setRacePaused(scenePhase != .active)
        }
    }

    private func resultView(_ record: RaceRecord) -> some View {
        ScrollView {
            VStack(spacing: 20) {
                Text(record.completed ? "RACE COMPLETE" : "RACE OVER")
                    .font(.largeTitle.bold().italic())
                    .multilineTextAlignment(.center)

                Text(scene.raceMode.name.uppercased())
                    .font(.headline)
                    .foregroundStyle(Color.appBlue)

                if isPersonalRecord {
                    Label("NEW PERSONAL RECORD", systemImage: "trophy.fill")
                        .font(.headline)
                        .foregroundStyle(Color.appBlue)
                }

                VStack(spacing: 12) {
                    resultRow("DISTANCE", record.formattedDistance)
                    resultRow("TIME", record.formattedDuration)
                    resultRow("LEVEL", "\(record.level)")
                    resultRow("OVERTAKES", "\(record.overtakes)")
                    resultRow("CREDITS", "+\(record.credits.formatted()) CR")
                }
                .padding()
                .background(
                    .white.opacity(0.08),
                    in: RoundedRectangle(cornerRadius: 16)
                )

                Button("RACE AGAIN") {
                    guard onRestart() else {
                        insufficientEnergy = true
                        return
                    }
                    insufficientEnergy = false
                    result = nil
                    scene.startRace()
                }
                .buttonStyle(.borderedProminent)

                if insufficientEnergy {
                    Text(
                        "Not enough energy. Return to the menu to see the recharge time."
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }

                Button(
                    scene.eventID == nil ? "MODE MENU" : "EVENT SETUP",
                    action: onExit
                )
                .buttonStyle(.bordered)
            }
            .frame(maxWidth: 420)
            .padding(24)
            .frame(maxWidth: .infinity, minHeight: 500)
        }
        .foregroundStyle(.white)
        .background(.black.opacity(0.94))
    }

    private func resultRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(.secondary)
            Spacer()
            Text(value).monospacedDigit().bold()
        }
        .font(.subheadline)
    }

    init(
        mode: RaceMode,
        eventID: String? = nil,
        carID: String? = nil,
        onRestart: @escaping () -> Bool,
        onExit: @escaping () -> Void
    ) {

        self.onExit = onExit
        self.onRestart = onRestart

        let scene = GameScene()

        scene.raceMode = mode
        scene.eventID = eventID
        scene.eventCarID = carID
        scene.size = CGSize(width: 393, height: 852)
        scene.scaleMode = .aspectFill
        scene.anchorPoint = CGPoint(x: 0.5, y: 0.5)

        _scene = State(initialValue: scene)
    }
}
