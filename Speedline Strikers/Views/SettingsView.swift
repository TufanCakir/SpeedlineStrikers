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

    @State private var showResetConfirmation = false
    @State private var resetError: String?

    // MARK: - Appearance

    private var brandGradient: LinearGradient {

        LinearGradient(
            colors: Color.appGradientColors,
            startPoint: .bottomLeading,
            endPoint: .topTrailing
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

    // MARK: - Body

    var body: some View {

        VStack(spacing: 20) {

            GameHeader(
                title: "SETTINGS",
                showCredits: true,
                onBack: onBack
            )

            ScrollView {

                VStack(spacing: 24) {

                    ForEach(settings.categories) { category in

                        SettingsSection(
                            category: category
                        )
                    }

                    aboutSection

                    resetSection
                }
                .padding(.bottom, 8)
            }
            .scrollIndicators(.hidden)

            GameFooter()
        }
        .padding(24)
        .foregroundStyle(Color.appWhite)
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .background {

            Color.black
                .ignoresSafeArea()
        }
        .preferredColorScheme(.dark)
        .alert(
            "Reset failed",
            isPresented: Binding(
                get: { resetError != nil },
                set: { if !$0 { resetError = nil } }
            )
        ) {
            Button("OK", role: .cancel) { resetError = nil }
        } message: {
            Text(resetError ?? "")
        }
        .alert(
            "Reset All Game Data?",
            isPresented: $showResetConfirmation
        ) {

            Button("Cancel", role: .cancel) {}

            Button("Reset", role: .destructive) {

                do {
                    try settings.resetAllData()
                } catch {
                    resetError = error.localizedDescription
                }
            }

        } message: {

            Text(
                "This permanently deletes your credits, owned hypercars, selected car, race records and settings."
            )
        }
    }

    // MARK: - About

    private var aboutSection: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("ABOUT")

            VStack(spacing: 20) {

                brandSection

                Divider()

                informationRow(
                    "Developer",
                    value: "Tufan Cakir"
                )

                Divider()

                informationRow(
                    "Version",
                    value: appVersion
                )

                Divider()

                informationRow(
                    "Build",
                    value: buildNumber
                )

                Divider()

                informationRow(
                    "Game Engine",
                    value: "SpriteKit"
                )

                Divider()

                informationRow(
                    "Interface",
                    value: "SwiftUI"
                )

                Divider()

                informationRow(
                    "Audio Engine",
                    value: "AVFoundation"
                )

                Divider()

                informationRow(
                    "Programming Language",
                    value: "Swift"
                )
            }
            .padding(20)
            .background {

                RoundedRectangle(cornerRadius: 12)
                    .fill(.white.opacity(0.06))
            }
            .overlay {

                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(
                        .white.opacity(0.08),
                        lineWidth: 1
                    )
            }
        }
    }

    // MARK: - Brand

    private var brandSection: some View {

        VStack(spacing: 16) {

            BrandLogoShape()
                .fill(brandGradient)
                .frame(width: 100, height: 100)
                .accessibilityHidden(true)

            VStack(spacing: 2) {

                Text("SPEEDLINE")
                    .foregroundStyle(Color.appWhite)

                Text("STRIKERS")
                    .foregroundStyle(brandGradient)
            }
            .font(
                .system(
                    size: 26,
                    weight: .black
                )
            )
            .italic()

            Text("NATIVE ARCADE RACING")
                .font(.caption2.bold())
                .tracking(3)
                .foregroundStyle(.secondary)

            Text("DESIGNED & DEVELOPED BY TUFAN CAKIR")
                .font(.system(size: 9, weight: .medium))
                .tracking(1)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
    }

    // MARK: - Information Row

    private func informationRow(
        _ title: String,
        value: String
    ) -> some View {

        HStack(spacing: 12) {

            Text(title)
                .foregroundStyle(Color.appWhite)

            Spacer()

            Text(value)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
    }

    // MARK: - Reset Section

    private var resetSection: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("RESET")

            Button {

                showResetConfirmation = true

            } label: {

                HStack(spacing: 14) {

                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 20, weight: .semibold))

                    VStack(alignment: .leading, spacing: 5) {

                        Text("RESET ALL DATA")
                            .font(.caption.bold())
                            .tracking(1)

                        Text("Delete progress and restore defaults")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.caption.bold())
                }
                .foregroundStyle(.red)
                .padding(18)
                .frame(maxWidth: .infinity)
                .background(

                    .red.opacity(0.08),

                    in: RoundedRectangle(
                        cornerRadius: 12
                    )
                )
                .overlay {

                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(
                            .red.opacity(0.15),
                            lineWidth: 1
                        )
                }
            }
            .buttonStyle(.plain)

            Text(
                "Credits, vehicles, records and settings will be deleted."
            )
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
    }

    // MARK: - Section Title

    private func sectionTitle(
        _ title: String
    ) -> some View {

        Text(title)
            .font(.caption.bold())
            .tracking(3)
            .foregroundStyle(brandGradient)
    }
}

// MARK: - Preview

#Preview {

    SettingsView {}
}
