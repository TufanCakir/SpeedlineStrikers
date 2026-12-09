//
//  GameIconView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct GameIconView: View {

    // MARK: - Configuration

    let id: String

    var gradientColors: [Color]? = nil

    @AppStorage("selectedCar")
    private var selectedCar = "striker"

    private static let canvasSize: CGFloat = 64

    // MARK: - Icon

    private var icon: GameIcon? {

        GameIcon.find(id)
    }

    // MARK: - Body

    var body: some View {

        Group {

            if let icon {

                switch icon.type {

                case .vector:

                    vectorIcon(icon)

                case .hypercar:

                    hypercarIcon
                }

            } else {

                missingIcon
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    // MARK: - Hypercar Renderer

    private var hypercarIcon: some View {

        HypercarPreview(
            car: Hypercar.find(selectedCar)
        )
        .padding(3)
    }

    // MARK: - Vector Renderer

    private func vectorIcon(
        _ icon: GameIcon
    ) -> some View {

        Canvas { context, size in

            let dimension = Self.canvasSize

            let scale = min(
                size.width / dimension,
                size.height / dimension
            )

            guard scale > 0 else { return }

            var ctx = context

            ctx.translateBy(
                x: (size.width - dimension * scale) / 2,
                y: (size.height - dimension * scale) / 2
            )

            ctx.scaleBy(
                x: scale,
                y: scale
            )

            let colors = resolvedColors(for: icon)

            let shading = makeShading(
                colors: colors
            )

            for points in icon.paths {

                guard
                    let path = makePath(
                        from: points
                    )
                else {

                    continue
                }

                ctx.fill(
                    path,
                    with: shading
                )
            }
        }
    }

    // MARK: - Colors

    private func resolvedColors(
        for icon: GameIcon
    ) -> [Color] {

        if let gradientColors,
            !gradientColors.isEmpty
        {

            return gradientColors
        }

        let colors = icon.colors.map {

            Color(hex: $0)
        }

        return colors.isEmpty
            ? Color.appGradientColors
            : colors
    }

    // MARK: - Shading

    private func makeShading(
        colors: [Color]
    ) -> GraphicsContext.Shading {

        guard let firstColor = colors.first else {

            return .color(Color.appBlue)
        }

        if colors.count == 1 {

            return .color(firstColor)
        }

        return .linearGradient(

            Gradient(colors: colors),

            startPoint: CGPoint(
                x: 0,
                y: Self.canvasSize
            ),

            endPoint: CGPoint(
                x: Self.canvasSize,
                y: 0
            )
        )
    }

    // MARK: - Path Builder

    private func makePath(
        from points: [[CGFloat]]
    ) -> Path? {

        let coordinates = points.compactMap {
            point -> CGPoint? in

            guard point.count == 2,
                point[0].isFinite,
                point[1].isFinite
            else {

                return nil
            }

            return CGPoint(
                x: point[0],
                y: point[1]
            )
        }

        guard coordinates.count >= 3,
            let first = coordinates.first
        else {

            return nil
        }

        var path = Path()

        path.move(to: first)

        for point in coordinates.dropFirst() {

            path.addLine(to: point)
        }

        path.closeSubpath()

        return path
    }

    // MARK: - Missing Icon

    private var missingIcon: some View {

        Canvas { context, size in

            let unit =
                min(
                    size.width,
                    size.height
                ) / Self.canvasSize

            var ctx = context

            ctx.translateBy(
                x: (size.width - 64 * unit) / 2,
                y: (size.height - 64 * unit) / 2
            )

            ctx.scaleBy(
                x: unit,
                y: unit
            )

            let border = Path(
                roundedRect: CGRect(
                    x: 5,
                    y: 5,
                    width: 54,
                    height: 54
                ),
                cornerRadius: 8
            )

            ctx.stroke(
                border,
                with: .color(.gray.opacity(0.4)),
                lineWidth: 3
            )

            var cross = Path()

            cross.move(
                to: CGPoint(x: 21, y: 21)
            )

            cross.addLine(
                to: CGPoint(x: 43, y: 43)
            )

            cross.move(
                to: CGPoint(x: 43, y: 21)
            )

            cross.addLine(
                to: CGPoint(x: 21, y: 43)
            )

            ctx.stroke(
                cross,
                with: .color(.gray),
                style: StrokeStyle(
                    lineWidth: 5,
                    lineCap: .round
                )
            )
        }
    }
}

// MARK: - Preview

#Preview {

    ScrollView {

        LazyVGrid(
            columns: [
                GridItem(.adaptive(minimum: 80))
            ],
            spacing: 24
        ) {

            ForEach(GameIcon.catalog) { icon in

                VStack(spacing: 8) {

                    GameIconView(id: icon.id)
                        .frame(width: 48, height: 48)

                    Text(icon.id)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
            }
        }
        .padding(24)
    }
    .background(.black)
    .preferredColorScheme(.dark)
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
