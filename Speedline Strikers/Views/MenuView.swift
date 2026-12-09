//
//  MenuView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct MenuView: View {

    let onNavigate: (GameScreen) -> Void

    var body: some View {

        VStack(spacing: 20) {

            GameHeader()

            Spacer()

            VStack(spacing: 12) {

                menuButton(
                    "PLAY",
                    icon: "play",
                    screen: .modes
                )

                menuButton(
                    "GARAGE",
                    icon: "garage",
                    screen: .garage
                )

                menuButton(
                    "RECORDS",
                    icon: "records",
                    screen: .records
                )

                menuButton(
                    "STUDIO",
                    icon: "studio",
                    screen: .studio
                )

                menuButton(
                    "MUSIC",
                    icon: "music",
                    screen: .music
                )

                menuButton(
                    "SETTINGS",
                    icon: "settings",
                    screen: .settings
                )
            }

            Spacer()

            GameFooter()
        }
        .padding(24)
        .foregroundStyle(.white)
        .background(.black)
    }

    // MARK: - Menu Button

    private func menuButton(
        _ title: String,
        icon: String,
        screen: GameScreen
    ) -> some View {

        Button {

            onNavigate(screen)

        } label: {

            HStack(spacing: 20) {

                GameIconView(id: icon)
                    .frame(width: 48, height: 48)

                Text(title)
                    .font(
                        .system(
                            size: 20,
                            weight: .heavy
                        )
                    )
                    .italic()

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(
                .white.opacity(0.06),
                in: RoundedRectangle(
                    cornerRadius: 12
                )
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    MenuView { _ in }
        .preferredColorScheme(.dark)
}
