//
//  RecordModesView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct RecordModesView: View {

    @ObservedObject private var manager = RecordManager.shared

    // MARK: - Body

    var body: some View {

        LazyVStack(spacing: 12) {

            ForEach(RaceMode.catalog) { mode in

                modeRow(mode)

                if mode.id != RaceMode.catalog.last?.id {

                    Divider()
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Mode Row

    private func modeRow(_ mode: RaceMode) -> some View {

        let record = manager.bestRecord(for: mode.id)
        let color = Color(hex: mode.accentColor)
        let raceCount = manager.records(for: mode.id).count

        return VStack(alignment: .leading, spacing: 8) {

            HStack(spacing: 12) {

                Rectangle()
                    .fill(color)
                    .frame(width: 3, height: 28)

                GameIconView(id: mode.icon)
                    .frame(width: 26, height: 26)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 4) {

                    Text(mode.name.uppercased())
                        .font(.system(size: 17, weight: .black))
                        .italic()

                    Text(recordTitle(for: mode.id))
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 8)

                Text(recordValue(record, modeID: mode.id))
                    .font(.title3.weight(.black))
                    .italic()
                    .monospacedDigit()
                    .foregroundStyle(
                        record == nil ? Color.secondary : color
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }

            HStack {

                Text("\(raceCount.formatted()) RACES")

                Spacer()

                if let record {

                    Text(
                        Hypercar.find(record.hypercarID)
                            .name.uppercased()
                    )

                } else {

                    Text("NO RECORD")
                }
            }
            .font(.caption2.monospaced())
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Record Title

    private func recordTitle(for modeID: String) -> String {

        switch modeID {

        case "sprint":
            return "FASTEST FINISH"

        case "survival":
            return "LONGEST SURVIVAL"

        case "traffic_rush":
            return "MOST OVERTAKES"

        case "free_drive":
            return "LONGEST DRIVE"

        default:
            return "BEST DISTANCE"
        }
    }

    // MARK: - Record Value

    private func recordValue(
        _ record: RaceRecord?,
        modeID: String
    ) -> String {

        guard let record else {
            return "--"
        }

        switch modeID {

        case "sprint", "survival":
            return record.formattedDuration

        case "traffic_rush":
            return record.overtakes.formatted()

        default:
            return record.formattedDistance
        }
    }
}

// MARK: - Preview

#Preview("Record Modes") {

    ScrollView {

        RecordModesView()
    }
    .foregroundStyle(.white)
    .background(Color.black.ignoresSafeArea())
    .preferredColorScheme(.dark)
}
