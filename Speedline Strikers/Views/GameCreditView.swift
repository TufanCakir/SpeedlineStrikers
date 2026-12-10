//
//  GameCreditView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct GameCreditView: View {

    @AppStorage(GameStorageKey.credits)
    private var credits = 0

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    var iconSize: CGFloat = 24

    // MARK: - Body

    var body: some View {

        HStack(spacing: 6) {

            GameIconView(id: "credits")
                .frame(
                    width: iconSize,
                    height: iconSize
                )

            creditAmount

            Text("CR")
                .font(.caption2.weight(.heavy))
                .foregroundStyle(.secondary)
        }
        .foregroundStyle(Color.appWhite)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Credits")
        .accessibilityValue(credits.formatted())
    }

    // MARK: - Credit Amount

    private var creditAmount: some View {

        Text(credits.formatted())
            .font(.subheadline.weight(.heavy))
            .italic()
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .contentTransition(
                reduceMotion ? .identity : .numericText()
            )
            .animation(
                reduceMotion
                    ? nil
                    : .easeInOut(duration: 0.2),
                value: credits
            )
    }
}

// MARK: - Preview

#Preview("Credits") {

    VStack(spacing: 20) {

        GameCreditView(iconSize: 16)

        GameCreditView(iconSize: 24)

        GameCreditView(iconSize: 32)
    }
    .padding()
    .background(Color.black)
    .preferredColorScheme(.dark)
}
