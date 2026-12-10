//
//  GameFooter.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 10.12.26.
//

import SwiftUI

struct GameFooter: View {

    // MARK: - Configuration

    var showBuild = false
    var showGameName = false

    // MARK: - App Information

    private static let version =
        Bundle.main.object(
            forInfoDictionaryKey: "CFBundleShortVersionString"
        ) as? String ?? "1.0"

    private static let build =
        Bundle.main.object(
            forInfoDictionaryKey: "CFBundleVersion"
        ) as? String ?? "1"

    private var versionText: String {

        showBuild
            ? "VERSION \(Self.version) (\(Self.build))"
            : "VERSION \(Self.version)"
    }

    // MARK: - Body

    var body: some View {

        VStack(spacing: 4) {

            if showGameName {

                Text("SPEEDLINE STRIKERS")
                    .font(.caption2.weight(.heavy))
                    .italic()
                    .tracking(2)
                    .foregroundStyle(
                        LinearGradient(
                            colors: Color.appGradientColors,
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            }

            Text(versionText)
                .font(.caption2.weight(.medium))
                .monospacedDigit()
                .tracking(1)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Preview

#Preview("Footer Variants") {

    VStack(spacing: 32) {

        GameFooter()

        GameFooter(showBuild: true)

        GameFooter(showGameName: true)

        GameFooter(
            showBuild: true,
            showGameName: true
        )
    }
    .padding()
    .background(Color.black)
    .preferredColorScheme(.dark)
}
