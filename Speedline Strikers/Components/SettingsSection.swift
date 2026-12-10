//
//  SettingsSection.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct SettingsSection: View {

    let category: SettingCategory

    // MARK: - Data

    private var visibleItems: [SettingDefinition] {

        category.items.filter(\.isEnabled)
    }

    // MARK: - Body

    var body: some View {

        if !visibleItems.isEmpty {

            VStack(alignment: .leading, spacing: 12) {

                Section {

                    settingsContent

                } header: {

                    sectionHeader
                }
            }
        }
    }

    // MARK: - Header

    private var sectionHeader: some View {

        Text(category.title.uppercased())
            .font(.caption2.weight(.heavy))
            .tracking(3)
            .foregroundStyle(
                LinearGradient(
                    colors: Color.appGradientColors,
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .accessibilityAddTraits(.isHeader)
    }

    // MARK: - Content

    private var settingsContent: some View {

        VStack(spacing: 12) {

            ForEach(visibleItems) { setting in

                SettingRow(setting: setting)

                if setting.id != visibleItems.last?.id {

                    Divider()
                }
            }
        }
    }
}

// MARK: - Preview

#Preview("Settings Sections") {

    ScrollView {

        VStack(spacing: 24) {

            ForEach(GameSettings.shared.categories) { category in

                SettingsSection(category: category)
            }
        }
        .padding()
    }
    .foregroundStyle(Color.appWhite)
    .background(Color.black.ignoresSafeArea())
    .preferredColorScheme(.dark)
    .tint(.appBlue)
}
