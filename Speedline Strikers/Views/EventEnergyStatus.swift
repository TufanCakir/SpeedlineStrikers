//
//  EventEnergyStatus.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct EventEnergyStatus: View {
    let energy: EventEnergyManager
    let selectionValid: Bool
    let onStart: () -> Void

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let amount = energy.available(at: context.date)
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label("ENERGY", systemImage: "bolt.fill")
                    Spacer()
                    Text("\(amount) / \(EventEnergyManager.capacity)")
                        .monospacedDigit()
                }
                .font(.caption.bold())
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.appWhite.opacity(0.18))
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: Color.appGradientColors,
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(
                                width: geometry.size.width * CGFloat(amount)
                                    / CGFloat(EventEnergyManager.capacity)
                            )
                    }
                }
                .frame(height: 6)
                .accessibilityLabel("Energy")
                .accessibilityValue(
                    "\(amount) of \(EventEnergyManager.capacity)"
                )
                if let next = energy.nextRecharge(at: context.date) {
                    Text(
                        "Next energy at \(next, format: .dateTime.hour().minute())"
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                } else {
                    Text("Energy full").font(.caption).foregroundStyle(
                        .secondary
                    )
                }
                Text("One energy per race; one recharges every 15 minutes.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Button("START EVENT RACE · 1 ENERGY", action: onStart)
                    .buttonStyle(.borderedProminent)
                    .disabled(amount == 0 || !selectionValid)
            }
        }
    }
}
