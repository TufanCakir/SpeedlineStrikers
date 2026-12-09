//
//  BrandLogoShape.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct BrandLogoShape: Shape {

    func path(in rect: CGRect) -> Path {

        let scale =
            min(
                rect.width,
                rect.height
            ) / 100

        let offsetX = rect.midX - 50 * scale
        let offsetY = rect.midY - 50 * scale

        func point(
            _ x: CGFloat,
            _ y: CGFloat
        ) -> CGPoint {

            CGPoint(
                x: offsetX + x * scale,
                y: offsetY + y * scale
            )
        }

        var path = Path()

        // MARK: - S

        path.move(to: point(70, 18))

        path.addCurve(
            to: point(14, 35),
            control1: point(46, 12),
            control2: point(20, 17)
        )

        path.addCurve(
            to: point(39, 64),
            control1: point(6, 56),
            control2: point(24, 61)
        )

        path.addCurve(
            to: point(28, 79),
            control1: point(52, 67),
            control2: point(43, 79)
        )

        path.addLine(to: point(8, 76))

        path.addLine(to: point(2, 89))

        path.addCurve(
            to: point(61, 70),
            control1: point(28, 98),
            control2: point(56, 90)
        )

        path.addCurve(
            to: point(32, 43),
            control1: point(67, 50),
            control2: point(46, 46)
        )

        path.addCurve(
            to: point(64, 32),
            control1: point(20, 40),
            control2: point(33, 25)
        )

        path.closeSubpath()

        // MARK: - Squared

        path.move(to: point(74, 10))

        path.addCurve(
            to: point(99, 22),
            control1: point(91, 0),
            control2: point(104, 9)
        )

        path.addCurve(
            to: point(76, 41),
            control1: point(96, 30),
            control2: point(82, 35)
        )

        path.addLine(to: point(94, 41))

        path.addLine(to: point(91, 51))

        path.addLine(to: point(61, 51))

        path.addCurve(
            to: point(87, 22),
            control1: point(63, 35),
            control2: point(80, 28)
        )

        path.addCurve(
            to: point(72, 20),
            control1: point(95, 12),
            control2: point(82, 14)
        )

        path.closeSubpath()

        return path
    }
}

// MARK: - Preview

#Preview {

    VStack(spacing: 30) {

        BrandLogoShape()
            .fill(Color.appWhite)
            .frame(width: 128, height: 128)

        BrandLogoShape()
            .fill(Color.appBlue)
            .frame(width: 64, height: 64)

        BrandLogoShape()
            .fill(
                LinearGradient(
                    colors: Color.appGradientColors,
                    startPoint: .bottomLeading,
                    endPoint: .topTrailing
                )
            )
            .frame(width: 128, height: 128)
    }
    .padding(40)
    .background(.black)
}
