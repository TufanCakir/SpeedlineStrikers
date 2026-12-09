//
//  MenuView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct MenuView: View {

    let onNavigate: (GameScreen) -> Void

    // MARK: - Menu Item

    private struct MenuItem: Identifiable {

        let id: String
        let title: String
        let subtitle: String
        let icon: String
        let screen: GameScreen

        var isPrimary: Bool = false
    }

    // MARK: - Menu Configuration

    private let items: [MenuItem] = [

        .init(
            id: "play",
            title: "PLAY",
            subtitle: "Start your next race",
            icon: "play",
            screen: .modes,
            isPrimary: true
        ),

        .init(
            id: "garage",
            title: "GARAGE",
            subtitle: "Manage your hypercars",
            icon: "garage",
            screen: .garage
        ),

        .init(
            id: "records",
            title: "RECORDS",
            subtitle: "Your racing legacy",
            icon: "records",
            screen: .records
        ),

        .init(
            id: "studio",
            title: "STUDIO",
            subtitle: "Create and export",
            icon: "studio",
            screen: .studio
        ),

        .init(
            id: "music",
            title: "MUSIC",
            subtitle: "Speedline soundtrack",
            icon: "settings_music",
            screen: .music
        ),

        .init(
            id: "settings",
            title: "SETTINGS",
            subtitle: "Customize your experience",
            icon: "settings",
            screen: .settings
        ),
    ]

    // MARK: - Brand Gradient

    private var brandGradient: LinearGradient {

        LinearGradient(
            colors: Color.appGradientColors,
            startPoint: .bottomLeading,
            endPoint: .topTrailing
        )
    }

    // MARK: - Body

    var body: some View {

        VStack(spacing: 16) {

            GameHeader()

            ScrollView {

                VStack(spacing: 24) {

                    brandSection

                    menuSection
                }
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
            }
            .scrollIndicators(.hidden)
            .defaultScrollAnchor(.top)

            GameFooter()
        }
        .padding(24)
        .foregroundStyle(.white)
        .background {

            Color.black
                .ignoresSafeArea()
        }
    }

    // MARK: - Brand Section

    private var brandSection: some View {

        VStack(spacing: 10) {

            BrandLogoShape()
                .fill(brandGradient)
                .frame(width: 88, height: 88)
                .accessibilityHidden(true)

            HStack(spacing: 5) {

                Text("SPEEDLINE")
                    .foregroundStyle(.white)

                Text("STRIKERS")
                    .foregroundStyle(brandGradient)
            }
            .font(
                .system(
                    size: 25,
                    weight: .black
                )
            )
            .italic()
            .lineLimit(1)
            .minimumScaleFactor(0.5)

            Rectangle()
                .fill(brandGradient)
                .frame(width: 100, height: 1)

            Text("MAIN MENU")
                .font(.caption2.weight(.bold))
                .tracking(5)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }

    // MARK: - Menu Section

    private var menuSection: some View {

        VStack(spacing: 10) {

            ForEach(items) { item in

                menuButton(item)
            }
        }
    }

    // MARK: - Menu Button

    private func menuButton(
        _ item: MenuItem
    ) -> some View {

        Button {

            onNavigate(item.screen)

        } label: {

            HStack(spacing: 16) {

                GameIconView(
                    id: item.icon,
                    gradientColors: item.isPrimary
                        ? [.white, .white]
                        : nil
                )
                .frame(width: 38, height: 38)

                VStack(alignment: .leading, spacing: 4) {

                    Text(item.title)
                        .font(
                            .system(
                                size: 20,
                                weight: .heavy
                            )
                        )
                        .italic()

                    Text(item.subtitle)
                        .font(.caption)
                        .foregroundStyle(
                            .white.opacity(
                                item.isPrimary ? 0.85 : 0.45
                            )
                        )
                }

                Spacer(minLength: 8)

                GameIconView(
                    id: "back",
                    gradientColors: [
                        .white.opacity(0.5),
                        .white.opacity(0.8),
                    ]
                )
                .rotationEffect(.degrees(180))
                .frame(width: 14, height: 14)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .frame(minHeight: 72)
            .background {

                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        item.isPrimary
                            ? Color.appBlue
                            : Color.white.opacity(0.06)
                    )
            }
            .overlay {

                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(
                        item.isPrimary
                            ? Color.white.opacity(0.25)
                            : Color.white.opacity(0.08),
                        lineWidth: 1
                    )
            }
            .contentShape(
                RoundedRectangle(cornerRadius: 12)
            )
        }
        .buttonStyle(MenuPressStyle())
        .accessibilityLabel(item.title)
        .accessibilityHint(item.subtitle)
    }
}

// MARK: - Menu Press Style

private struct MenuPressStyle: ButtonStyle {

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    func makeBody(
        configuration: Configuration
    ) -> some View {

        configuration.label
            .opacity(
                configuration.isPressed ? 0.75 : 1
            )
            .scaleEffect(
                configuration.isPressed && !reduceMotion
                    ? 0.97
                    : 1
            )
            .animation(
                reduceMotion
                    ? nil
                    : .easeOut(duration: 0.15),
                value: configuration.isPressed
            )
    }
}

// MARK: - Preview

#Preview {

    MenuView { screen in

        print("Navigate:", screen)
    }
    .preferredColorScheme(.dark)
}
