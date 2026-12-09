//
//  RecordModesView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct RecordModesView: View {

    @ObservedObject private var manager = RecordManager.shared

    var body: some View {

        LazyVStack(spacing: 12) {

            ForEach(RaceMode.catalog) { mode in

                modeCard(mode)
            }
        }
    }

    private func modeCard(_ mode: RaceMode) -> some View {

        let record = manager.bestRecord(for: mode.id)

        let color = Color(hex: mode.accentColor)

        return VStack(alignment: .leading, spacing: 16) {

            HStack(spacing: 14) {

                GameIconView(id: mode.icon)
                    .frame(width: 44, height: 44)

                VStack(alignment: .leading, spacing: 6) {

                    Text(mode.name.uppercased())
                        .font(.headline)
                        .italic()

                    Text(recordTitle(for: mode.id))
                        .font(.caption2.monospaced())
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text(recordValue(record, modeID: mode.id))
                    .font(.system(size: 23, weight: .heavy))
                    .italic()
                    .foregroundStyle(color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }

            Divider()

            HStack {

                Text(
                    "\(manager.records(for: mode.id).count) RACES"
                )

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
        .padding(16)
        .background(
            .white.opacity(0.06),
            in: RoundedRectangle(cornerRadius: 12)
        )
        .overlay(alignment: .leading) {

            RoundedRectangle(cornerRadius: 2)
                .fill(color)
                .frame(width: 3)
                .padding(.vertical, 14)
        }
    }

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

#Preview {
    RecordModesView()
        .padding()
        .preferredColorScheme(.dark)
}
