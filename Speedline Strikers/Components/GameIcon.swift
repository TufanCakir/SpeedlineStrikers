//
//  GameIcon.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import Foundation

struct GameIcon: Codable, Identifiable, Sendable {

    enum IconType: String, Codable, Sendable {
        case vector
        case hypercar
    }

    let id: String
    let type: IconType
    let colors: [String]
    let paths: [[[CGFloat]]]

    static var catalog: [GameIcon] {

        GameDatabase.shared.icons
    }

    static func find(_ id: String) -> GameIcon? {

        GameDatabase.shared.icon(id: id)
    }
}
