//
//  StudioCanvasView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI
import UIKit

struct StudioCanvasView: View {

    let car: Hypercar
    let background: StudioBackground

    let rotation: Double
    let zoom: CGFloat
    let position: CGSize

    let showLogo: Bool
    let showName: Bool
    let showStats: Bool

    // MARK: - Appearance

    private var isLightBackground: Bool {

        guard background.type != .transparent,
            !background.colors.isEmpty
        else {
            return false
        }

        let values = background.colors.map {
            luminance(of: Color(hex: $0))
        }

        let average =
            values.reduce(0, +)
            / Double(values.count)

        return average > 0.179
    }

    private var textColor: Color {
        isLightBackground ? .black : .white
    }

    private var secondaryTextColor: Color {
        textColor.opacity(0.65)
    }

    private var dividerColor: Color {
        textColor.opacity(0.18)
    }

    private var rarityTextColor: Color {
        luminance(of: car.color) > 0.179
            ? .black
            : .white
    }

    private var brandGradient: LinearGradient {

        LinearGradient(
            colors: isLightBackground
                ? [Color.appBlue, Color.black]
                : Color.appGradientColors,
            startPoint: .bottomLeading,
            endPoint: .topTrailing
        )
    }

    // MARK: - Body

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

                vehicleView(
                    size: size,
                    unit: unit
                )

                overlayView(unit: unit)
            }
            .frame(
                width: size.width,
                height: size.height
            )
            .clipped()
        }
    }

    // MARK: - Vehicle

    private func vehicleView(
        size: CGSize,
        unit: CGFloat
    ) -> some View {

        let isLandscape = size.width > size.height

        let hasFooter = showName || showStats

        let vehicleScale: CGFloat

        if isLandscape {
            vehicleScale = 0.48
        } else if showLogo && hasFooter {
            vehicleScale = 0.54
        } else {
            vehicleScale = 0.64
        }

        let overlayOffset: CGFloat =
            showLogo == hasFooter
            ? 0
            : showLogo
                ? unit * 0.06
                : -unit * 0.06

        return HypercarPreview(car: car)
            .frame(
                width: unit * vehicleScale * 0.62,
                height: unit * vehicleScale
            )
            .rotationEffect(.degrees(rotation))
            .scaleEffect(zoom)
            .offset(
                x: position.width * size.width,
                y: position.height * size.height
                    + overlayOffset
            )
    }

    // MARK: - Overlays

    private func overlayView(
        unit: CGFloat
    ) -> some View {

        VStack(spacing: unit * 0.025) {

            if showLogo {

                logoView(unit: unit)
            }

            Spacer(minLength: 0)

            if showName {

                nameView(unit: unit)
            }

            if showStats {

                statsView(unit: unit)
            }
        }
        .padding(unit * 0.055)
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .allowsHitTesting(false)
    }

    // MARK: - Brand Logo

    private func logoView(
        unit: CGFloat
    ) -> some View {

        VStack(spacing: unit * 0.015) {

            BrandLogoShape()
                .fill(brandGradient)
                .frame(
                    width: unit * 0.13,
                    height: unit * 0.13
                )
                .accessibilityHidden(true)

            HStack(spacing: unit * 0.012) {

                Text("SPEEDLINE")
                    .foregroundStyle(textColor)

                Text("STRIKERS")
                    .foregroundStyle(brandGradient)
            }
            .font(
                .system(
                    size: unit * 0.038,
                    weight: .black
                )
            )
            .italic()
            .tracking(unit * 0.002)
            .lineLimit(1)
            .minimumScaleFactor(0.5)

            Rectangle()
                .fill(brandGradient)
                .frame(
                    width: unit * 0.16,
                    height: unit * 0.002
                )
        }
    }

    // MARK: - Hypercar Name

    private func nameView(
        unit: CGFloat
    ) -> some View {

        VStack(spacing: unit * 0.018) {

            Text(car.name.uppercased())
                .font(
                    .system(
                        size: unit * 0.075,
                        weight: .black
                    )
                )
                .italic()
                .tracking(unit * 0.002)
                .foregroundStyle(textColor)
                .lineLimit(1)
                .minimumScaleFactor(0.4)

            rarityView(unit: unit)
        }
    }

    // MARK: - Rarity

    private func rarityView(
        unit: CGFloat
    ) -> some View {

        Text(car.rarity.uppercased())
            .font(
                .system(
                    size: unit * 0.024,
                    weight: .heavy,
                    design: .monospaced
                )
            )
            .tracking(unit * 0.006)
            .foregroundStyle(rarityTextColor)
            .padding(.horizontal, unit * 0.045)
            .padding(.vertical, unit * 0.012)
            .background {

                RoundedRectangle(
                    cornerRadius: unit * 0.008
                )
                .fill(car.color)
            }
    }

    // MARK: - Statistics

    private func statsView(
        unit: CGFloat
    ) -> some View {

        VStack(spacing: unit * 0.025) {

            Rectangle()
                .fill(dividerColor)
                .frame(height: unit * 0.002)

            HStack(spacing: unit * 0.015) {

                stat(
                    "TOP SPEED",
                    value: "\(car.displayedSpeed)",
                    subtitle: "KM/H",
                    icon: "record_speed",
                    unit: unit
                )

                statDivider(unit: unit)

                stat(
                    "HEALTH",
                    value: "\(car.maxHealth)",
                    subtitle: "HP",
                    icon: "mode_survival",
                    unit: unit
                )

                statDivider(unit: unit)

                stat(
                    "ACCELERATION",
                    value: "\(Int(car.acceleration))",
                    subtitle: nil,
                    icon: "record_overtakes",
                    unit: unit
                )
            }
        }
        .frame(maxWidth: unit * 0.9)
    }

    // MARK: - Statistic Item

    private func stat(
        _ title: String,
        value: String,
        subtitle: String?,
        icon: String,
        unit: CGFloat
    ) -> some View {

        VStack(spacing: unit * 0.008) {

            GameIconView(id: icon)
                .frame(
                    width: unit * 0.035,
                    height: unit * 0.035
                )

            HStack(
                alignment: .firstTextBaseline,
                spacing: unit * 0.004
            ) {

                Text(value)
                    .font(
                        .system(
                            size: unit * 0.045,
                            weight: .black
                        )
                    )
                    .italic()
                    .monospacedDigit()

                if let subtitle {

                    Text(subtitle)
                        .font(
                            .system(
                                size: unit * 0.016,
                                weight: .bold
                            )
                        )
                        .foregroundStyle(
                            secondaryTextColor
                        )
                }
            }
            .foregroundStyle(textColor)
            .lineLimit(1)
            .minimumScaleFactor(0.4)

            Text(title)
                .font(
                    .system(
                        size: unit * 0.018,
                        weight: .semibold,
                        design: .monospaced
                    )
                )
                .tracking(unit * 0.001)
                .foregroundStyle(secondaryTextColor)
                .lineLimit(1)
                .minimumScaleFactor(0.4)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Divider

    private func statDivider(
        unit: CGFloat
    ) -> some View {

        Rectangle()
            .fill(dividerColor)
            .frame(
                width: unit * 0.002,
                height: unit * 0.075
            )
    }

    // MARK: - Color Luminance

    private func luminance(
        of color: Color
    ) -> Double {

        let uiColor = UIColor(color)

        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0

        guard
            uiColor.getRed(
                &red,
                green: &green,
                blue: &blue,
                alpha: &alpha
            )
        else {
            return 0
        }

        func linear(_ value: CGFloat) -> Double {

            let component = Double(value)

            if component <= 0.04045 {
                return component / 12.92
            }

            return pow(
                (component + 0.055) / 1.055,
                2.4
            )
        }

        return 0.2126 * linear(red)
            + 0.7152 * linear(green)
            + 0.0722 * linear(blue)
    }
}

// MARK: - Previews

#Preview("Social Media Post") {

    StudioCanvasView(
        car: Hypercar.catalog[0],
        background: StudioBackground.catalog.first {
            $0.id == "speedline_strikers"
        } ?? StudioBackground.catalog[0],
        rotation: -30,
        zoom: 1,
        position: .zero,
        showLogo: true,
        showName: true,
        showStats: true
    )
    .frame(width: 350, height: 350)
}

#Preview("Social Media Story") {

    StudioCanvasView(
        car: Hypercar.catalog[0],
        background: StudioBackground.catalog.first {
            $0.id == "midnight"
        } ?? StudioBackground.catalog[0],
        rotation: 25,
        zoom: 1.2,
        position: .zero,
        showLogo: true,
        showName: true,
        showStats: true
    )
    .frame(width: 300, height: 533)
}

#Preview("App Icon") {

    StudioCanvasView(
        car: Hypercar.catalog[0],
        background: StudioBackground.catalog.first {
            $0.id == "speedline_strikers"
        } ?? StudioBackground.catalog[0],
        rotation: -35,
        zoom: 1.3,
        position: .zero,
        showLogo: false,
        showName: false,
        showStats: false
    )
    .frame(width: 350, height: 350)
}

#Preview("Landscape") {

    StudioCanvasView(
        car: Hypercar.catalog[0],
        background: StudioBackground.catalog.first {
            $0.id == "black"
        } ?? StudioBackground.catalog[0],
        rotation: -45,
        zoom: 1,
        position: .zero,
        showLogo: true,
        showName: true,
        showStats: true
    )
    .frame(width: 533, height: 300)
}
