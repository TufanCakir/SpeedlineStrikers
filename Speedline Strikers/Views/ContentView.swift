//
//  ContentView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 08.12.26.
//

import SwiftUI

enum GameScreen {
    case start
    case menu
    case modes
    case race
    case garage
    case studio
    case settings
    case records
    case music
    case events
    case eventSetup
}

struct ContentView: View {

    @State private var screen: GameScreen = .start
    @State private var selectedMode = RaceMode.standard
    @State private var selectedEvent: GameEvent?
    @State private var eventCarID: String?
    @State private var insufficientEnergy = false

    @ObservedObject private var settings = GameSettings.shared
    private let music = GameMusicManager.shared
    private let events = EventManager.shared

    var body: some View {

        ZStack {

            Color.black
                .ignoresSafeArea()

            switch screen {

            case .start:

                StartView {
                    navigate(to: .menu)
                }

            case .menu:

                MenuView { destination in
                    navigate(to: destination)
                }

            case .modes:

                ModeView(onBack: { navigate(to: .menu) }) { mode in

                    guard screen == .modes else { return }
                    guard EventEnergyManager.shared.consume() else {
                        insufficientEnergy = true
                        return
                    }
                    selectedMode = mode
                    selectedEvent = nil
                    eventCarID = nil
                    navigate(to: .race)
                }

            case .race:

                RaceView(
                    mode: selectedMode,
                    eventID: selectedEvent?.id,
                    carID: eventCarID,
                    onRestart: { EventEnergyManager.shared.consume() }
                ) {
                    navigate(to: selectedEvent == nil ? .modes : .eventSetup)
                }

            case .garage:

                ShopView { navigate(to: .menu) }

            case .settings:

                SettingsView { navigate(to: .menu) }

            case .records:

                RecordsView {
                    navigate(to: .menu)
                }

            case .studio:

                HypercarStudioView {
                    navigate(to: .menu)
                }

            case .events:
                EventsView(onBack: { navigate(to: .menu) }) { event in
                    selectedEvent = event
                    navigate(to: .eventSetup)
                }

            case .eventSetup:
                if let event = selectedEvent {
                    EventRaceSetupView(
                        event: event,
                        onBack: { navigate(to: .events) }
                    ) { mode, carID in
                        guard screen == .eventSetup else { return }
                        guard EventEnergyManager.shared.consume() else {
                            insufficientEnergy = true
                            return
                        }
                        selectedMode = mode
                        eventCarID = carID
                        navigate(to: .race)
                    }
                }

            case .music:

                GameMusicPreview {
                    navigate(to: .menu)
                }
            }
        }
        .alert("Not enough energy", isPresented: $insufficientEnergy) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Wait for energy to recharge before starting another race.")
        }
        .onAppear { _ = events }
        .preferredColorScheme(.dark)
        .onChange(of: audioConfiguration, initial: true) {
            updateMusic()
        }
    }

    private struct AudioConfiguration: Equatable {
        let enabled: Bool
        let volume: Double
    }

    private var audioConfiguration: AudioConfiguration {
        AudioConfiguration(
            enabled: settings.musicEnabled,
            volume: settings.musicVolume
        )
    }

    private func updateMusic() {

        music.configure(
            enabled: settings.musicEnabled,
            volume: settings.musicVolume
        )
    }

    private func navigate(to destination: GameScreen) {
        if destination != .race {
            music.select("menu")
        }

        withAnimation(.easeInOut(duration: 0.25)) {
            screen = destination
        }
    }
}

#Preview {
    ContentView()
}
