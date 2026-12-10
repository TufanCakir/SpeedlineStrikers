//
//  GameHeader.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 10.12.26.
//

import SwiftUI

struct GameHeader: View {

    var title: String = ""
    var showCredits: Bool = true
    var showEnergy: Bool = true
    var onBack: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 12) {

            if let onBack {
                backButton(action: onBack)
            }

            if !title.isEmpty {
                titleView
            }

            Spacer(minLength: 8)

            if showCredits || showEnergy {
                resourceView
            }
        }
        .frame(minHeight: 44)
    }

    // MARK: - Back Button

    private func backButton(
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            GameIconView(
                id: "back",
                gradientColors: Color.appGradientColors
            )
            .frame(width: 24, height: 24)
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Back")
    }

    // MARK: - Title

    private var titleView: some View {
        Text(title.uppercased())
            .font(.title3.weight(.heavy))
            .italic()
            .foregroundStyle(
                LinearGradient(
                    colors: Color.appGradientColors,
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .lineLimit(1)
            .minimumScaleFactor(0.75)
            .accessibilityAddTraits(.isHeader)
    }

    // MARK: - Resources

    private var resourceView: some View {
        VStack(alignment: .trailing, spacing: 8) {

            if showCredits {
                GameCreditView()
            }

            if showEnergy {
                HeaderEnergyView()
            }
        }
    }
}

#Preview {

    GameHeader()

        .preferredColorScheme(.dark)
}
