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

    @ObservedObject
    private var settings = GameSettings.shared

    // MARK: - Body

    var body: some View {

        Group {

            switch setting.type {

            case .toggle:
                toggleControl

            case .slider:
                sliderControl

            case .picker:
                pickerControl
            }
        }
        .tint(.appBlue)
        .frame(minHeight: 44)
    }

    // MARK: - Setting Label

    private var settingLabel: some View {

        HStack(spacing: 12) {

            GameIconView(id: setting.icon)
                .frame(width: 24, height: 24)

            Text(setting.title)
                .font(.subheadline.weight(.semibold))
        }
    }

    // MARK: - Bindings

    private var toggleBinding: Binding<Bool> {

        Binding(
            get: {
                settings.bool(setting.id)
            },
            set: {
                settings.set($0, for: setting.id)
            }
        )
    }

    private var sliderBinding: Binding<Double> {

        Binding(
            get: {
                let value = settings.double(setting.id)

                return value.isFinite
                    ? min(max(value, 0), 1)
                    : 0
            },
            set: {
                settings.set($0, for: setting.id)
            }
        )
    }

    private var pickerBinding: Binding<String> {

        Binding(
            get: {
                settings.string(setting.id)
            },
            set: {
                settings.set($0, for: setting.id)
            }
        )
    }

    // MARK: - Toggle

    private var toggleControl: some View {

        Toggle(isOn: toggleBinding) {

            settingLabel
        }
    }

    // MARK: - Slider

    private var sliderControl: some View {

        VStack(alignment: .leading, spacing: 8) {

            HStack {

                settingLabel

                Spacer()

                Text(
                    sliderBinding.wrappedValue.formatted(
                        .percent.precision(
                            .fractionLength(0)
                        )
                    )
                )
                .font(.caption.weight(.heavy))
                .monospacedDigit()
                .foregroundStyle(Color.appBlue)
                .accessibilityHidden(true)
            }

            Slider(
                value: sliderBinding,
                in: 0...1,
                step: 0.05
            )
            .accessibilityLabel(setting.title)
        }
    }

    // MARK: - Available Options

    private var availableOptions: [SettingOption] {

        let options = setting.options ?? []

        guard setting.id == "frameRate" else {
            return options
        }

        return options.filter { option in

            guard let fps = Int(option.id) else {
                return false
            }

            return fps <= UIScreen.main.maximumFramesPerSecond
        }
    }

    // MARK: - Picker

    private var pickerControl: some View {

        VStack(alignment: .leading, spacing: 8) {

            settingLabel

            if availableOptions.isEmpty {

                Text("NO OPTIONS AVAILABLE")
                    .font(.caption2.weight(.heavy))
                    .foregroundStyle(.secondary)

            } else if availableOptions.count <= 3 {

                nativePicker
                    .pickerStyle(.segmented)

            } else {

                nativePicker
                    .pickerStyle(.menu)
            }
        }
    }

    private var nativePicker: some View {

        Picker(
            setting.title,
            selection: pickerBinding
        ) {

            ForEach(availableOptions) { option in

                Text(option.title)
                    .tag(option.id)
            }
        }
        .labelsHidden()
    }
}
