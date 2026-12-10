//
//  RecordManager.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import Combine
import Foundation

@MainActor
final class RecordManager: ObservableObject {

    static let shared = RecordManager()

    @Published private var allRecords: [RaceRecord] = []

    var records: [RaceRecord] { allRecords.filter { $0.eventID == nil } }
    func eventRecords(for eventID: String) -> [RaceRecord] {
        allRecords.filter { $0.eventID == eventID }
    }
    @Published private(set) var storageError: String?

    private var canSave = true

    private let fileURL = URL.applicationSupportDirectory
        .appendingPathComponent("records.json")

    private init() {
        load()
    }

    // MARK: - Storage

    private func load() {

        guard
            FileManager.default.fileExists(
                atPath: fileURL.path
            )
        else {
            return
        }

        do {

            let data = try Data(contentsOf: fileURL)

            allRecords = try JSONDecoder()
                .decode([RaceRecord].self, from: data)
                .sorted { $0.date > $1.date }

        } catch {

            canSave = false
            storageError = error.localizedDescription
        }
    }

    private func save() {

        guard canSave else { return }

        do {

            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )

            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted]

            let data = try encoder.encode(allRecords)

            try data.write(
                to: fileURL,
                options: .atomic
            )

            storageError = nil

        } catch {

            storageError = error.localizedDescription
        }
    }

    func deleteAllRecords() throws {
        if FileManager.default.fileExists(atPath: fileURL.path) {
            try FileManager.default.removeItem(at: fileURL)
        }
        allRecords = []
        canSave = true
        storageError = nil
    }

    // MARK: - Add Record

    func add(_ record: RaceRecord) {

        guard
            !allRecords.contains(where: {
                $0.id == record.id
            })
        else {
            return
        }

        allRecords.insert(record, at: 0)

        save()
    }

    // MARK: - Statistics

    var totalRaces: Int {
        records.count
    }

    var totalDistance: Double {
        records.reduce(0) { $0 + $1.distance }
    }

    var totalDuration: TimeInterval {
        records.reduce(0) { $0 + $1.duration }
    }

    var totalOvertakes: Int {
        records.reduce(0) { $0 + $1.overtakes }
    }

    var totalCollisions: Int {
        records.reduce(0) { $0 + $1.collisions }
    }

    var totalCredits: Int {
        records.reduce(0) { $0 + $1.credits }
    }

    var highestLevel: Int {
        records.map(\.level).max() ?? 0
    }

    var topSpeed: Double {
        records.map(\.topSpeed).max() ?? 0
    }

    var favoriteHypercarID: String? {

        Dictionary(
            grouping: records,
            by: \.hypercarID
        )
        .sorted {

            if $0.value.count == $1.value.count {
                return $0.key < $1.key
            }

            return $0.value.count > $1.value.count
        }
        .first?.key
    }

    // MARK: - Filtering

    func records(for modeID: String) -> [RaceRecord] {

        records.filter {
            $0.modeID == modeID
        }
    }

    func races(with hypercarID: String) -> Int {

        records.filter {
            $0.hypercarID == hypercarID
        }.count
    }

    // MARK: - Personal Best

    func bestRecord(for modeID: String, eventID: String? = nil) -> RaceRecord? {

        let results = allRecords.filter {
            $0.modeID == modeID && $0.eventID == eventID
        }

        switch modeID {

        case "sprint":

            return
                results
                .filter { $0.completed }
                .min { $0.duration < $1.duration }

        case "time_attack":

            return
                results
                .filter { $0.completed }
                .max { $0.distance < $1.distance }

        case "survival":

            return results.max {
                $0.duration < $1.duration
            }

        case "traffic_rush":

            return results.max {
                $0.overtakes < $1.overtakes
            }

        default:

            return results.max {
                $0.distance < $1.distance
            }
        }
    }
}
