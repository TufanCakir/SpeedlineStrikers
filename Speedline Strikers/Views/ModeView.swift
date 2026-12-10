//
//  ModeView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct ModeView: View {
    var onBack: (() -> Void)? = nil
    let onSelect: (RaceMode) -> Void
    @State private var selectedID: String?

    var body: some View {
        VStack(spacing: 12) {
            GameHeader(title: "SELECT MODE", onBack: onBack)
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(RaceMode.catalog) { mode in
                        let selected = selectedID == mode.id
                        Button {
                            if selected {
                                onSelect(mode)
                            } else {
                                selectedID = mode.id
                            }
                        } label: {
                            HStack(spacing: 12) {
                                GameIconView(id: mode.icon)
                                    .frame(width: 26, height: 26)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(mode.name.uppercased())
                                        .font(.headline.weight(.heavy))
                                        .italic()
                                    if selected {
                                        Text(mode.description)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                        Text(
                                            mode.creditMultiplier > 0
                                                ? "\(mode.creditMultiplier.formatted())× CR"
                                                : "NO REWARDS"
                                        )
                                        .font(.caption2.monospaced().bold())
                                        .foregroundStyle(Color.appBlue)
                                    }
                                }
                                Spacer(minLength: 4)
                                if selected {
                                    Text("START · 1 ENERGY")
                                        .font(.caption2.bold())
                                    Image(systemName: "chevron.right")
                                        .font(.caption.bold())
                                }
                            }
                            .foregroundStyle(
                                selected ? Color.appBlue : Color.white
                            )
                            .frame(maxWidth: .infinity, minHeight: 52)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityValue(selected ? "Selected" : "")
                        .accessibilityHint(
                            selected
                                ? "Activate again to start."
                                : "Activate to select."
                        )
                    }
                }
                .frame(maxWidth: 420)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
            GameFooter()
        }
        .padding(16)
        .foregroundStyle(.white)
        .background(Color.black.ignoresSafeArea())
    }
}
