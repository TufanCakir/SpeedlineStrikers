//
//  GameIconView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct GameIconView: View {

    let id: String
    var gradientColors: [Color]? = nil

    @AppStorage("selectedCar")
    private var selectedCar = "striker"

    private var icon: GameIcon? {
        GameIcon.find(id)
    }

    var body: some View {

        Group {

            if let icon {

                switch icon.type {

                case .vector:

                    vectorIcon(icon)

                case .hypercar:

                    HypercarPreview(
                        car: Hypercar.find(selectedCar)
                    )
                }

            } else {

                Image(systemName: "questionmark")
                    .foregroundStyle(.secondary)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    // MARK: - Vector Renderer

    private func vectorIcon(
        _ icon: GameIcon
    ) -> some View {

        Canvas { context, size in

            let scale = min(
                size.width / 64,
                size.height / 64
            )

            var ctx = context

            ctx.translateBy(
                x: (size.width - 64 * scale) / 2,
                y: (size.height - 64 * scale) / 2
            )

            ctx.scaleBy(x: scale, y: scale)

            let colors =
                gradientColors
                ?? icon.colors.map {
                    Color(hex: $0)
                }

            let gradient = Gradient(
                colors: colors.count >= 2
                    ? colors
                    : Color.appGradientColors
            )

            for points in icon.paths {

                let validPoints = points.filter {
                    $0.count == 2
                }

                guard let first = validPoints.first else {
                    continue
                }

                var path = Path()

                path.move(
                    to: CGPoint(
                        x: first[0],
                        y: first[1]
                    )
                )

                for point in validPoints.dropFirst() {

                    path.addLine(
                        to: CGPoint(
                            x: point[0],
                            y: point[1]
                        )
                    )
                }

                path.closeSubpath()

                ctx.fill(
                    path,
                    with: .linearGradient(
                        gradient,
                        startPoint: CGPoint(x: 0, y: 64),
                        endPoint: CGPoint(x: 64, y: 0)
                    )
                )
            }
        }
    }
}

#Preview {

    HStack(spacing: 24) {

        GameIconView(id: "play")

        GameIconView(id: "garage")

        GameIconView(id: "records")

        GameIconView(id: "settings")
    }
    .frame(height: 48)
    .padding()
    .background(.black)
}
