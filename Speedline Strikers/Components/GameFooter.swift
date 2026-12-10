//
//  GameFooter.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 10.12.26.
//

import SwiftUI

struct GameFooter: View {

    private let version =
        Bundle.main.object(
            forInfoDictionaryKey: "CFBundleShortVersionString"
        ) as? String ?? "1.0"

    var body: some View {
        Text("VERSION \(version)")
            .font(.caption2.monospaced())
            .foregroundStyle(.secondary)
            .accessibilityLabel("Game version \(version)")
    }
}

#Preview {
    GameFooter()
        .preferredColorScheme(.dark)
}
