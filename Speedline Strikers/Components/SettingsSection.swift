//
//  SettingsSection.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct SettingsSection: View {

    let category: SettingCategory

    private var visibleItems: [SettingDefinition] {
        category.items.filter(\.isEnabled)
    }

    var body: some View {

        VStack(alignment: .leading, spacing: 10) {

            Text(category.title)
                .font(.caption.bold())
                .tracking(3)
                .foregroundStyle(
                    LinearGradient(
                        colors: Color.appGradientColors,
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            VStack(spacing: 0) {

                ForEach(visibleItems) { setting in

                    SettingRow(setting: setting)

                    if setting.id != visibleItems.last?.id {

                        Divider()
                            .overlay(.white.opacity(0.05))
                            .padding(.horizontal, 16)
                    }
                }
            }
            .background(
                .white.opacity(0.06),
                in: RoundedRectangle(cornerRadius: 12)
            )
        }
    }
}
