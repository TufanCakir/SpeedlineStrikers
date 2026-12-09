//
//  AbilityIconView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct AbilityIconView: View {

    let ability: HypercarAbility

    var size: CGFloat = 32

    var body: some View {

        GameIconView(id: ability.icon)
            .frame(
                width: size,
                height: size
            )
            .accessibilityLabel(ability.name)
    }
}

#Preview {

    HStack(spacing: 24) {

        ForEach(HypercarAbility.catalog) { ability in

            VStack(spacing: 12) {

                AbilityIconView(
                    ability: ability,
                    size: 48
                )

                Text(ability.name)
                    .font(.caption2.bold())
            }
        }
    }
    .padding(24)
    .foregroundStyle(.white)
    .background(.black)
    .preferredColorScheme(.dark)
}
