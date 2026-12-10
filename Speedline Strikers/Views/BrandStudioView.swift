//
//  BrandStudioView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct BrandStudioView: View {

    var onBack: (() -> Void)? = nil

    @State private var selectedBackgroundID =
        "speedline_strikers"

    @State private var selectedPresetID = "app_icon"

    @State private var selectedColor: LogoColor = .white

    @State private var rotation: Double = 0

    @State private var zoom: CGFloat = 0.65

    @State private var showTitle = false

    @State private var isExporting = false

    @State private var showAlert = false

    @State private var alertMessage = ""

    // MARK: - Logo Colors

    private enum LogoColor: String, CaseIterable, Identifiable {

        case white
        case black
        case blue
        case gradient

        var id: String { rawValue }

        var title: String {
            rawValue.capitalized
        }

        var colors: [Color] {

            switch self {

            case .white:
                return [.white, .white]

            case .black:
                return [.black, .black]

            case .blue:
                return [
                    Color.appBlue,
                    Color.appBlue,
                ]

            case .gradient:
                return Color.appGradientColors
            }
        }
    }

    // MARK: - Selected Data

    private var selectedBackground: StudioBackground {

        StudioBackground.catalog.first {
            $0.id == selectedBackgroundID
        } ?? StudioBackground.catalog[0]
    }

    private var selectedPreset: StudioExportPreset {

        StudioExportPreset.catalog.first {
            $0.id == selectedPresetID
        } ?? StudioExportPreset.catalog[0]
    }

    private var isInvalidAppIcon: Bool {

        selectedPreset.id == "app_icon"
            && selectedBackground.type == .transparent
    }

    // MARK: - Body

    var body: some View {

        VStack(spacing: 20) {

            GameHeader(
                title: "BRAND STUDIO",
                onBack: onBack
            )

            ScrollView {

                VStack(spacing: 14) {

                    previewSection

                    backgroundSection

                    colorSection

                    transformSection

                    formatSection

                    overlaySection

                    exportSection
                }
            }
            .scrollIndicators(.hidden)

            GameFooter()
        }
        .padding(16)
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .background(Color.black)
        .preferredColorScheme(.dark)
        .alert(
            "BRAND STUDIO",
            isPresented: $showAlert
        ) {

            Button("OK", role: .cancel) {}

        } message: {

            Text(alertMessage)
        }
    }

    // MARK: - Canvas

    private var canvas: some View {

        BrandStudioCanvasView(
            background: selectedBackground,
            colors: selectedColor.colors,
            rotation: rotation,
            zoom: zoom,
            showTitle: showTitle
        )
    }

    // MARK: - Preview

    private var previewSection: some View {

        VStack(spacing: 10) {

            Color.clear
                .aspectRatio(
                    selectedPreset.aspectRatio,
                    contentMode: .fit
                )
                .overlay {

                    ZStack {

                        if selectedBackground.type == .transparent {

                            checkerboard
                        }

                        canvas
                    }
                }
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )
                .overlay {

                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(
                            Color.white.opacity(0.15),
                            lineWidth: 1
                        )
                }

            HStack {

                Text(selectedPreset.resolution)

                Spacer()

                Text("PNG")
            }
            .font(.caption.monospaced())
            .foregroundStyle(.secondary)
        }
    }

    // MARK: - Checkerboard

    private var checkerboard: some View {

        Canvas { context, size in

            let tile: CGFloat = 14

            let columns = Int(
                ceil(size.width / tile)
            )

            let rows = Int(
                ceil(size.height / tile)
            )

            for row in 0..<rows {

                for column in 0..<columns {

                    let rect = CGRect(
                        x: CGFloat(column) * tile,
                        y: CGFloat(row) * tile,
                        width: tile,
                        height: tile
                    )

                    context.fill(
                        Path(rect),
                        with: .color(
                            (row + column).isMultiple(of: 2)
                                ? Color.gray.opacity(0.25)
                                : Color.gray.opacity(0.45)
                        )
                    )
                }
            }
        }
    }

    // MARK: - Background

    private var backgroundSection: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("BACKGROUND")

            ScrollView(.horizontal) {

                HStack(spacing: 12) {

                    ForEach(StudioBackground.catalog) { item in

                        Button {

                            selectedBackgroundID = item.id

                        } label: {

                            VStack(spacing: 6) {

                                ZStack {

                                    if item.type == .transparent {

                                        checkerboard
                                    }

                                    StudioBackgroundView(
                                        background: item
                                    )
                                }
                                .frame(width: 65, height: 65)
                                .clipShape(
                                    RoundedRectangle(
                                        cornerRadius: 8
                                    )
                                )
                                .overlay {

                                    RoundedRectangle(
                                        cornerRadius: 8
                                    )
                                    .strokeBorder(
                                        selectedBackgroundID == item.id
                                            ? Color.appBlue
                                            : Color.white.opacity(0.15),
                                        lineWidth: 2
                                    )
                                }

                                Text(item.name)
                                    .font(.caption2)
                                    .lineLimit(1)
                            }
                            .frame(width: 80)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
    }

    // MARK: - Color

    private var colorSection: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("LOGO COLOR")

            HStack(spacing: 8) {

                ForEach(LogoColor.allCases) { color in

                    Button {

                        selectedColor = color

                    } label: {

                        VStack(spacing: 8) {

                            BrandLogoShape()
                                .fill(
                                    LinearGradient(
                                        colors: color.colors,
                                        startPoint: .bottomLeading,
                                        endPoint: .topTrailing
                                    )
                                )
                                .frame(width: 36, height: 36)
                                .padding(8)
                                .background(
                                    color == .black
                                        ? Color.white
                                        : Color.gray.opacity(0.15)
                                )
                                .clipShape(
                                    RoundedRectangle(
                                        cornerRadius: 8
                                    )
                                )

                            Text(color.title)
                                .font(.caption2.bold())
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            Color.white.opacity(0.06)
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: 10)
                        )
                        .overlay {

                            RoundedRectangle(cornerRadius: 10)
                                .strokeBorder(
                                    selectedColor == color
                                        ? Color.appBlue
                                        : Color.clear,
                                    lineWidth: 2
                                )
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Transform

    private var transformSection: some View {

        VStack(alignment: .leading, spacing: 16) {

            sectionTitle("TRANSFORM")

            HStack {

                Text("Rotation")

                Spacer()

                Text("\(Int(rotation))°")
                    .monospacedDigit()
            }

            Slider(
                value: $rotation,
                in: -180...180,
                step: 1
            )
            .tint(Color.appBlue)

            HStack {

                Text("Zoom")

                Spacer()

                Text("\(Int(zoom * 100))%")
                    .monospacedDigit()
            }

            Slider(
                value: $zoom,
                in: 0.2...1.2,
                step: 0.01
            )
            .tint(Color.appBlue)

            Button("RESET TRANSFORM") {

                rotation = 0
                zoom = 0.65
            }
            .font(.caption.bold())
            .foregroundStyle(Color.appBlue)
        }
        .padding(16)
        .background(
            Color.white.opacity(0.06),
            in: RoundedRectangle(cornerRadius: 12)
        )
    }

    // MARK: - Format

    private var formatSection: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("EXPORT FORMAT")

            LazyVGrid(
                columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                ],
                spacing: 10
            ) {

                ForEach(StudioExportPreset.catalog) { preset in

                    Button {

                        selectedPresetID = preset.id

                    } label: {

                        VStack(alignment: .leading, spacing: 6) {

                            Text(preset.name)
                                .font(.subheadline.bold())

                            Text(preset.resolution)
                                .font(.caption2.monospaced())
                                .foregroundStyle(.secondary)
                        }
                        .frame(
                            maxWidth: .infinity,
                            alignment: .leading
                        )
                        .padding(12)
                        .background(
                            Color.white.opacity(0.06)
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: 10)
                        )
                        .overlay {

                            RoundedRectangle(cornerRadius: 10)
                                .strokeBorder(
                                    selectedPresetID == preset.id
                                        ? Color.appBlue
                                        : Color.clear,
                                    lineWidth: 2
                                )
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Overlay

    private var overlaySection: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("OVERLAYS")

            Toggle(
                "Show Game Title",
                isOn: $showTitle
            )
            .tint(Color.appBlue)
            .padding(16)
            .background(
                Color.white.opacity(0.06),
                in: RoundedRectangle(cornerRadius: 12)
            )
        }
    }

    // MARK: - Export

    private var exportSection: some View {

        VStack(spacing: 12) {

            if isInvalidAppIcon {

                Text("App icons require an opaque background.")
                    .font(.caption)
                    .foregroundStyle(.orange)
            }

            Button {

                exportToPhotos()

            } label: {

                HStack(spacing: 12) {

                    if isExporting {

                        ProgressView()
                            .tint(.white)

                    } else {

                        GameIconView(id: "studio_export")
                            .frame(width: 24, height: 24)
                    }

                    Text(
                        isExporting
                            ? "EXPORTING..."
                            : "EXPORT TO PHOTOS"
                    )
                    .font(.headline)
                    .italic()
                }
                .frame(maxWidth: .infinity)
                .padding(18)
                .background(Color.appBlue)
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )
            }
            .buttonStyle(.plain)
            .disabled(
                isExporting || isInvalidAppIcon
            )
            .opacity(
                isExporting || isInvalidAppIcon
                    ? 0.5
                    : 1
            )

            Text("PNG • \(selectedPreset.resolution)")
                .font(.caption2.monospaced())
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Export Action

    private func exportToPhotos() {

        guard !isExporting,
            !isInvalidAppIcon
        else {
            return
        }

        isExporting = true

        Task { @MainActor in

            defer {

                isExporting = false
                showAlert = true
            }

            do {

                let data = try StudioExportManager.render(
                    content: canvas,
                    preset: selectedPreset
                )

                try await StudioExportManager.saveToPhotos(
                    data
                )

                alertMessage =
                    "Your logo has been saved to Photos."

            } catch {

                alertMessage = error.localizedDescription
            }
        }
    }

    // MARK: - Section Title

    private func sectionTitle(
        _ title: String
    ) -> some View {

        Text(title)
            .font(.caption.bold())
            .tracking(3)
            .foregroundStyle(
                LinearGradient(
                    colors: Color.appGradientColors,
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
    }
}

#Preview {

    BrandStudioView()
}
