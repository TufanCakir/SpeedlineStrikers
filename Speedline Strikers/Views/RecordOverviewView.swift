//
//  RecordOverviewView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct RecordOverviewView: View {

    @ObservedObject private var manager = RecordManager.shared

    @ObservedObject private var settings = GameSettings.shared

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
    ]

    private var formattedTopSpeed: String {

        if settings.speedUnit == "mph" {

            return "\(Int(manager.topSpeed * 0.621371)) MPH"
        }

        return "\(Int(manager.topSpeed)) KM/H"
    }

    var body: some View {

        VStack(spacing: 16) {

            personalBest

            LazyVGrid(columns: columns, spacing: 12) {

                statCard(
                    "TOTAL RACES",
                    value: manager.totalRaces.formatted(),
                    icon: "record_races"
                )

                statCard(
                    "TOTAL DISTANCE",
                    value: String(
                        format: "%.2f KM",
                        manager.totalDistance / 1000
                    ),
                    icon: "record_distance"
                )

                statCard(
                    "OVERTAKES",
                    value: manager.totalOvertakes.formatted(),
                    icon: "record_overtakes"
                )

                statCard(
                    "EARNED CREDITS",
                    value: "\(manager.totalCredits.formatted()) CR",
                    icon: "credits"
                )

                statCard(
                    "TOP SPEED",
                    value: formattedTopSpeed,
                    icon: "record_speed"
                )

                statCard(
                    "PLAY TIME",
                    value: RaceRecord.formatDuration(
                        manager.totalDuration
                    ),
                    icon: "record_duration"
                )

                statCard(
                    "COLLISIONS",
                    value: manager.totalCollisions.formatted(),
                    icon: "record_collisions"
                )

                statCard(
                    "HIGHEST LEVEL",
                    value: manager.highestLevel.formatted(),
                    icon: "records"
                )
            }

            favoriteHypercar
        }
    }

    // MARK: - Personal Best

    private var personalBest: some View {

        VStack(alignment: .leading, spacing: 12) {

            Text("PERSONAL BEST · ENDLESS")
                .font(.caption.bold())
                .tracking(1)
                .foregroundStyle(.secondary)

            if let record = manager.bestRecord(for: "endless") {

                Text(record.formattedDistance)
                    .font(.system(size: 36, weight: .black))
                    .italic()
                    .foregroundStyle(
                        LinearGradient(
                            colors: Color.appGradientColors,
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                HStack {

                    Text("LEVEL \(record.level)")

                    Spacer()

                    Text(
                        Hypercar.find(record.hypercarID)
                            .name.uppercased()
                    )
                }
                .font(.caption.monospaced())
                .foregroundStyle(.secondary)

            } else {

                Text("NO RECORD YET")
                    .font(.title2.bold())
                    .italic()

                Text("Complete your first race.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(
            Color.appBlue.opacity(0.12),
            in: RoundedRectangle(cornerRadius: 14)
        )
    }

    // MARK: - Statistic Card

    private func statCard(
        _ title: String,
        value: String,
        icon: String
    ) -> some View {

        VStack(alignment: .leading, spacing: 12) {

            GameIconView(id: icon)
                .frame(width: 30, height: 30)

            Text(value)
                .font(.system(size: 22, weight: .heavy))
                .italic()
                .lineLimit(1)
                .minimumScaleFactor(0.5)

            Text(title)
                .font(.caption2.monospaced())
                .foregroundStyle(.secondary)
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .padding(16)
        .background(
            .white.opacity(0.06),
            in: RoundedRectangle(cornerRadius: 12)
        )
    }

    // MARK: - Favorite Hypercar

    @ViewBuilder
    private var favoriteHypercar: some View {

        if let id = manager.favoriteHypercarID {

            let car = Hypercar.find(id)

            let races = manager.races(with: id)

            let usage =
                Double(races)
                / Double(max(1, manager.totalRaces))

            VStack(alignment: .leading, spacing: 12) {

                Text("FAVORITE HYPERCAR")
                    .font(.caption.bold())
                    .tracking(2)
                    .foregroundStyle(Color.appBlue)

                HStack(spacing: 20) {

                    HypercarPreview(car: car)
                        .frame(width: 70, height: 110)

                    VStack(alignment: .leading, spacing: 8) {

                        Text(car.name.uppercased())
                            .font(.headline)
                            .italic()

                        Text("\(races) RACES")
                            .font(.caption.monospaced())
                            .foregroundStyle(.secondary)

                        Text(
                            usage.formatted(
                                .percent.precision(
                                    .fractionLength(1)
                                )
                            )
                        )
                        .font(.title.bold())
                        .foregroundStyle(car.color)

                        Text("USAGE RATE")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()
                }
                .padding(16)
                .background(
                    .white.opacity(0.06),
                    in: RoundedRectangle(cornerRadius: 12)
                )
            }
        }
    }
}

#Preview {
    RecordOverviewView()
        .padding()
        .preferredColorScheme(.dark)
}
