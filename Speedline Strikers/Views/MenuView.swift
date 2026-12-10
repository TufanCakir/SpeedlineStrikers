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

    @Environment(\.accessibilityReduceMotion)

    private var reduceMotion

    // MARK: - Menu Item

    private struct MenuItem: Identifiable {

        let id: String
        let title: String
        let icon: String
        let description: String
        let screen: GameScreen
    }

    private let items: [MenuItem] = [

        .init(
            id: "play",
            title: "PLAY",
            icon: "play",
            description: "Choose your race mode and hit the road.",
            screen: .modes
        ),

        .init(
            id: "garage",
            title: "GARAGE",
            icon: "garage",
            description: "Discover, unlock and evolve your hypercars.",
            screen: .garage
        ),

        .init(
            id: "events",
            title: "EVENTS",
            icon: "event_hyper_evolution",
            description: "Complete challenges and collect exclusive rewards.",
            screen: .events
        ),

        .init(
            id: "records",
            title: "RECORDS",
            icon: "records",
            description: "View your personal bests and race statistics.",
            screen: .records
        ),

        .init(
            id: "studio",
            title: "STUDIO",
            icon: "studio",
            description: "Explore the creative side of Speedline Strikers.",
            screen: .studio
        ),

        .init(
            id: "music",
            title: "MUSIC",
            icon: "settings_music",
            description: "Explore the original soundtrack.",
            screen: .music
        ),

        .init(
            id: "settings",
            title: "SETTINGS",
            icon: "settings",
            description: "Customize your game experience.",
            screen: .settings
        ),
    ]

    private var selectedItem: MenuItem? {
        items.first {
            $0.id == selectedID
        }
    }

    // MARK: - Body

    var body: some View {

        VStack(spacing: 16) {

            GameHeader()

            Spacer()

            brandSection

            Spacer()

            menuList

            Spacer()

            if let item = selectedItem {

                menuDetails(item)

            } else {

                selectionHint
            }

            GameFooter()
        }
        .foregroundStyle(.white)
        .background(Color.black.ignoresSafeArea())
    }

    // MARK: - Brand Section

    private var brandSection: some View {

        VStack(spacing: 16) {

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
                .accessibilityAddTraits(.isHeader)
        }
    }

    // MARK: - Menu List

    private var menuList: some View {

        VStack(spacing: 0) {

            ForEach(items) { item in

                menuRow(item)
            }
        }
    }

    // MARK: - Menu Row

    private func menuRow(_ item: MenuItem) -> some View {

        let isSelected = selectedID == item.id

        return Button {

            if isSelected {

                onNavigate(item.screen)

            } else {

                withAnimation(
                    reduceMotion
                        ? nil
                        : .easeInOut(duration: 0.18)
                ) {
                    selectedID = item.id
                }
            }

        } label: {

            HStack(spacing: 16) {

                Rectangle()
                    .fill(
                        isSelected
                            ? Color.appBlue
                            : Color.clear
                    )
                    .frame(width: 3, height: 28)

                GameIconView(id: item.icon)
                    .frame(width: 26, height: 26)
                    .accessibilityHidden(true)

                Text(item.title)
                    .font(.system(size: 18, weight: .black))
                    .italic()
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Spacer(minLength: 0)

                if isSelected {

                    Text("OPEN")
                        .font(.caption2.weight(.heavy))
                        .tracking(1)

                    Image(systemName: "chevron.right.2")
                        .font(.caption.bold())
                        .accessibilityHidden(true)
                }
            }
            .foregroundStyle(
                isSelected
                    ? Color.appBlue
                    : Color.white
            )
            .frame(
                maxWidth: .infinity,
                minHeight: 52
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(
            isSelected ? .isSelected : []
        )
        .accessibilityHint(
            isSelected
                ? "Activate again to open."
                : "Activate to select."
        )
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

    // MARK: - Selection Hint

    private var selectionHint: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionDivider

            Text("MAIN MENU")
                .font(.caption2.weight(.bold))
                .tracking(3)
                .foregroundStyle(.secondary)

            Text("PURE ARCADE RACING")
                .font(.system(size: 24, weight: .black))
                .italic()

            Text("Select a menu option to continue.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.65))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Menu Details

    private func menuDetails(_ item: MenuItem) -> some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionDivider

            Text("SELECTED MENU")
                .font(.caption2.weight(.bold))
                .tracking(3)
                .foregroundStyle(.secondary)

            Text(item.title)
                .font(.system(size: 28, weight: .black))
                .italic()
                .foregroundStyle(
                    LinearGradient(
                        colors: Color.appGradientColors,
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            Text(item.description)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.65))
                .lineSpacing(4)
                .fixedSize(
                    horizontal: false,
                    vertical: true
                )

            confirmationHint
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Confirmation Hint

    private var confirmationHint: some View {

        HStack(spacing: 8) {

            Image(systemName: "hand.tap")
                .font(.caption.weight(.semibold))

            Text("TAP AGAIN TO OPEN")
                .font(.caption2.weight(.bold))
                .tracking(2)
        }
        .foregroundStyle(Color.appBlue)
    }
}

// MARK: - Preview

#Preview("Main Menu") {

    MenuView { screen in

        print("Navigate to: \(screen)")
    }
    .preferredColorScheme(.dark)
}
