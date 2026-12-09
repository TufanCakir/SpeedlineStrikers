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

    enum RecordTab: String, CaseIterable, Identifiable {

        case overview = "Overview"
        case modes = "Modes"
        case history = "History"

        var id: String { rawValue }
    }

    var body: some View {

        VStack(spacing: 20) {

            GameHeader(
                title: "RECORDS",
                showCredits: true,
                onBack: onBack
            )

            titleView

            tabBar

            ScrollView {

                Group {

                    switch selectedTab {

                    case .overview:
                        RecordOverviewView()

                    case .modes:
                        RecordModesView()

                    case .history:
                        RecordHistoryView()
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)

            if let error = manager.storageError {

                Text("Storage error: \(error)")
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            GameFooter()
        }
        .padding(24)
        .foregroundStyle(.white)
        .background(.black)
        .preferredColorScheme(.dark)
    }

    // MARK: - Title

    private var titleView: some View {

        VStack(spacing: 8) {

            GameIconView(id: "records")
                .frame(width: 56, height: 56)

            Text("DRIVER RECORDS")
                .font(.system(size: 30, weight: .black))
                .italic()
                .foregroundStyle(
                    LinearGradient(
                        colors: Color.appGradientColors,
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            Text("YOUR RACING LEGACY")
                .font(.caption2.monospaced())
                .tracking(3)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Tabs

    private var tabBar: some View {

        HStack(spacing: 8) {

            ForEach(RecordTab.allCases) { tab in

                Button {

                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab
                    }

                } label: {

                    Text(tab.rawValue.uppercased())
                        .font(.caption.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            selectedTab == tab
                                ? Color.appBlue.opacity(0.35)
                                : Color.white.opacity(0.06),
                            in: RoundedRectangle(cornerRadius: 10)
                        )
                        .overlay {

                            RoundedRectangle(cornerRadius: 10)
                                .strokeBorder(
                                    selectedTab == tab
                                        ? Color.appBlue
                                        : Color.clear
                                )
                        }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(
                    selectedTab == tab ? .isSelected : []
                )
            }
        }
    }
}

#Preview {
    RecordsView {}
}
