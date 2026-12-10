//
//  ModeView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct ModeView: View {

    var onBack: (() -> Void)? = nil

    let onSelect: (RaceMode) -> Void

    @State private var selectedID: String?

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    private var selectedMode: RaceMode? {
        RaceMode.catalog.first {
            $0.id == selectedID
        }
    }

    var body: some View {

        VStack(spacing: 16) {

            GameHeader(
                title: "SELECT MODE",
                onBack: onBack
            )

            Spacer()

            modeList

            Spacer()

            if let mode = selectedMode {

                modeDetails(mode)

            } else {

                selectionHint
            }

            GameFooter()
        }
        .foregroundStyle(.white)
        .background(Color.black.ignoresSafeArea())
    }

    // MARK: - Mode List

    private var modeList: some View {

        VStack(spacing: 0) {

            ForEach(RaceMode.catalog) { mode in

                modeRow(mode)
            }
        }
    }

    // MARK: - Mode Row

    private func modeRow(_ mode: RaceMode) -> some View {

        let isSelected = selectedID == mode.id

        return Button {

            if isSelected {

                onSelect(mode)

            } else {

                withAnimation(
                    reduceMotion
                        ? nil
                        : .easeInOut(duration: 0.18)
                ) {
                    selectedID = mode.id
                }
            }

        } label: {

            HStack(spacing: 16) {

                RoundedRectangle(cornerRadius: 0)
                    .fill(
                        isSelected
                            ? Color.appBlue
                            : Color.clear
                    )
                    .frame(width: 3, height: 28)

                GameIconView(id: mode.icon)
                    .frame(width: 26, height: 26)
                    .accessibilityHidden(true)

                Text(mode.name.uppercased())
                    .font(
                        .system(
                            size: 18,
                            weight: .black
                        )
                    )
                    .italic()
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Spacer(minLength: 0)

                if isSelected {

                    Text("START")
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
                ? "Activate again to start the race."
                : "Activate to select this mode."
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

            Text("CHOOSE YOUR MODE")
                .font(.caption2.weight(.bold))
                .tracking(3)
                .foregroundStyle(.secondary)

            Text("SELECT YOUR CHALLENGE")
                .font(.system(size: 24, weight: .black))
                .italic()
                .foregroundStyle(.white)

            Text("Select a race mode to view its details.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.65))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Mode Details

    private func modeDetails(_ mode: RaceMode) -> some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionDivider

            Text("SELECTED MODE")
                .font(.caption2.weight(.bold))
                .tracking(3)
                .foregroundStyle(.secondary)

            Text(mode.name.uppercased())
                .font(.system(size: 28, weight: .black))
                .italic()
                .foregroundStyle(
                    LinearGradient(
                        colors: Color.appGradientColors,
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            Text(mode.description)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.65))
                .lineSpacing(4)
                .fixedSize(
                    horizontal: false,
                    vertical: true
                )

            rewardInformation(mode)

            confirmationHint
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Reward Information

    private func rewardInformation(
        _ mode: RaceMode
    ) -> some View {

        HStack(spacing: 8) {

            Image(
                systemName: mode.creditMultiplier > 0
                    ? "hexagon"
                    : "minus.circle"
            )
            .font(.system(size: 14, weight: .semibold))

            Text(
                mode.creditMultiplier > 0
                    ? "\(mode.creditMultiplier.formatted())× CR"
                    : "NO REWARDS"
            )
            .font(.caption.monospaced().bold())
            .tracking(1)
        }
        .foregroundStyle(
            mode.creditMultiplier > 0
                ? Color.appBlue
                : Color.secondary
        )
    }

    // MARK: - Confirmation Hint

    private var confirmationHint: some View {

        HStack(spacing: 8) {

            Image(systemName: "hand.tap")
                .font(.caption.weight(.semibold))

            Text("TAP AGAIN TO START")
                .font(.caption2.weight(.bold))
                .tracking(2)
        }
        .foregroundStyle(Color.appBlue)
    }
}

// MARK: - Preview

#Preview("Select Mode") {

    ModeView(
        onBack: {
            print("Back to main menu")
        },
        onSelect: { mode in
            print("Selected mode: \(mode.name)")
        }
    )
    .preferredColorScheme(.dark)
}
