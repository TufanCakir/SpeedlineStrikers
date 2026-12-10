//
//  BrandStudioCanvasView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct BrandStudioCanvasView: View {

    // MARK: - Configuration

    let background: StudioBackground

    var colors: [Color] = Color.appGradientColors

    var rotation: Double = 0
    var zoom: CGFloat = 0.65
    var position: CGSize = .zero

    var showTitle: Bool = false

    // MARK: - Appearance

    private var resolvedColors: [Color] {

        colors.isEmpty
            ? [.white]
            : colors
    }

    private var logoGradient: LinearGradient {

        LinearGradient(
            colors: resolvedColors,
            startPoint: .bottomLeading,
            endPoint: .topTrailing
        )
    }

    // MARK: - Body

    var body: some View {

        GeometryReader { geometry in

            let size = geometry.size
            let unit = min(size.width, size.height)

            ZStack {

                StudioBackgroundView(
                    background: background
                )

                logoView(
                    unit: unit,
                    size: size
                )
            }
            .frame(
                width: size.width,
                height: size.height
            )
            .overlay(alignment: .bottom) {

                if showTitle {

                    titleView(unit: unit)
                }
            }
            .clipped()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Speedline Strikers logo")
    }

    // MARK: - Logo

    private func logoView(
        unit: CGFloat,
        size: CGSize
    ) -> some View {

        BrandLogoShape()
            .fill(logoGradient)
            .frame(
                width: unit * safeZoom,
                height: unit * safeZoom
            )
            .rotationEffect(.degrees(safeRotation))
            .offset(
                x: safePosition.width * size.width,
                y: safePosition.height * size.height
            )
    }

    // MARK: - Title

    private func titleView(
        unit: CGFloat
    ) -> some View {

        Text("SPEEDLINE STRIKERS")
            .font(
                .system(
                    size: unit * 0.055,
                    weight: .black
                )
            )
            .italic()
            .foregroundStyle(logoGradient)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding(unit * 0.06)
            .frame(maxWidth: .infinity)
    }

    // MARK: - Validation

    private var safeZoom: CGFloat {

        guard zoom.isFinite else {
            return 0.65
        }

        return max(0, zoom)
    }

    private var safeRotation: Double {

        rotation.isFinite
            ? rotation
            : 0
    }

    private var safePosition: CGSize {

        CGSize(
            width: position.width.isFinite
                ? position.width
                : 0,

            height: position.height.isFinite
                ? position.height
                : 0
        )
    }
}

// MARK: - Previews

#Preview("App Icon") {

    BrandStudioCanvasView(
        background: StudioBackground.catalog.first {
            $0.id == "speedline_strikers"
        } ?? StudioBackground.catalog[0],
        colors: [.white],
        zoom: 0.65
    )
    .frame(width: 350, height: 350)
}

#Preview("Portrait") {

    BrandStudioCanvasView(
        background: StudioBackground.catalog[0],
        colors: Color.appGradientColors,
        zoom: 0.8,
        showTitle: true
    )
    .frame(width: 220, height: 390)
}

#Preview("Landscape") {

    BrandStudioCanvasView(
        background: StudioBackground.catalog[0],
        colors: Color.appGradientColors,
        zoom: 0.75,
        showTitle: true
    )
    .frame(width: 390, height: 220)
}

#Preview("Transform") {

    BrandStudioCanvasView(
        background: StudioBackground.catalog[0],
        colors: [.blue, .white],
        rotation: 45,
        zoom: 0.5,
        position: CGSize(
            width: 0.15,
            height: -0.15
        ),
        showTitle: true
    )
    .frame(width: 350, height: 350)
}
