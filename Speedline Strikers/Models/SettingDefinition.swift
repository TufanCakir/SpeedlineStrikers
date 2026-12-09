//
//  SettingDefinition.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import Foundation

struct SettingCategory: Codable, Identifiable, Sendable {

    let id: String
    let title: String
    let items: [SettingDefinition]
}

struct SettingDefinition: Codable, Identifiable, Sendable {

    enum SettingType: String, Codable, Sendable {

        case toggle
        case slider
        case picker
    }

    let id: String
    let title: String
    let icon: String
    let type: SettingType
    let defaultValue: String

    let options: [SettingOption]?
    let enabled: Bool?

    var isEnabled: Bool {
        enabled ?? true
    }
}

struct SettingOption: Codable, Identifiable, Sendable {

    let id: String
    let title: String
}
