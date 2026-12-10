//
//  MenuView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct MenuView: View {
    let onNavigate: (GameScreen) -> Void
    @State private var selectedID: String?

    private struct MenuItem: Identifiable {
        let id: String
        let title: String
        let icon: String
        let screen: GameScreen
    }

    private let items: [MenuItem] = [
        .init(id: "play", title: "PLAY", icon: "play", screen: .modes),
        .init(id: "garage", title: "GARAGE", icon: "garage", screen: .garage),
        .init(
            id: "events",
            title: "EVENTS",
            icon: "event_hyper_evolution",
            screen: .events
        ),
        .init(
            id: "records",
            title: "RECORDS",
            icon: "records",
            screen: .records
        ),
        .init(id: "studio", title: "STUDIO", icon: "studio", screen: .studio),
        .init(
            id: "music",
            title: "MUSIC",
            icon: "settings_music",
            screen: .music
        ),
        .init(
            id: "settings",
            title: "SETTINGS",
            icon: "settings",
            screen: .settings
        ),
    ]

    var body: some View {
        VStack(spacing: 12) {
            GameHeader()
            ScrollView {
                VStack(spacing: 14) {
                    VStack(spacing: 6) {
                        BrandLogoShape()
                            .fill(
                                LinearGradient(
                                    colors: Color.appGradientColors,
                                    startPoint: .bottomLeading,
                                    endPoint: .topTrailing
                                )
                            )
                            .frame(width: 56, height: 56)
                            .accessibilityHidden(true)
                        Text("SPEEDLINE STRIKERS")
                            .font(.system(size: 22, weight: .black))
                            .italic()
                            .foregroundStyle(
                                LinearGradient(
                                    colors: Color.appGradientColors,
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    VStack(spacing: 0) {
                        ForEach(items) { item in
                            let selected = selectedID == item.id
                            Button {
                                if selected {
                                    onNavigate(item.screen)
                                } else {
                                    selectedID = item.id
                                }
                            } label: {
                                HStack(spacing: 12) {
                                    GameIconView(id: item.icon)
                                        .frame(width: 24, height: 24)
                                    Text(item.title)
                                        .font(.headline.weight(.heavy))
                                        .italic()
                                    Spacer()
                                    if selected {
                                        Text("OPEN")
                                            .font(.caption2.bold())
                                        Image(systemName: "chevron.right")
                                            .font(.caption.bold())
                                    }
                                }
                                .foregroundStyle(
                                    selected ? Color.appBlue : Color.white
                                )
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityValue(selected ? "Selected" : "")
                            .accessibilityHint(
                                selected
                                    ? "Activate again to open."
                                    : "Activate to select."
                            )
                        }
                    }
                }
                .frame(maxWidth: 420)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
            .scrollIndicators(.hidden)
            GameFooter()
        }
        .padding(16)
        .foregroundStyle(.white)
        .background(Color.black.ignoresSafeArea())
    }
}
