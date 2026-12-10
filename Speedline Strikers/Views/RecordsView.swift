//
//  RecordsView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct RecordsView: View {

    var onBack: (() -> Void)? = nil

    @ObservedObject private var manager = RecordManager.shared

    @State private var selectedTab: RecordTab = .overview

    // MARK: - Tabs

    enum RecordTab: String, CaseIterable, Identifiable {

        case overview = "Overview"
        case modes = "Modes"
        case history = "History"

        var id: String { rawValue }
    }

    // MARK: - Body

    var body: some View {

        VStack(spacing: 12) {

            GameHeader(
                title: "RECORDS",
                onBack: onBack
            )

            tabBar

            ScrollView {

                tabContent
                    .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
            .id(selectedTab)

            if let error = manager.storageError {

                Label(
                    "Storage error: \(error)",
                    systemImage: "exclamationmark.triangle"
                )
                .font(.caption)
                .foregroundStyle(.red)
            }

            GameFooter()
        }
        .foregroundStyle(.white)
        .background(Color.black.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .tint(.appBlue)
    }

    // MARK: - Tab Bar

    private var tabBar: some View {

        Picker("Records", selection: $selectedTab) {

            ForEach(RecordTab.allCases) { tab in

                Text(tab.rawValue)
                    .tag(tab)
            }
        }
        .pickerStyle(.segmented)
        .accessibilityLabel("Record category")
    }

    // MARK: - Tab Content

    @ViewBuilder
    private var tabContent: some View {

        switch selectedTab {

        case .overview:
            RecordOverviewView()

        case .modes:
            RecordModesView()

        case .history:
            RecordHistoryView()
        }
    }
}

// MARK: - Preview

#Preview("Records") {

    RecordsView {
        print("Back")
    }
    .preferredColorScheme(.dark)
}
