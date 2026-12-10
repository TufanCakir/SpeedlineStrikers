//
//  HeaderEnergyView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 10.12.26.
//

import SwiftUI

struct HeaderEnergyView: View {

    private let energy = EventEnergyManager.shared

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in

            let amount = energy.available(at: context.date)
            let capacity = EventEnergyManager.capacity
            let nextRecharge = energy.nextRecharge(at: context.date)

            VStack(alignment: .trailing, spacing: 6) {

                energyBar(
                    amount: amount,
                    capacity: capacity
                )

                rechargeStatus(
                    date: context.date,
                    nextRecharge: nextRecharge
                )
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Energy")
            .accessibilityValue("\(amount) of \(capacity)")
        }
    }

    // MARK: - Energy Bar

    private func energyBar(
        amount: Int,
        capacity: Int
    ) -> some View {

        HStack(spacing: 3) {
            ForEach(0..<capacity, id: \.self) { index in
                EnergySegment()
                    .fill(
                        index < amount
                            ? AnyShapeStyle(
                                LinearGradient(
                                    colors: Color.appGradientColors,
                                    startPoint: .bottomLeading,
                                    endPoint: .topTrailing
                                )
                            )
                            : AnyShapeStyle(Color.appWhite.opacity(0.18))
                    )
                    .frame(width: 20, height: 18)
            }
            Text("\(amount)/\(capacity)")
                .font(.subheadline.bold().monospacedDigit())
                .foregroundStyle(
                    LinearGradient(
                        colors: Color.appGradientColors,
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .fixedSize()
        }
    }

    // MARK: - Recharge Status

    @ViewBuilder
    private func rechargeStatus(
        date: Date,
        nextRecharge: Date?
    ) -> some View {

        if let nextRecharge, nextRecharge > date {

            HStack(spacing: 4) {

                Text("+1")
                    .fontWeight(.bold)
                    .foregroundStyle(Color.appWhite)

                Text("in")

                Text(
                    timerInterval: date...nextRecharge,
                    countsDown: true
                )
                .monospacedDigit()
                .fixedSize()
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(Color.appWhite.opacity(0.85))

        } else {

            Text("FULL")
                .font(.caption.bold())
                .foregroundStyle(Color.appWhite)
        }
    }
}

// MARK: - Energy Segment

private struct EnergySegment: Shape {

    func path(in rect: CGRect) -> Path {

        let slant = rect.width * 0.2

        var path = Path()

        path.move(
            to: CGPoint(
                x: rect.minX + slant,
                y: rect.minY
            )
        )

        path.addLine(
            to: CGPoint(
                x: rect.maxX,
                y: rect.minY
            )
        )

        path.addLine(
            to: CGPoint(
                x: rect.maxX - slant,
                y: rect.maxY
            )
        )

        path.addLine(
            to: CGPoint(
                x: rect.minX,
                y: rect.maxY
            )
        )

        path.closeSubpath()

        return path
    }
}

#Preview {
    GameHeader(title: "Garage") {}
        .padding()
        .preferredColorScheme(.dark)
}
