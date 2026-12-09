//
//  StartView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct StartView: View {

    let onStart: () -> Void

    // MARK: - State

    @State private var animate = false
    @State private var isStarting = false

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    // MARK: - Appearance

    private var brandGradient: LinearGradient {

        LinearGradient(
            colors: Color.appGradientColors,
            startPoint: .bottomLeading,
            endPoint: .topTrailing
        )
    }

    // MARK: - Body

    var body: some View {

        GeometryReader { geometry in

            let unit = min(
                geometry.size.width,
                geometry.size.height
            )

            ZStack {

                Color.black
                    .ignoresSafeArea()

                VStack(spacing: 0) {

                    Spacer(minLength: 20)

                    brandSection(unit: unit)

                    Spacer(minLength: 24)

                    startPrompt

                    Spacer(minLength: 24)

                    GameFooter()
                }
                .padding(24)
                .frame(
                    maxWidth: .infinity,
                    maxHeight: .infinity
                )

                startInteraction
            }
        }
        .foregroundStyle(Color.appWhite)
        .preferredColorScheme(.dark)
        .onAppear {

            isStarting = false
            updateAnimation()
        }
        .onChange(of: reduceMotion) {

            updateAnimation()
        }
        .onDisappear {

            stopAnimation()
        }
    }

    // MARK: - Brand Section

    private func brandSection(
        unit: CGFloat
    ) -> some View {

        VStack(spacing: 18) {

            brandLogo(unit: unit)

            titleView(unit: unit)

            brandDivider
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Brand Logo

    private func brandLogo(
        unit: CGFloat
    ) -> some View {

        BrandLogoShape()
            .fill(brandGradient)
            .frame(
                width: min(unit * 0.48, 240),
                height: min(unit * 0.48, 240)
            )
            .accessibilityHidden(true)
    }

    // MARK: - Title

    private func titleView(
        unit: CGFloat
    ) -> some View {

        VStack(spacing: -4) {

            Text("SPEEDLINE")
                .foregroundStyle(Color.appWhite)

            Text("STRIKERS")
                .foregroundStyle(brandGradient)
        }
        .font(
            .system(
                size: min(unit * 0.115, 64),
                weight: .black
            )
        )
        .italic()
        .tracking(-1.5)
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .multilineTextAlignment(.center)
        .accessibilityLabel("Speedline Strikers")
    }

    // MARK: - Brand Divider

    private var brandDivider: some View {

        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        Color.appBlue.opacity(0),
                        Color.appBlue,
                        Color.appBlue.opacity(0),
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(width: 160, height: 1)
            .accessibilityHidden(true)
    }

    // MARK: - Start Prompt

    private var startPrompt: some View {

        VStack(spacing: 14) {

            Text("PRESS TO START")
                .font(
                    .system(
                        size: 15,
                        weight: .bold
                    )
                )
                .tracking(5)
                .foregroundStyle(Color.appWhite)

            Image(systemName: "chevron.down")
                .font(
                    .system(
                        size: 12,
                        weight: .bold
                    )
                )
                .foregroundStyle(Color.appBlue)
                .offset(
                    y: animate && !reduceMotion ? 5 : 0
                )
        }
        .opacity(
            animate && !reduceMotion ? 0.45 : 1
        )
        .accessibilityHidden(true)
    }

    // MARK: - Start Interaction

    private var startInteraction: some View {

        Button {

            startGame()

        } label: {

            Color.clear
                .contentShape(Rectangle())
                .frame(
                    maxWidth: .infinity,
                    maxHeight: .infinity
                )
        }
        .buttonStyle(.plain)
        .disabled(isStarting)
        .accessibilityLabel("Press to start")
        .accessibilityHint("Opens the main menu")
    }

    // MARK: - Start Action

    private func startGame() {

        guard !isStarting else {
            return
        }

        isStarting = true

        stopAnimation()

        onStart()
    }

    // MARK: - Animation

    private func updateAnimation() {

        stopAnimation()

        guard !reduceMotion else {
            return
        }

        withAnimation(
            .easeInOut(duration: 1.2)
                .repeatForever(autoreverses: true)
        ) {

            animate = true
        }
    }

    private func stopAnimation() {

        withAnimation(nil) {

            animate = false
        }
    }
}

// MARK: - Preview

#Preview {

    StartView {}
}
