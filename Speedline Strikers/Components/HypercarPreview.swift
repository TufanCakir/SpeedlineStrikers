//
//  HypercarPreview.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct HypercarPreview: View {

    let car: Hypercar

    // MARK: - Body

    var body: some View {

        Canvas { context, size in

            let scale = min(
                size.width / max(80, car.spoilerWidth + 16),
                size.height / 110
            )

            var ctx = context

            ctx.translateBy(
                x: size.width / 2,
                y: size.height / 2
            )

            ctx.scaleBy(
                x: scale,
                y: -scale
            )

            drawWheels(in: ctx)
            drawBody(in: ctx)
            drawStripes(in: ctx)
            drawCockpit(in: ctx)
            drawAirIntakes(in: ctx)
            drawSpoiler(in: ctx)
            drawLights(in: ctx)
        }
        .accessibilityLabel(car.name)
    }

    // MARK: - Wheels

    private func drawWheels(
        in ctx: GraphicsContext
    ) {

        let positions: [CGPoint] = [
            CGPoint(x: -22, y: 22),
            CGPoint(x: 22, y: 22),
            CGPoint(x: -23, y: -22),
            CGPoint(x: 23, y: -22),
        ]

        for position in positions {

            let wheel = CGRect(
                x: position.x - 4.5,
                y: position.y - 9.5,
                width: 9,
                height: 19
            )

            ctx.fill(
                Path(wheel),
                with: .color(car.wheels)
            )
        }
    }

    // MARK: - Body Shape

    private var bodyPath: Path {

        Path { path in

            path.move(
                to: CGPoint(
                    x: -car.frontWidth,
                    y: 42
                )
            )

            path.addLine(
                to: CGPoint(
                    x: car.frontWidth,
                    y: 42
                )
            )

            path.addLine(to: CGPoint(x: 22, y: 22))
            path.addLine(to: CGPoint(x: 19, y: -8))
            path.addLine(to: CGPoint(x: 23, y: -37))
            path.addLine(to: CGPoint(x: 17, y: -42))
            path.addLine(to: CGPoint(x: -17, y: -42))
            path.addLine(to: CGPoint(x: -23, y: -37))
            path.addLine(to: CGPoint(x: -19, y: -8))
            path.addLine(to: CGPoint(x: -22, y: 22))

            path.closeSubpath()
        }
    }

    private func drawBody(
        in ctx: GraphicsContext
    ) {

        ctx.fill(
            bodyPath,
            with: .color(car.color)
        )

        ctx.stroke(
            bodyPath,
            with: .color(.white),
            lineWidth: 1.5
        )
    }

    // MARK: - Racing Stripes

    private func drawStripes(
        in ctx: GraphicsContext
    ) {

        var clippedContext = ctx

        clippedContext.clip(to: bodyPath)

        for x: CGFloat in [-5.5, 2.5] {

            let stripe = CGRect(
                x: x,
                y: -38,
                width: 3,
                height: 76
            )

            clippedContext.fill(
                Path(stripe),
                with: .color(car.stripes)
            )
        }
    }

    // MARK: - Cockpit

    private func drawCockpit(
        in ctx: GraphicsContext
    ) {

        let cockpit = Path { path in

            path.move(to: CGPoint(x: -10, y: 18))
            path.addLine(to: CGPoint(x: 10, y: 18))
            path.addLine(to: CGPoint(x: 14, y: 5))
            path.addLine(to: CGPoint(x: 11, y: -13))
            path.addLine(to: CGPoint(x: -11, y: -13))
            path.addLine(to: CGPoint(x: -14, y: 5))

            path.closeSubpath()
        }

        ctx.fill(
            cockpit,
            with: .color(car.cockpit)
        )

        ctx.stroke(
            cockpit,
            with: .color(.gray.opacity(0.5)),
            lineWidth: 1.5
        )
    }

    // MARK: - Air Intakes

    private func drawAirIntakes(
        in ctx: GraphicsContext
    ) {

        for x: CGFloat in [-19.5, 14.5] {

            let intake = CGRect(
                x: x,
                y: -19,
                width: 5,
                height: 18
            )

            ctx.fill(
                Path(intake),
                with: .color(.black)
            )
        }
    }

    // MARK: - Rear Wing

    private func drawSpoiler(
        in ctx: GraphicsContext
    ) {

        let spoiler = CGRect(
            x: -car.spoilerWidth / 2,
            y: -40,
            width: car.spoilerWidth,
            height: 5
        )

        ctx.fill(
            Path(spoiler),
            with: .color(car.spoiler)
        )
    }

    // MARK: - Lights

    private func drawLights(
        in ctx: GraphicsContext
    ) {

        for x: CGFloat in [-15, 7] {

            let headlight = CGRect(
                x: x,
                y: 32,
                width: 8,
                height: 3
            )

            let rearLight = CGRect(
                x: x,
                y: -32,
                width: 8,
                height: 3
            )

            ctx.fill(
                Path(headlight),
                with: .color(.white)
            )

            ctx.fill(
                Path(rearLight),
                with: .color(.red)
            )
        }
    }
}

// MARK: - Preview

#Preview("Hypercar Collection") {

    ScrollView {

        LazyVGrid(
            columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
            ],
            spacing: 16
        ) {

            ForEach(Hypercar.catalog) { car in

                VStack(spacing: 12) {

                    Text(car.rarity)
                        .font(.caption2.bold())
                        .tracking(2)
                        .foregroundStyle(car.color)

                    HypercarPreview(car: car)
                        .frame(height: 180)

                    Text(car.name)
                        .font(.headline)
                        .italic()

                    Text("\(car.displayedSpeed) KM/H")
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    .white.opacity(0.05),
                    in: RoundedRectangle(
                        cornerRadius: 16
                    )
                )
            }
        }
        .padding()
    }
    .background(.black)
    .preferredColorScheme(.dark)
}
