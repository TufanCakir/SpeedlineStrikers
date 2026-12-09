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
}

struct ContentView: View {

    @State private var screen: GameScreen = .start
    @State private var selectedMode = RaceMode.standard

    @ObservedObject private var settings = GameSettings.shared
    private let music = GameMusicManager.shared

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

                    selectedMode = mode
                    navigate(to: .race)
                }

            case .race:

                RaceView(mode: selectedMode) {
                    navigate(to: .modes)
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

            case .music:

                GameMusicPreview {
                    navigate(to: .menu)
                }
            }
        }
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
