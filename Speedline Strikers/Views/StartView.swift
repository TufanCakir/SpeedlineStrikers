//
//  StartView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct StartView: View {

    let onStart: () -> Void

    // MARK: - Environment

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    @Environment(\.scenePhase)
    private var scenePhase

    // MARK: - State

    @State private var isStarting = false
    @State private var isVisible = false

    // MARK: - Appearance

    private var brandGradient: LinearGradient {
        LinearGradient(
            colors: Color.appGradientColors,
            startPoint: .bottomLeading,
            endPoint: .topTrailing
        )
    }

    private var shouldAnimate: Bool {
        isVisible
            && !reduceMotion
            && !isStarting
            && scenePhase == .active
    }

    // MARK: - Body

    var body: some View {
        GeometryReader { geometry in
            let unit = min(
                geometry.size.width,
                geometry.size.height
            )

            Button(action: startGame) {
                VStack(spacing: 0) {
                    Spacer(minLength: 16)

                    brandSection(unit: unit)

                    Spacer(minLength: 16)

                    startPrompt

                    Spacer(minLength: 16)

                    GameFooter()
                }
                .padding(24)
                .frame(
                    maxWidth: .infinity,
                    maxHeight: .infinity
                )
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(isStarting)
            .accessibilityLabel("Speedline Strikers")
            .accessibilityHint("Opens the main menu")
        }
        .background(Color.black.ignoresSafeArea())
        .foregroundStyle(Color.appWhite)
        .preferredColorScheme(.dark)
        .onAppear {
            isStarting = false
            isVisible = true
        }
        .onDisappear {
            isVisible = false
        }
    }

    // MARK: - Brand Section

    private func brandSection(
        unit: CGFloat
    ) -> some View {
        VStack(spacing: 16) {
            brandLogo(unit: unit)

            titleView(unit: unit)

            brandDivider
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Brand Logo

    private func brandLogo(
        unit: CGFloat
    ) -> some View {
        BrandLogoShape()
            .fill(brandGradient)
            .aspectRatio(1, contentMode: .fit)
            .frame(width: min(unit * 0.48, 240))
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
        VStack(spacing: 12) {
            Text("PRESS TO START")
                .font(.subheadline.weight(.heavy))
                .tracking(5)
                .foregroundStyle(Color.appWhite)
                .multilineTextAlignment(.center)

            Image(systemName: "chevron.down")
                .font(.caption.weight(.heavy))
                .foregroundStyle(Color.appBlue)
        }
        .phaseAnimator(
            shouldAnimate ? [false, true] : [false]
        ) { content, phase in
            content
                .opacity(phase ? 0.1 : 1.0)
        } animation: { _ in
            .easeInOut(duration: 1.2)
        }
        .id(shouldAnimate)
        .accessibilityHidden(true)
    }

    // MARK: - Start Action

    private func startGame() {
        guard !isStarting else { return }

        isStarting = true

        onStart()
    }
}

// MARK: - Preview

#Preview {
    StartView {}
}
