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

    // MARK: - Appearance

    private var brandGradient: LinearGradient {
        LinearGradient(
            colors: Color.appGradientColors,
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    // MARK: - Formatting

    private var formattedTopSpeed: String {

        if settings.speedUnit == "mph" {
            return "\(Int(manager.topSpeed * 0.621371)) MPH"
        }

        return "\(Int(manager.topSpeed)) KM/H"
    }

    private var formattedDistance: String {

        let distance = manager.totalDistance / 1000

        return "\(distance.formatted(.number.precision(.fractionLength(2)))) KM"
    }

    // MARK: - Body

    var body: some View {

        VStack(alignment: .leading, spacing: 16) {

            personalBest

            sectionDivider

            statisticsSection

            favoriteHypercar
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Personal Best

    private var personalBest: some View {

        VStack(alignment: .leading, spacing: 6) {

            sectionTitle("PERSONAL BEST · ENDLESS")

            if let record = manager.bestRecord(for: "endless") {

                Text(record.formattedDistance)
                    .font(.system(size: 32, weight: .black))
                    .italic()
                    .monospacedDigit()
                    .foregroundStyle(brandGradient)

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
                    .font(.title2.weight(.black))
                    .italic()

                Text("Complete your first race.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 8)
    }

    // MARK: - Statistics

    private var statisticsSection: some View {

        VStack(alignment: .leading, spacing: 8) {

            sectionTitle("CAREER STATISTICS")

            VStack(spacing: 0) {

                statRow(
                    "TOTAL RACES",
                    value: manager.totalRaces.formatted(),
                    icon: "record_races"
                )

                statRow(
                    "TOTAL DISTANCE",
                    value: formattedDistance,
                    icon: "record_distance"
                )

                statRow(
                    "OVERTAKES",
                    value: manager.totalOvertakes.formatted(),
                    icon: "record_overtakes"
                )

                statRow(
                    "EARNED CREDITS",
                    value: "\(manager.totalCredits.formatted()) CR",
                    icon: "credits"
                )

                statRow(
                    "TOP SPEED",
                    value: formattedTopSpeed,
                    icon: "record_speed"
                )

                statRow(
                    "PLAY TIME",
                    value: RaceRecord.formatDuration(
                        manager.totalDuration
                    ),
                    icon: "record_duration"
                )

                statRow(
                    "COLLISIONS",
                    value: manager.totalCollisions.formatted(),
                    icon: "record_collisions"
                )

                statRow(
                    "HIGHEST LEVEL",
                    value: manager.highestLevel.formatted(),
                    icon: "records"
                )
            }
        }
    }

    // MARK: - Statistic Row

    private func statRow(
        _ title: String,
        value: String,
        icon: String
    ) -> some View {

        HStack(spacing: 12) {

            GameIconView(id: icon)
                .frame(width: 22, height: 22)
                .accessibilityHidden(true)

            Text(title)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)

            Spacer(minLength: 8)

            Text(value)
                .font(.subheadline.weight(.heavy))
                .italic()
                .monospacedDigit()
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(minHeight: 36)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Favorite Hypercar

    @ViewBuilder
    private var favoriteHypercar: some View {

        if let id = manager.favoriteHypercarID {

            let car = Hypercar.find(id)

            let races = manager.races(with: id)

            let usage = min(
                max(
                    Double(races) / Double(max(1, manager.totalRaces)),
                    0
                ),
                1
            )

            sectionDivider

            VStack(alignment: .leading, spacing: 8) {

                sectionTitle("FAVORITE HYPERCAR")

                HStack(spacing: 16) {

                    HypercarPreview(car: car)
                        .frame(width: 54, height: 84)
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 8) {

                        Text(car.name.uppercased())
                            .font(.headline.weight(.black))
                            .italic()

                        HStack {

                            Text("\(races.formatted()) RACES")
                                .font(.caption.monospaced())
                                .foregroundStyle(.secondary)

                            Spacer()

                            Text(
                                usage.formatted(
                                    .percent.precision(
                                        .fractionLength(1)
                                    )
                                )
                            )
                            .font(.subheadline.weight(.heavy))
                            .monospacedDigit()
                            .foregroundStyle(car.color)
                        }

                        ProgressView(value: usage)
                            .tint(car.color)
                            .accessibilityLabel("Usage rate")
                    }
                }
            }
        }
    }

    // MARK: - Section Title

    private func sectionTitle(_ title: String) -> some View {

        Text(title)
            .font(.caption2.weight(.heavy))
            .tracking(3)
            .foregroundStyle(brandGradient)
            .accessibilityAddTraits(.isHeader)
    }

    // MARK: - Section Divider

    private var sectionDivider: some View {

        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        Color.appBlue,
                        Color.white.opacity(0.15),
                        Color.clear,
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: 1)
    }
}

// MARK: - Preview

#Preview("Record Overview") {

    ScrollView {

        RecordOverviewView()
    }
    .foregroundStyle(.white)
    .background(Color.black.ignoresSafeArea())
    .preferredColorScheme(.dark)
}
