//
//  GameDatabase.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import Foundation

final class GameDatabase: Sendable {

    // MARK: - Singleton

    static let shared: GameDatabase = {
        do {
            return try GameDatabase()
        } catch {
            return GameDatabase(loadError: error.localizedDescription)
        }
    }()

    let loadError: String?

    // MARK: - Resources

    private enum Resource: String {

        case hypercars
        case abilities
        case modes
        case icons
        case settings

        case studioPresets = "studio_presets"
        case studioBackgrounds = "studio_backgrounds"
    }

    // MARK: - Game Data

    let hypercars: [Hypercar]
    let abilities: [HypercarAbility]
    let modes: [RaceMode]
    let icons: [GameIcon]
    let settings: [SettingCategory]

    // MARK: - Studio Data

    let studioPresets: [StudioExportPreset]
    let studioBackgrounds: [StudioBackground]

    // MARK: - Lookup Tables

    private let hypercarIndex: [String: Hypercar]
    private let abilityIndex: [String: HypercarAbility]
    private let modeIndex: [String: RaceMode]
    private let iconIndex: [String: GameIcon]

    private let studioPresetIndex: [String: StudioExportPreset]
    private let studioBackgroundIndex: [String: StudioBackground]

    // MARK: - Initialization

    private init() throws {
        loadError = nil
        let startTime = ProcessInfo.processInfo.systemUptime

        // Load resources

        hypercars = try Self.load(.hypercars)
        abilities = try Self.load(.abilities)
        modes = try Self.load(.modes)
        icons = try Self.load(.icons)
        settings = try Self.load(.settings)

        studioPresets = try Self.load(.studioPresets)
        studioBackgrounds = try Self.load(.studioBackgrounds)

        // Create lookup tables

        hypercarIndex = try Self.createIndex(
            hypercars,
            resource: .hypercars
        )

        abilityIndex = try Self.createIndex(
            abilities,
            resource: .abilities
        )

        modeIndex = try Self.createIndex(
            modes,
            resource: .modes
        )

        iconIndex = try Self.createIndex(
            icons,
            resource: .icons
        )

        studioPresetIndex = try Self.createIndex(
            studioPresets,
            resource: .studioPresets
        )

        studioBackgroundIndex = try Self.createIndex(
            studioBackgrounds,
            resource: .studioBackgrounds
        )

        // Validate relationships

        try validateRelationships()

        // Print database information

        let loadingTime =
            ProcessInfo.processInfo.systemUptime - startTime

        printSummary(loadingTime: loadingTime)

    }

    // The app displays an error before creating any views that require game data.
    private init(loadError: String) {
        self.loadError = loadError
        hypercars = []
        abilities = []
        modes = []
        icons = []
        settings = []
        studioPresets = []
        studioBackgrounds = []
        hypercarIndex = [:]
        abilityIndex = [:]
        modeIndex = [:]
        iconIndex = [:]
        studioPresetIndex = [:]
        studioBackgroundIndex = [:]
    }

    // MARK: - Resource Loading

    private static func load<T: Decodable>(
        _ resource: Resource
    ) throws -> [T] {

        let items: [T] = try GameDataLoader.load(
            resource.rawValue
        )

        guard !items.isEmpty else {

            throw DatabaseError.emptyResource(
                resource.rawValue
            )
        }

        return items
    }

    // MARK: - Index Creation

    private static func createIndex<T: Identifiable>(
        _ items: [T],
        resource: Resource
    ) throws -> [String: T] where T.ID == String {

        var index: [String: T] = [:]

        index.reserveCapacity(items.count)

        for item in items {

            guard
                !item.id.trimmingCharacters(
                    in: .whitespacesAndNewlines
                ).isEmpty
            else {

                throw DatabaseError.emptyID(
                    resource.rawValue
                )
            }

            guard index[item.id] == nil else {

                throw DatabaseError.duplicateID(
                    resource: resource.rawValue,
                    id: item.id
                )
            }

            index[item.id] = item
        }

        return index
    }

    // MARK: - Validation

    private func validateRelationships() throws {

        try validateHypercars()
        try validateAbilities()
        try validateStarterCar()
        try validateStudioPresets()
    }

    private func validateHypercars() throws {

        for car in hypercars {

            guard abilityIndex[car.abilityID] != nil else {

                throw DatabaseError.invalidReference(
                    resource: "hypercars",
                    id: car.id,
                    reference: car.abilityID
                )
            }

            guard car.price >= 0,
                car.maxSpeed > 0,
                car.acceleration > 0,
                car.maxHealth > 0,
                car.frontWidth > 0,
                car.spoilerWidth > 0
            else {

                throw DatabaseError.invalidValue(
                    resource: "hypercars",
                    id: car.id
                )
            }
        }
    }

    private func validateAbilities() throws {

        for ability in abilities {

            guard iconIndex[ability.icon] != nil else {

                throw DatabaseError.invalidReference(
                    resource: "abilities",
                    id: ability.id,
                    reference: ability.icon
                )
            }

            guard ability.duration >= 0,
                ability.cooldown >= 0,
                ability.creditMultiplier >= 0,
                ability.speedMultiplier > 0
            else {

                throw DatabaseError.invalidValue(
                    resource: "abilities",
                    id: ability.id
                )
            }

            if !ability.isPassive {

                guard ability.duration > 0,
                    ability.cooldown >= ability.duration
                else {

                    throw DatabaseError.invalidValue(
                        resource: "abilities",
                        id: ability.id
                    )
                }
            }
        }
    }

    private func validateStarterCar() throws {

        guard let starter = hypercarIndex["striker"],
            starter.price == 0
        else {

            throw DatabaseError.missingStarterCar
        }
    }

    private func validateStudioPresets() throws {

        for preset in studioPresets {

            guard preset.width > 0,
                preset.height > 0
            else {

                throw DatabaseError.invalidValue(
                    resource: "studio_presets",
                    id: preset.id
                )
            }
        }
    }

    // MARK: - Hypercar Lookup

    func hypercar(id: String) -> Hypercar? {

        hypercarIndex[id]
    }

    // MARK: - Ability Lookup

    func ability(id: String) -> HypercarAbility? {

        abilityIndex[id]
    }

    // MARK: - Mode Lookup

    func mode(id: String) -> RaceMode? {

        modeIndex[id]
    }

    // MARK: - Icon Lookup

    func icon(id: String) -> GameIcon? {

        iconIndex[id]
    }

    // MARK: - Studio Lookup

    func studioPreset(id: String) -> StudioExportPreset? {

        studioPresetIndex[id]
    }

    func studioBackground(id: String) -> StudioBackground? {

        studioBackgroundIndex[id]
    }

    // MARK: - Default Content

    var starterHypercar: Hypercar {

        hypercarIndex["striker"] ?? hypercars[0]
    }

    var defaultMode: RaceMode {

        modeIndex["endless"] ?? modes[0]
    }

    var defaultStudioPreset: StudioExportPreset {

        studioPresetIndex["app_icon"] ?? studioPresets[0]
    }

    var defaultStudioBackground: StudioBackground {

        studioBackgroundIndex["black"] ?? studioBackgrounds[0]
    }

    // MARK: - Statistics

    var totalResources: Int {

        hypercars.count
            + abilities.count
            + modes.count
            + icons.count
            + settings.count
            + studioPresets.count
            + studioBackgrounds.count
    }

    var totalHypercars: Int {

        hypercars.count
    }

    var totalAbilities: Int {

        abilities.count
    }

    var totalModes: Int {

        modes.count
    }

    var totalIcons: Int {

        icons.count
    }

    var totalStudioBackgrounds: Int {

        studioBackgrounds.count
    }

    // MARK: - Debug Information

    private func printSummary(
        loadingTime: TimeInterval
    ) {

        #if DEBUG

            let milliseconds = String(
                format: "%.2f",
                loadingTime * 1000
            )

            print(
                """

                ========================================
                     SPEEDLINE STRIKERS DATABASE
                ========================================

                Hypercars:          \(hypercars.count)
                Abilities:          \(abilities.count)
                Race Modes:         \(modes.count)
                Vector Icons:       \(icons.count)
                Setting Categories: \(settings.count)
                Studio Presets:     \(studioPresets.count)
                Studio Backgrounds: \(studioBackgrounds.count)

                Total Entries:      \(totalResources)
                Loading Time:       \(milliseconds) ms

                Validation:        PASSED
                Status:            READY

                ========================================

                """
            )

        #endif
    }

    // MARK: - Database Errors

    private enum DatabaseError: LocalizedError {

        case emptyResource(String)
        case emptyID(String)

        case duplicateID(
            resource: String,
            id: String
        )

        case invalidReference(
            resource: String,
            id: String,
            reference: String
        )

        case invalidValue(
            resource: String,
            id: String
        )

        case missingStarterCar

        var errorDescription: String? {

            switch self {

            case .emptyResource(let resource):

                return "\(resource).json is empty."

            case .emptyID(let resource):

                return "\(resource).json contains an empty ID."

            case .duplicateID(let resource, let id):

                return """
                    Duplicate ID '\(id)' in \(resource).json.
                    """

            case .invalidReference(
                let resource,
                let id,
                let reference
            ):

                return """
                    Invalid reference '\(reference)' \
                    in '\(id)' from \(resource).json.
                    """

            case .invalidValue(let resource, let id):

                return """
                    Invalid configuration for '\(id)' \
                    in \(resource).json.
                    """

            case .missingStarterCar:

                return """
                    The free starter hypercar 'striker' is missing.
                    """
            }
        }
    }
}
