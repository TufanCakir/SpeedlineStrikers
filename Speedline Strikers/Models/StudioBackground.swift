//
//  StudioBackground.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct StudioBackground: Codable, Identifiable, Sendable {

    enum BackgroundType: String, Codable, Sendable {

        case solid
        case gradient
        case grid
        case track
        case transparent
    }

    let id: String
    let name: String
    let type: BackgroundType
    let colors: [String]

    static var catalog: [StudioBackground] {
        GameDatabase.shared.studioBackgrounds
    }

    func color(
        at index: Int,
        fallback: Color = .black
    ) -> Color {

        guard colors.indices.contains(index) else {
            return fallback
        }

        return Color(hex: colors[index])
    }
}

struct StudioBackgroundView: View {

    let background: StudioBackground

    var body: some View {

        switch background.type {

        case .solid:

            background.color(at: 0)

        case .gradient:

            LinearGradient(
                colors: [
                    background.color(at: 0),
                    background.color(at: 1),
                ],
                startPoint: .bottomLeading,
                endPoint: .topTrailing
            )

        case .grid:

            gridBackground

        case .track:

            trackBackground

        case .transparent:

            Color.clear
        }
    }

    private var gridBackground: some View {

        Canvas { context, size in

            let spacing =
                min(
                    size.width,
                    size.height
                ) / 16

            guard spacing > 0 else { return }

            var path = Path()

            for x in stride(
                from: CGFloat.zero,
                through: size.width,
                by: spacing
            ) {

                path.move(to: CGPoint(x: x, y: 0))

                path.addLine(
                    to: CGPoint(x: x, y: size.height)
                )
            }

            for y in stride(
                from: CGFloat.zero,
                through: size.height,
                by: spacing
            ) {

                path.move(to: CGPoint(x: 0, y: y))

                path.addLine(
                    to: CGPoint(x: size.width, y: y)
                )
            }

            context.stroke(
                path,
                with: .color(background.color(at: 1)),
                lineWidth: max(0.5, spacing * 0.025)
            )
        }
        .background(background.color(at: 0))
    }

    private var trackBackground: some View {

        Canvas { context, size in

            let roadWidth = size.width * 0.65

            let left = (size.width - roadWidth) / 2

            let right = left + roadWidth

            let lineWidth = size.width * 0.004

            let road = CGRect(
                x: left,
                y: 0,
                width: roadWidth,
                height: size.height
            )

            context.fill(
                Path(road),
                with: .color(background.color(at: 1))
            )

            for x in [left, right] {

                var border = Path()

                border.move(to: CGPoint(x: x, y: 0))

                border.addLine(
                    to: CGPoint(x: x, y: size.height)
                )

                context.stroke(
                    border,
                    with: .color(.white),
                    lineWidth: lineWidth
                )
            }

            for lane in 1...2 {

                let x =
                    left
                    + roadWidth * CGFloat(lane) / 3

                var marker = Path()

                marker.move(to: CGPoint(x: x, y: 0))

                marker.addLine(
                    to: CGPoint(x: x, y: size.height)
                )

                context.stroke(
                    marker,
                    with: .color(background.color(at: 2)),
                    style: StrokeStyle(
                        lineWidth: lineWidth,
                        dash: [
                            size.width * 0.08,
                            size.width * 0.08,
                        ]
                    )
                )
            }
        }
        .background(background.color(at: 0))
    }
}
