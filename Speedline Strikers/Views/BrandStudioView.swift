//
//  BrandStudioView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct BrandStudioView: View {

    var onBack: (() -> Void)? = nil

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    // MARK: - Configuration

    @State private var selectedBackgroundID = "speedline_strikers"
    @State private var selectedPresetID = "app_icon"
    @State private var selectedColor: LogoColor = .white

    @State private var rotation: Double = 0
    @State private var zoom: CGFloat = 0.65
    @State private var showTitle = false

    // MARK: - Presentation

    @State private var showBackgroundSelector = false
    @State private var showColorSelector = false
    @State private var showFormatSelector = false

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
                return [.appBlue, .appBlue]

            case .gradient:
                return Color.appGradientColors
            }
        }

        var gradient: LinearGradient {

            LinearGradient(
                colors: colors,
                startPoint: .bottomLeading,
                endPoint: .topTrailing
            )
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

    private var canExport: Bool {

        !isExporting && !isInvalidAppIcon
    }

    // MARK: - Appearance

    private var brandGradient: LinearGradient {

        LinearGradient(
            colors: Color.appGradientColors,
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    // MARK: - Body

    var body: some View {

        VStack(spacing: 12) {

            GameHeader(
                title: "BRAND STUDIO",
                showCredits: false,
                showEventCurrency: false,
                onBack: onBack
            )

            ScrollView {

                VStack(spacing: 16) {

                    previewSection

                    sectionDivider

                    configurationSection

                    sectionDivider

                    transformSection
                }
            }
            .scrollIndicators(.hidden)
            .disabled(isExporting)

            sectionDivider

            exportSection

            GameFooter()
        }
        .foregroundStyle(Color.appWhite)
        .background(Color.black.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .tint(.appBlue)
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

        VStack(spacing: 8) {

            HStack {

                sectionTitle("PREVIEW")

                Spacer()

                Text(selectedPreset.name.uppercased())
                    .font(.caption2.weight(.heavy))
                    .foregroundStyle(.secondary)
            }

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
                .clipped()
                .overlay {

                    Rectangle()
                        .strokeBorder(
                            .white.opacity(0.15),
                            lineWidth: 1
                        )
                }
                .frame(maxWidth: 420)

            HStack {

                Text(selectedPreset.resolution)

                Spacer()

                Text(
                    selectedBackground.type == .transparent
                        ? "PNG · ALPHA"
                        : "PNG"
                )
            }
            .font(.caption2.monospaced())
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

                    let color: Color =
                        (row + column).isMultiple(of: 2)
                        ? .gray.opacity(0.25)
                        : .gray.opacity(0.45)

                    context.fill(
                        Path(rect),
                        with: .color(color)
                    )
                }
            }
        }
        .accessibilityHidden(true)
    }

    // MARK: - Configuration

    private var configurationSection: some View {

        VStack(spacing: 0) {

            backgroundSection

            Divider()

            colorSection

            Divider()

            formatSection

            Divider()

            overlaySection
        }
    }

    // MARK: - Selection Row

    private func selectionRow(
        title: String,
        value: String,
        icon: String
    ) -> some View {

        HStack(spacing: 12) {

            Image(systemName: icon)
                .font(.body.weight(.medium))
                .foregroundStyle(Color.appBlue)
                .frame(width: 24)

            Text(title)
                .font(.caption.weight(.heavy))

            Spacer(minLength: 8)

            Text(value)
                .font(.caption.weight(.medium))
                .foregroundStyle(Color.appBlue)
                .lineLimit(1)

            Image(systemName: "chevron.down")
                .font(.caption2.bold())
                .foregroundStyle(.secondary)
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }

    // MARK: - Background

    private var backgroundSection: some View {

        Button {

            showBackgroundSelector = true

        } label: {

            selectionRow(
                title: "BACKGROUND",
                value: selectedBackground.name,
                icon: "photo"
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Background")
        .accessibilityValue(selectedBackground.name)
        .popover(isPresented: $showBackgroundSelector) {

            backgroundSelector
                .presentationCompactAdaptation(.popover)
                .preferredColorScheme(.dark)
        }
    }

    private var backgroundSelector: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("SELECT BACKGROUND")
                .padding(.horizontal)
                .padding(.top)

            ScrollView {

                LazyVGrid(
                    columns: [
                        GridItem(.adaptive(minimum: 72))
                    ],
                    spacing: 12
                ) {

                    ForEach(StudioBackground.catalog) { item in

                        backgroundOption(item)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .scrollIndicators(.hidden)
        }
        .frame(width: 280, height: 320)
    }

    private func backgroundOption(
        _ item: StudioBackground
    ) -> some View {

        let isSelected = selectedBackgroundID == item.id

        return Button {

            selectedBackgroundID = item.id
            showBackgroundSelector = false

        } label: {

            VStack(spacing: 6) {

                Color.clear
                    .aspectRatio(1, contentMode: .fit)
                    .overlay {

                        ZStack {

                            if item.type == .transparent {
                                checkerboard
                            }

                            StudioBackgroundView(
                                background: item
                            )
                        }
                    }
                    .clipped()
                    .overlay {

                        Rectangle()
                            .strokeBorder(
                                isSelected
                                    ? Color.appBlue
                                    : .white.opacity(0.15),
                                lineWidth: isSelected ? 2 : 1
                            )
                    }

                Text(item.name)
                    .font(.caption2)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(
            isSelected ? .isSelected : []
        )
    }

    // MARK: - Logo Color

    private var colorSection: some View {

        Button {

            showColorSelector = true

        } label: {

            selectionRow(
                title: "LOGO COLOR",
                value: selectedColor.title,
                icon: "paintpalette"
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Logo color")
        .accessibilityValue(selectedColor.title)
        .popover(isPresented: $showColorSelector) {

            colorSelector
                .presentationCompactAdaptation(.popover)
                .preferredColorScheme(.dark)
        }
    }

    private var colorSelector: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("LOGO COLOR")

            ForEach(LogoColor.allCases) { color in

                Button {

                    selectedColor = color
                    showColorSelector = false

                } label: {

                    HStack(spacing: 12) {

                        BrandLogoShape()
                            .fill(color.gradient)
                            .frame(width: 26, height: 26)
                            .padding(6)
                            .background(
                                color == .black
                                    ? Color.white
                                    : Color.gray.opacity(0.15),
                                in: RoundedRectangle(
                                    cornerRadius: 6
                                )
                            )

                        Text(color.title)
                            .font(.subheadline.weight(.medium))

                        Spacer()

                        if selectedColor == color {

                            Image(systemName: "checkmark")
                                .fontWeight(.bold)
                                .foregroundStyle(Color.appBlue)
                        }
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(
                    selectedColor == color
                        ? .isSelected
                        : []
                )
            }
        }
        .padding(16)
        .frame(width: 240)
    }

    // MARK: - Export Format

    private var formatSection: some View {

        Button {

            showFormatSelector = true

        } label: {

            selectionRow(
                title: "EXPORT FORMAT",
                value: selectedPreset.name,
                icon: "aspectratio"
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Export format")
        .accessibilityValue(selectedPreset.name)
        .popover(isPresented: $showFormatSelector) {

            formatSelector
                .presentationCompactAdaptation(.popover)
                .preferredColorScheme(.dark)
        }
    }

    private var formatSelector: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("EXPORT FORMAT")
                .padding(.horizontal)
                .padding(.top)

            List {

                ForEach(StudioExportPreset.catalog) { preset in

                    Button {

                        selectedPresetID = preset.id
                        showFormatSelector = false

                    } label: {

                        HStack(spacing: 12) {

                            Rectangle()
                                .strokeBorder(
                                    Color.appBlue,
                                    lineWidth: 1.5
                                )
                                .aspectRatio(
                                    preset.aspectRatio,
                                    contentMode: .fit
                                )
                                .frame(width: 28, height: 28)

                            VStack(
                                alignment: .leading,
                                spacing: 4
                            ) {

                                Text(preset.name)
                                    .font(.subheadline.weight(.heavy))

                                Text(preset.resolution)
                                    .font(.caption2.monospaced())
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            if selectedPresetID == preset.id {

                                Image(systemName: "checkmark")
                                    .foregroundStyle(Color.appBlue)
                            }
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(
                        selectedPresetID == preset.id
                            ? .isSelected
                            : []
                    )
                }
            }
            .listStyle(.plain)
        }
        .frame(width: 280, height: 320)
    }

    // MARK: - Overlay

    private var overlaySection: some View {

        Toggle(isOn: $showTitle) {

            HStack(spacing: 12) {

                Image(systemName: "textformat")
                    .foregroundStyle(Color.appBlue)
                    .frame(width: 24)

                Text("SHOW GAME TITLE")
                    .font(.caption.weight(.heavy))
            }
        }
        .frame(minHeight: 44)
    }

    // MARK: - Transform

    private var transformSection: some View {

        VStack(alignment: .leading, spacing: 12) {

            HStack {

                sectionTitle("TRANSFORM")

                Spacer()

                Button {

                    resetTransform()

                } label: {

                    Label(
                        "RESET",
                        systemImage: "arrow.counterclockwise"
                    )
                    .font(.caption2.weight(.heavy))
                }
                .buttonStyle(.plain)
                .foregroundStyle(Color.appBlue)
                .frame(minHeight: 44)
            }

            HStack {

                Text("Rotation")
                    .font(.subheadline)

                Spacer()

                Text("\(Int(rotation))°")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(Color.appBlue)
            }

            Slider(
                value: $rotation,
                in: -180...180,
                step: 1
            )
            .accessibilityLabel("Logo rotation")
            .accessibilityValue("\(Int(rotation)) degrees")

            ControlGroup {

                rotationButton(-180)
                rotationButton(-90)
                rotationButton(0)
                rotationButton(90)
                rotationButton(180)
            }
            .controlSize(.small)

            HStack {

                Text("Zoom")
                    .font(.subheadline)

                Spacer()

                Text("\(Int(zoom * 100))%")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(Color.appBlue)
            }

            Slider(
                value: $zoom,
                in: 0.2...1.2,
                step: 0.01
            )
            .accessibilityLabel("Logo zoom")
            .accessibilityValue("\(Int(zoom * 100)) percent")
        }
    }

    private func rotationButton(
        _ value: Double
    ) -> some View {

        Button("\(Int(value))°") {

            withAnimation(
                reduceMotion
                    ? nil
                    : .easeInOut(duration: 0.2)
            ) {

                rotation = value
            }
        }
        .font(.caption2.monospacedDigit())
    }

    private func resetTransform() {

        withAnimation(
            reduceMotion
                ? nil
                : .easeInOut(duration: 0.2)
        ) {

            rotation = 0
            zoom = 0.65
        }
    }

    // MARK: - Export

    private var exportSection: some View {

        VStack(spacing: 8) {

            if isInvalidAppIcon {

                Label(
                    "App icons require an opaque background.",
                    systemImage: "exclamationmark.triangle"
                )
                .font(.caption)
                .foregroundStyle(.orange)
            }

            Button {

                exportToPhotos()

            } label: {

                HStack(spacing: 10) {

                    if isExporting {

                        ProgressView()
                            .tint(.white)

                    } else {

                        GameIconView(
                            id: "studio_export",
                            gradientColors: [.white]
                        )
                        .frame(width: 22, height: 22)
                    }

                    Text(
                        isExporting
                            ? "EXPORTING..."
                            : "SAVE PNG"
                    )
                    .font(.headline.weight(.black))
                    .italic()
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .disabled(!canExport)
            .accessibilityLabel("Save PNG to Photos")

            Text("PNG · \(selectedPreset.resolution)")
                .font(.caption2.monospaced())
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Export Action

    private func exportToPhotos() {

        guard canExport else {
            return
        }

        let exportCanvas = canvas
        let exportPreset = selectedPreset

        isExporting = true

        Task { @MainActor in

            defer {

                isExporting = false
                showAlert = true
            }

            do {

                let data = try StudioExportManager.render(
                    content: exportCanvas,
                    preset: exportPreset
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
            .font(.caption2.weight(.heavy))
            .tracking(3)
            .foregroundStyle(brandGradient)
            .accessibilityAddTraits(.isHeader)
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

#Preview("Brand Studio") {

    BrandStudioView {

        print("Back")
    }
    .preferredColorScheme(.dark)
}
