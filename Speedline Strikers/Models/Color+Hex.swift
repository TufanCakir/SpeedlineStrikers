//
//  Color+Hex.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 08.12.26.
//

import SwiftUI

extension Color {
    static let appWhite = Color(hex: "#FFFFFF")
    static let appBlue = Color(hex: "#0051FF")
    static let appGradientColors: [Color] = [.appBlue, .appWhite]


    init(hex: String) {

        let hex = hex.trimmingCharacters(
            in: CharacterSet.alphanumerics.inverted
        )

        guard hex.count == 6,
            let value = UInt64(hex, radix: 16)
        else {
            self = .white
            return
        }

        self.init(
            red: Double((value >> 16) & 255) / 255,
            green: Double((value >> 8) & 255) / 255,
            blue: Double(value & 255) / 255
        )
    }
}

#Preview {
    ContentView()
}
