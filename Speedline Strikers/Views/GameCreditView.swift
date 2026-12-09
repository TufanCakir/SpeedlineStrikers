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

    var iconSize: CGFloat = 24

    var body: some View {

        HStack(spacing: 8) {

            GameIconView(id: "credits")
                .frame(
                    width: iconSize,
                    height: iconSize
                )

            Text(credits.formatted())
                .font(
                    .system(
                        .subheadline,
                        design: .monospaced
                    )
                )
                .fontWeight(.bold)
                .monospacedDigit()
                .contentTransition(.numericText())

            Text("CR")
                .font(.caption.bold())
                .foregroundStyle(.secondary)
        }
        .foregroundStyle(.white)
        .animation(
            .easeInOut(duration: 0.2),
            value: credits
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(credits) Credits")
    }
}

#Preview {
    GameCreditView()
        .padding()
        .preferredColorScheme(.dark)
}
