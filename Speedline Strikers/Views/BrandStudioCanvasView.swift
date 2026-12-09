//
//  BrandStudioCanvasView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct BrandStudioCanvasView: View {

    let background: StudioBackground

    var colors: [Color] = Color.appGradientColors

    var rotation: Double = 0

    var zoom: CGFloat = 0.65

    var position: CGSize = .zero

    var showTitle: Bool = false

    var body: some View {

        GeometryReader { geometry in

            let size = geometry.size

            let unit = min(
                size.width,
                size.height
            )

            ZStack {

                StudioBackgroundView(
                    background: background
                )

                BrandLogoShape()
                    .fill(
                        LinearGradient(
                            colors: colors,
                            startPoint: .bottomLeading,
                            endPoint: .topTrailing
                        )
                    )
                    .frame(
                        width: unit * zoom,
                        height: unit * zoom
                    )
                    .rotationEffect(.degrees(rotation))
                    .offset(
                        x: position.width * size.width,
                        y: position.height * size.height
                    )

                if showTitle {

                    VStack {

                        Spacer()

                        Text("SPEEDLINE STRIKERS")
                            .font(
                                .system(
                                    size: unit * 0.055,
                                    weight: .black
                                )
                            )
                            .italic()
                            .foregroundStyle(
                                colors.first ?? .white
                            )
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                    }
                    .padding(unit * 0.06)
                }
            }
            .frame(
                width: size.width,
                height: size.height
            )
            .clipped()
        }
    }
}

#Preview("App Icon") {

    BrandStudioCanvasView(
        background: StudioBackground.catalog.first {
            $0.id == "speedline_strikers"
        } ?? StudioBackground.catalog[0],
        colors: [.white, .white],
        rotation: 0,
        zoom: 0.65
    )
    .frame(width: 350, height: 350)
}
