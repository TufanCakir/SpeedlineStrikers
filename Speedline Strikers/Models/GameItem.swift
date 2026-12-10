//
//  GameItem.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import Foundation

struct GameItem: Codable, Identifiable, Sendable {

    let id: String
    let name: String
    let description: String
    let rarity: String
    let color: String
    let icon: String
    let category: String
}
