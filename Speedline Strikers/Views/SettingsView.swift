//
//  SettingsView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct SettingsView: View {

    var onBack: (() -> Void)? = nil

    @ObservedObject private var settings = GameSettings.shared

    @State private var showAbout = false
    @State private var showResetConfirmation = false
    @State private var resetError: String?

    // MARK: - Appearance

    private var brandGradient: LinearGradient {
        LinearGradient(
            colors: Color.appGradientColors,
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    // MARK: - App Information

    private var appVersion: String {
        Bundle.main.object(
            forInfoDictionaryKey: "CFBundleShortVersionString"
        ) as? String ?? "1.0"
    }

    private var buildNumber: String {
        Bundle.main.object(
            forInfoDictionaryKey: "CFBundleVersion"
        ) as? String ?? "1"
    }

    private var appInformation: [(String, String)] {
        [
            ("Developer", "Tufan Cakir"),
            ("Version", appVersion),
            ("Build", buildNumber),
            ("Game Engine", "SpriteKit"),
            ("Interface", "SwiftUI"),
            ("Audio Engine", "AVFoundation"),
            ("Language", "Swift"),
        ]
    }

    // MARK: - Body

    var body: some View {

        VStack(spacing: 12) {

            GameHeader(
                title: "SETTINGS",
                showCredits: true,
                onBack: onBack
            )

            ScrollView {

                VStack(spacing: 16) {

                    ForEach(settings.categories) { category in

                        SettingsSection(category: category)
                    }

                    sectionDivider

                    aboutSection

                    sectionDivider

                    resetSection
                }
            }
            .scrollIndicators(.hidden)

            GameFooter()
        }
        .foregroundStyle(Color.appWhite)
        .background(Color.black.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .tint(.appBlue)
        .alert(
            "Reset All Game Data?",
            isPresented: $showResetConfirmation
        ) {

            Button("Cancel", role: .cancel) {}

            Button("Reset", role: .destructive) {
                resetGameData()
            }

        } message: {

            Text(
                "This permanently deletes your credits, owned hypercars, selected car, race records and settings."
            )
        }
        .alert(
            "Reset failed",
            isPresented: Binding(
                get: { resetError != nil },
                set: { if !$0 { resetError = nil } }
            )
        ) {

            Button("OK", role: .cancel) {
                resetError = nil
            }

        } message: {

            Text(resetError ?? "")
        }
    }

    // MARK: - About Section

    private var aboutSection: some View {

        VStack(alignment: .leading, spacing: 8) {

            sectionTitle("INFORMATION")

            Button {

                showAbout.toggle()

            } label: {

                HStack(spacing: 12) {

                    BrandLogoShape()
                        .fill(brandGradient)
                        .frame(width: 36, height: 36)
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 4) {

                        Text("SPEEDLINE STRIKERS")
                            .font(.headline.weight(.black))
                            .italic()
                            .foregroundStyle(Color.appWhite)

                        Text("Version \(appVersion)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Image(systemName: "info.circle")
                        .font(.title3)
                        .foregroundStyle(Color.appBlue)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint("Show application information")
            .popover(isPresented: $showAbout) {

                aboutDetails
                    .presentationCompactAdaptation(.popover)
                    .preferredColorScheme(.dark)
            }
        }
    }

    // MARK: - About Popover

    private var aboutDetails: some View {

        VStack(spacing: 16) {

            brandSection

            Divider()

            VStack(spacing: 10) {

                ForEach(appInformation.indices, id: \.self) { index in

                    informationRow(
                        appInformation[index].0,
                        value: appInformation[index].1
                    )
                }
            }

            Divider()

            Text("DESIGNED & DEVELOPED BY TUFAN CAKIR")
                .font(.caption2.weight(.medium))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(20)
        .frame(width: 280)
    }

    // MARK: - Brand

    private var brandSection: some View {

        VStack(spacing: 8) {

            BrandLogoShape()
                .fill(brandGradient)
                .frame(width: 48, height: 48)
                .accessibilityHidden(true)

            Text("SPEEDLINE STRIKERS")
                .font(.system(size: 19, weight: .black))
                .italic()
                .foregroundStyle(brandGradient)

            Text("NATIVE ARCADE RACING")
                .font(.caption2.bold())
                .tracking(2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Information Row

    private func informationRow(
        _ title: String,
        value: String
    ) -> some View {

        HStack {

            Text(title)
                .foregroundStyle(.secondary)

            Spacer()

            Text(value)
                .fontWeight(.semibold)
                .foregroundStyle(Color.appWhite)
                .multilineTextAlignment(.trailing)
        }
        .font(.caption)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Reset Section

    private var resetSection: some View {

        VStack(alignment: .leading, spacing: 8) {

            sectionTitle("GAME DATA")

            Button(role: .destructive) {

                showResetConfirmation = true

            } label: {

                HStack(spacing: 12) {

                    Image(systemName: "arrow.counterclockwise")
                        .font(.title3.weight(.semibold))
                        .frame(width: 36)

                    VStack(alignment: .leading, spacing: 4) {

                        Text("RESET ALL DATA")
                            .font(.subheadline.weight(.heavy))
                            .italic()

                        Text("Delete progress and restore defaults")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.caption.bold())
                }
                .foregroundStyle(.red)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Reset Action

    private func resetGameData() {

        do {
            try settings.resetAllData()
        } catch {
            resetError = error.localizedDescription
        }
    }

    // MARK: - Section Title

    private func sectionTitle(_ title: String) -> some View {

        Text(title)
            .font(.caption2.weight(.heavy))
            .tracking(3)
            .foregroundStyle(brandGradient)
    }

    // MARK: - Section Divider

    private var sectionDivider: some View {

        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        Color.appBlue,
                        Color.white.opacity(0.15),
                        Color.clear,
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: 1)
    }
}

// MARK: - Preview

#Preview("Settings") {

    SettingsView {
        print("Back")
    }
    .preferredColorScheme(.dark)
}
