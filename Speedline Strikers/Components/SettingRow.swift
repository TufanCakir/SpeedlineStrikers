//
//  SettingRow.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI
import UIKit

struct SettingRow: View {

    let setting: SettingDefinition

    @ObservedObject private var settings = GameSettings.shared

    var body: some View {

        VStack(alignment: .leading, spacing: 12) {

            HStack(spacing: 12) {

                GameIconView(id: setting.icon)
                    .frame(width: 26, height: 26)

                Text(setting.title)
                    .font(.subheadline.weight(.semibold))

                Spacer()

                if setting.type == .toggle {

                    toggleControl
                }

                if setting.type == .slider {

                    Text(
                        "\(Int(settings.double(setting.id) * 100))%"
                    )
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
                }
            }

            switch setting.type {

            case .toggle:

                EmptyView()

            case .slider:

                sliderControl

            case .picker:

                pickerControl
            }

            if !setting.isEnabled {

                Text("COMING SOON")
                    .font(.caption2.monospaced())
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .disabled(!setting.isEnabled)
        .opacity(setting.isEnabled ? 1 : 0.45)
    }

    // MARK: - Toggle

    private var toggleControl: some View {

        Toggle(
            setting.title,
            isOn: Binding(
                get: {
                    settings.bool(setting.id)
                },
                set: {
                    settings.set($0, for: setting.id)
                }
            )
        )
        .labelsHidden()
        .tint(.appBlue)
    }

    // MARK: - Slider

    private var sliderControl: some View {

        Slider(
            value: Binding(
                get: {
                    settings.double(setting.id)
                },
                set: {
                    settings.set($0, for: setting.id)
                }
            ),
            in: 0...1,
            step: 0.05
        )
        .tint(.appBlue)
        .accessibilityLabel(setting.title)
    }

    // MARK: - Picker

    private var availableOptions: [SettingOption] {

        let options = setting.options ?? []

        if setting.id == "frameRate" {

            return options.filter { option in

                guard let fps = Int(option.id) else {
                    return false
                }

                return fps <= UIScreen.main.maximumFramesPerSecond
            }
        }

        return options
    }

    private var pickerControl: some View {

        HStack(spacing: 8) {

            ForEach(availableOptions) { option in

                optionButton(option)
            }
        }
    }

    private func optionButton(
        _ option: SettingOption
    ) -> some View {

        let selected =
            settings.string(setting.id) == option.id

        return Button {

            withAnimation(.easeInOut(duration: 0.15)) {

                settings.set(option.id, for: setting.id)
            }

        } label: {

            Text(option.title)
                .font(.caption.bold())
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .foregroundStyle(
                    selected ? .white : .secondary
                )
                .background(
                    selected
                        ? Color.appBlue.opacity(0.35)
                        : Color.white.opacity(0.04),
                    in: RoundedRectangle(cornerRadius: 8)
                )
                .overlay {

                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(
                            selected
                                ? Color.appBlue
                                : Color.clear,
                            lineWidth: 1
                        )
                }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(
            selected ? .isSelected : []
        )
    }
}
