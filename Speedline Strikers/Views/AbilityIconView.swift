//
//  AbilityIconView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct AbilityIconView: View {

    // MARK: - Configuration

    let ability: HypercarAbility

    var size: CGFloat = 32
    var gradientColors: [Color]? = nil
    var showAccessibilityLabel = true

    // MARK: - Body

    var body: some View {

        GameIconView(
            id: ability.icon,
            gradientColors: gradientColors,
            accessibilityTitle: showAccessibilityLabel
                ? ability.name
                : nil
        )
        .frame(width: size, height: size)
    }
}

// MARK: - Catalog Preview

#Preview("Ability Catalog") {

    ScrollView {

        LazyVGrid(
            columns: [
                GridItem(.adaptive(minimum: 80))
            ],
            spacing: 24
        ) {

            ForEach(HypercarAbility.catalog) { ability in

                VStack(spacing: 8) {

                    AbilityIconView(
                        ability: ability,
                        size: 48,
                        showAccessibilityLabel: false
                    )

                    Text(ability.name.uppercased())
                        .font(.caption2.weight(.heavy))
                        .italic()
                        .multilineTextAlignment(.center)

                    Text(
                        ability.isPassive
                            ? "PASSIVE"
                            : "ACTIVE"
                    )
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
    }
    .foregroundStyle(Color.appWhite)
    .background(Color.black.ignoresSafeArea())
    .preferredColorScheme(.dark)
}

// MARK: - Color Preview

#Preview("Ability Colors") {

    if let ability = HypercarAbility.catalog.first {

        HStack(spacing: 24) {

            AbilityIconView(
                ability: ability,
                size: 48
            )

            AbilityIconView(
                ability: ability,
                size: 48,
                gradientColors: [.white]
            )

            AbilityIconView(
                ability: ability,
                size: 48,
                gradientColors: [.orange, .red]
            )

            AbilityIconView(
                ability: ability,
                size: 48,
                gradientColors: [.gray]
            )
        }
        .padding()
        .background(.black)
        .preferredColorScheme(.dark)
    }
}
