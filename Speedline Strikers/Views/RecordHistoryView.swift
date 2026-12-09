//
//  RecordHistoryView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct RecordHistoryView: View {

    @ObservedObject private var manager = RecordManager.shared

    @State private var selectedModeID = "all"

    private var filteredRecords: [RaceRecord] {

        if selectedModeID == "all" {
            return manager.records
        }

        return manager.records(for: selectedModeID)
    }

    var body: some View {

        VStack(spacing: 16) {

            filterBar

            if filteredRecords.isEmpty {

                emptyView

            } else {

                LazyVStack(spacing: 12) {

                    ForEach(filteredRecords) { record in

                        recordCard(record)
                    }
                }
            }
        }
    }

    // MARK: - Filter

    private var filterBar: some View {

        ScrollView(.horizontal) {

            HStack(spacing: 8) {

                filterButton("ALL", id: "all")

                ForEach(RaceMode.catalog) { mode in

                    filterButton(
                        mode.name.uppercased(),
                        id: mode.id
                    )
                }
            }
        }
        .scrollIndicators(.hidden)
    }

    private func filterButton(
        _ title: String,
        id: String
    ) -> some View {

        Button {

            selectedModeID = id

        } label: {

            Text(title)
                .font(.caption2.bold())
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    selectedModeID == id
                        ? Color.appBlue.opacity(0.35)
                        : Color.white.opacity(0.06),
                    in: RoundedRectangle(cornerRadius: 8)
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Record Card

    private func recordCard(
        _ record: RaceRecord
    ) -> some View {

        let car = Hypercar.find(record.hypercarID)

        let mode = RaceMode.catalog.first {
            $0.id == record.modeID
        }

        let isBest =
            manager.bestRecord(for: record.modeID)?.id
            == record.id

        return VStack(alignment: .leading, spacing: 16) {

            HStack(spacing: 12) {

                GameIconView(
                    id: mode?.icon ?? "records"
                )
                .frame(width: 32, height: 32)

                VStack(alignment: .leading, spacing: 4) {

                    Text(
                        mode?.name.uppercased()
                            ?? record.modeID.uppercased()
                    )
                    .font(.headline)
                    .italic()

                    Text(
                        record.date.formatted(
                            date: .abbreviated,
                            time: .shortened
                        )
                    )
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                }

                Spacer()

                if isBest {

                    GameIconView(id: "records")
                        .frame(width: 24, height: 24)
                        .accessibilityLabel("Personal Best")
                }
            }

            HStack(spacing: 16) {

                HypercarPreview(car: car)
                    .frame(width: 50, height: 80)

                VStack(alignment: .leading, spacing: 8) {

                    Text(car.name.uppercased())
                        .font(.caption.bold())
                        .foregroundStyle(car.color)

                    Text(record.formattedDistance)
                        .font(.title2.bold())
                        .italic()

                    Text(record.formattedDuration)
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 8) {

                    Text("+\(record.credits) CR")
                        .font(.headline)
                        .foregroundStyle(Color.appBlue)

                    Text("LEVEL \(record.level)")
                        .font(.caption2.monospaced())
                        .foregroundStyle(.secondary)

                    Text(
                        record.completed
                            ? "COMPLETED"
                            : "RACE OVER"
                    )
                    .font(.caption2.bold())
                    .foregroundStyle(
                        record.completed
                            ? Color.green
                            : Color.secondary
                    )
                }
            }

            Divider()

            HStack {

                detail(
                    "OVERTAKES",
                    value: record.overtakes
                )

                Spacer()

                detail(
                    "COLLISIONS",
                    value: record.collisions
                )
            }
        }
        .padding(16)
        .background(
            .white.opacity(0.06),
            in: RoundedRectangle(cornerRadius: 12)
        )
    }

    private func detail(
        _ title: String,
        value: Int
    ) -> some View {

        VStack(alignment: .leading, spacing: 4) {

            Text(value.formatted())
                .font(.headline.monospaced())

            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Empty State

    private var emptyView: some View {

        VStack(spacing: 16) {

            GameIconView(id: "records")
                .frame(width: 64, height: 64)
                .opacity(0.5)

            Text("NO RACE HISTORY")
                .font(.headline)
                .italic()

            Text("Your race results will appear here.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
}

#Preview {
    RecordHistoryView()
        .padding()
        .preferredColorScheme(.dark)
}
