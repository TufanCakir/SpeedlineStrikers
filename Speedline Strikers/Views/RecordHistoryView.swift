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
    @State private var showFilter = false

    // MARK: - Records

    private var filteredRecords: [RaceRecord] {

        let records =
            selectedModeID == "all"
            ? manager.records
            : manager.records(for: selectedModeID)

        return records.sorted {
            $0.date > $1.date
        }
    }

    private var selectedModeName: String {

        if selectedModeID == "all" {
            return "ALL"
        }

        return RaceMode.catalog.first {
            $0.id == selectedModeID
        }?.name.uppercased() ?? "ALL"
    }

    // MARK: - Body

    var body: some View {

        VStack(spacing: 12) {

            filterBar

            Divider()

            if filteredRecords.isEmpty {

                emptyView

            } else {

                LazyVStack(spacing: 12) {

                    ForEach(filteredRecords) { record in

                        recordRow(record)

                        if record.id != filteredRecords.last?.id {
                            Divider()
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Filter

    private var filterBar: some View {

        HStack {

            Text("\(filteredRecords.count.formatted()) RACES")
                .font(.caption.monospaced())
                .foregroundStyle(.secondary)

            Spacer()

            Button {

                showFilter.toggle()

            } label: {

                HStack(spacing: 8) {

                    Image(systemName: "line.3.horizontal.decrease")

                    Text(selectedModeName)
                        .font(.caption.weight(.heavy))

                    Image(systemName: "chevron.down")
                        .font(.caption2.bold())
                }
                .foregroundStyle(Color.appBlue)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Filter race history")
            .accessibilityValue(selectedModeName)
            .popover(isPresented: $showFilter) {

                filterContent
                    .presentationCompactAdaptation(.popover)
                    .preferredColorScheme(.dark)
            }
        }
    }

    // MARK: - Filter Popover

    private var filterContent: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("FILTER BY MODE")
                .font(.headline.weight(.black))
                .italic()
                .foregroundStyle(Color.appBlue)

            Divider()

            filterRow(
                "ALL",
                id: "all",
                icon: "records"
            )

            ForEach(RaceMode.catalog) { mode in

                filterRow(
                    mode.name.uppercased(),
                    id: mode.id,
                    icon: mode.icon
                )
            }
        }
        .padding(16)
        .frame(width: 260)
    }

    private func filterRow(
        _ title: String,
        id: String,
        icon: String
    ) -> some View {

        Button {

            selectedModeID = id
            showFilter = false

        } label: {

            HStack(spacing: 12) {

                GameIconView(id: icon)
                    .frame(width: 22, height: 22)
                    .accessibilityHidden(true)

                Text(title)
                    .font(.subheadline.weight(.heavy))
                    .italic()

                Spacer()

                if selectedModeID == id {

                    Image(systemName: "checkmark")
                        .font(.caption.bold())
                        .foregroundStyle(Color.appBlue)
                }
            }
            .foregroundStyle(
                selectedModeID == id
                    ? Color.appBlue
                    : Color.white
            )
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(
            selectedModeID == id ? .isSelected : []
        )
    }

    // MARK: - Record Row

    private func recordRow(
        _ record: RaceRecord
    ) -> some View {

        let mode = RaceMode.catalog.first {
            $0.id == record.modeID
        }

        let color =
            mode.map {
                Color(hex: $0.accentColor)
            } ?? Color.appBlue

        let isBest =
            manager.bestRecord(for: record.modeID)?.id
            == record.id

        return DisclosureGroup {

            recordDetails(record)

        } label: {

            HStack(spacing: 10) {

                Rectangle()
                    .fill(color)
                    .frame(width: 3, height: 28)

                GameIconView(id: mode?.icon ?? "records")
                    .frame(width: 24, height: 24)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 4) {

                    HStack(spacing: 6) {

                        Text(
                            mode?.name.uppercased()
                                ?? record.modeID.uppercased()
                        )
                        .font(.subheadline.weight(.black))
                        .italic()

                        if isBest {

                            GameIconView(id: "records")
                                .frame(width: 14, height: 14)
                                .accessibilityLabel("Personal Best")
                        }
                    }

                    Text(
                        record.date.formatted(
                            date: .abbreviated,
                            time: .shortened
                        )
                    )
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                }

                Spacer(minLength: 8)

                VStack(alignment: .trailing, spacing: 4) {

                    Text(record.formattedDistance)
                        .font(.headline.weight(.heavy))
                        .italic()
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)

                    Text("+\(record.credits.formatted()) CR")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(Color.appBlue)
                }
            }
            .foregroundStyle(.white)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .tint(Color.appBlue)
    }

    // MARK: - Record Details

    private func recordDetails(
        _ record: RaceRecord
    ) -> some View {

        let car = Hypercar.find(record.hypercarID)

        return VStack(alignment: .leading, spacing: 12) {

            HStack(spacing: 12) {

                HypercarPreview(car: car)
                    .frame(width: 38, height: 60)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 4) {

                    Text(car.name.uppercased())
                        .font(.subheadline.weight(.black))
                        .italic()
                        .foregroundStyle(car.color)

                    Text("LEVEL \(record.level)")
                        .font(.caption2.monospaced())
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text(
                    record.completed
                        ? "COMPLETED"
                        : "RACE OVER"
                )
                .font(.caption2.weight(.heavy))
                .foregroundStyle(
                    record.completed
                        ? Color.green
                        : Color.secondary
                )
            }

            HStack(alignment: .top) {

                detail(
                    "DURATION",
                    value: record.formattedDuration
                )

                Spacer()

                detail(
                    "OVERTAKES",
                    value: record.overtakes.formatted()
                )

                Spacer()

                detail(
                    "COLLISIONS",
                    value: record.collisions.formatted()
                )
            }
        }
        .padding(.vertical, 12)
    }

    // MARK: - Detail

    private func detail(
        _ title: String,
        value: String
    ) -> some View {

        VStack(alignment: .leading, spacing: 4) {

            Text(value)
                .font(.headline.weight(.heavy))
                .monospacedDigit()

            Text(title)
                .font(.caption2.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Empty State

    private var emptyView: some View {

        ContentUnavailableView {

            VStack(spacing: 12) {

                GameIconView(id: "records")
                    .frame(width: 44, height: 44)
                    .opacity(0.5)

                Text("NO RACE HISTORY")
                    .font(.headline.weight(.black))
                    .italic()
            }

        } description: {

            Text(
                selectedModeID == "all"
                    ? "Your race results will appear here."
                    : "No records for this mode."
            )
            .font(.caption)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Preview

#Preview("Record History") {

    ScrollView {

        RecordHistoryView()
    }
    .foregroundStyle(.white)
    .background(Color.black.ignoresSafeArea())
    .preferredColorScheme(.dark)
}
