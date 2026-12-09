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

    var body: some View {

        VStack(spacing: 20) {

            GameHeader(title: "SELECT MODE", onBack: onBack)

            ScrollView {

                VStack(spacing: 12) {

                    ForEach(RaceMode.catalog) { mode in

                        modeButton(mode)
                    }
                }
            }
            .scrollIndicators(.hidden)

            GameFooter()
        }
        .padding(24)
        .foregroundStyle(.white)
        .background(.black)
    }

    // MARK: - Mode Button

    private func modeButton(
        _ mode: RaceMode
    ) -> some View {

        let color = Color(hex: mode.accentColor)

        return Button {

            onSelect(mode)

        } label: {

            HStack(spacing: 16) {

                GameIconView(id: mode.icon)
                    .frame(width: 48, height: 48)
                    .padding(8)

                VStack(alignment: .leading, spacing: 6) {

                    Text(mode.name.uppercased())
                        .font(
                            .system(
                                size: 18,
                                weight: .heavy
                            )
                        )
                        .italic()

                    Text(mode.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    rewardView(mode, color: color)
                }

                Spacer(minLength: 4)

                GameIconView(id: "back")
                    .rotationEffect(.degrees(180))
                    .frame(width: 16, height: 16)
            }
            .padding(14)
            .background(
                .white.opacity(0.06),
                in: RoundedRectangle(cornerRadius: 12)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Reward

    private func rewardView(
        _ mode: RaceMode,
        color: Color
    ) -> some View {

        HStack(spacing: 6) {

            if mode.creditMultiplier > 0 {

                GameIconView(id: "credits")
                    .frame(width: 16, height: 16)

                Text(
                    "\(mode.creditMultiplier.formatted())× CR"
                )

            } else {

                Text("NO REWARDS")
            }
        }
        .font(.caption2.monospaced().bold())
        .foregroundStyle(color)
    }
}

#Preview {
    ModeView { _ in }
        .preferredColorScheme(.dark)
}
