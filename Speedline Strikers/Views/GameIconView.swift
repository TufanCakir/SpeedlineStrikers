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
    var accessibilityTitle: String? = nil

    private static let canvasSize: CGFloat = 64

    // MARK: - Body

    var body: some View {

        iconContent
            .aspectRatio(1, contentMode: .fit)
            .accessibilityLabel(accessibilityTitle ?? "")
            .accessibilityHidden(accessibilityTitle == nil)
    }

    // MARK: - Icon Content

    @ViewBuilder
    private var iconContent: some View {

        if let icon = GameIcon.find(id) {

            switch icon.type {

            case .vector:
                vectorIcon(icon)

            case .hypercar:
                HypercarIconContent()

            }

        } else {

            missingIcon
        }
    }

    // MARK: - Vector Renderer

    private func vectorIcon(
        _ icon: GameIcon
    ) -> some View {

        let paths = icon.paths.compactMap(makePath)
        let shading = makeShading(for: icon)

        return normalizedCanvas { context in

            for path in paths {

                context.fill(
                    path,
                    with: shading
                )
            }
        }
    }

    // MARK: - Normalized Canvas

    private func normalizedCanvas(
        _ render: @escaping (GraphicsContext) -> Void
    ) -> some View {

        Canvas { context, size in

            let dimension = Self.canvasSize

            let scale =
                min(
                    size.width,
                    size.height
                ) / dimension

            guard scale.isFinite, scale > 0 else {
                return
            }

            var context = context

            context.translateBy(
                x: (size.width - dimension * scale) / 2,
                y: (size.height - dimension * scale) / 2
            )

            context.scaleBy(
                x: scale,
                y: scale
            )

            render(context)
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

        if !icon.colors.isEmpty {

            return icon.colors.map {
                Color(hex: $0)
            }
        }

        return Color.appGradientColors
    }

    // MARK: - Shading

    private func makeShading(
        for icon: GameIcon
    ) -> GraphicsContext.Shading {

        let colors = resolvedColors(for: icon)

        guard let firstColor = colors.first else {
            return .color(.appBlue)
        }

        guard colors.count > 1 else {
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

        guard points.count >= 3 else {
            return nil
        }

        var path = Path()

        for (index, point) in points.enumerated() {

            guard point.count == 2,
                point[0].isFinite,
                point[1].isFinite
            else {

                return nil
            }

            let coordinate = CGPoint(
                x: point[0],
                y: point[1]
            )

            if index == 0 {

                path.move(to: coordinate)

            } else {

                path.addLine(to: coordinate)
            }
        }

        path.closeSubpath()

        return path
    }

    // MARK: - Missing Icon

    private var missingIcon: some View {

        normalizedCanvas { context in

            let border = Path(
                roundedRect: CGRect(
                    x: 5,
                    y: 5,
                    width: 54,
                    height: 54
                ),
                cornerRadius: 8
            )

            context.stroke(
                border,
                with: .color(.gray.opacity(0.4)),
                lineWidth: 3
            )

            let cross = Path { path in

                path.move(
                    to: CGPoint(x: 21, y: 21)
                )

                path.addLine(
                    to: CGPoint(x: 43, y: 43)
                )

                path.move(
                    to: CGPoint(x: 43, y: 21)
                )

                path.addLine(
                    to: CGPoint(x: 21, y: 43)
                )
            }

            context.stroke(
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

// MARK: - Hypercar Icon

private struct HypercarIconContent: View {

    @AppStorage(GameStorageKey.selectedCar)
    private var selectedCar = "striker"

    var body: some View {

        HypercarPreview(
            car: Hypercar.find(selectedCar)
        )
        .padding(3)
    }
}

// MARK: - Catalog Preview

#Preview("Icon Catalog") {

    ScrollView {

        LazyVGrid(
            columns: [
                GridItem(.adaptive(minimum: 80))
            ],
            spacing: 20
        ) {

            ForEach(GameIcon.catalog) { icon in

                VStack(spacing: 8) {

                    GameIconView(id: icon.id)
                        .frame(width: 40, height: 40)

                    Text(icon.id)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
            }
        }
        .padding()
    }
    .background(Color.black.ignoresSafeArea())
    .preferredColorScheme(.dark)
}

// MARK: - Size Preview

#Preview("Icon Sizes") {

    HStack(spacing: 20) {

        ForEach([16, 24, 32, 48, 64], id: \.self) { size in

            VStack(spacing: 8) {

                GameIconView(id: "play")
                    .frame(
                        width: CGFloat(size),
                        height: CGFloat(size)
                    )

                Text("\(size) pt")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }
    .padding()
    .background(.black)
    .preferredColorScheme(.dark)
}

// MARK: - Gradient Preview

#Preview("Icon Colors") {

    HStack(spacing: 24) {

        GameIconView(id: "play")

        GameIconView(
            id: "play",
            gradientColors: [.white]
        )

        GameIconView(
            id: "play",
            gradientColors: [.red, .orange]
        )

        GameIconView(
            id: "play",
            gradientColors: [.purple, .blue]
        )

        GameIconView(id: "unknown_icon")
    }
    .frame(height: 48)
    .padding()
    .background(.black)
    .preferredColorScheme(.dark)
}
