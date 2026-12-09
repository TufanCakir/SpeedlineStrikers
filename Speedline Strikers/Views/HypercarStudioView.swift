//
//  HypercarStudioView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct HypercarStudioView: View {

    var onBack: (() -> Void)? = nil

    // MARK: - Storage

    @AppStorage(GameStorageKey.ownedCars)
    private var ownedCars = "striker"

    @AppStorage(GameStorageKey.selectedCar)
    private var equippedCar = "striker"

    // MARK: - Studio State

    @State private var showBrandStudio = false
    @State private var selectedCarID = "striker"
    @State private var selectedPresetID = "app_icon"
    @State private var selectedBackgroundID = "black"

    // MARK: - Transform

    @State private var rotation: Double = 0
    @State private var zoom: CGFloat = 1
    @State private var position: CGSize = .zero
    @State private var gesturesEnabled = true

    @GestureState private var gestureRotation: Angle = .zero
    @GestureState private var gestureZoom: CGFloat = 1
    @GestureState private var gesturePosition: CGSize = .zero

    // MARK: - Overlays

    @State private var showLogo = true
    @State private var showName = true
    @State private var showStats = false

    // MARK: - Export

    @State private var isExporting = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var shareURL: URL?

    // MARK: - Data

    private var availableCars: [Hypercar] {

        let ids = Set(
            ownedCars
                .split(separator: ",")
                .map(String.init)
        )

        return Hypercar.catalog.filter {

            ids.contains($0.id)
                || $0.id == "striker"
        }
    }

    private var selectedCar: Hypercar {

        availableCars.first {
            $0.id == selectedCarID
        } ?? availableCars.first ?? Hypercar.catalog[0]
    }

    private var preset: StudioExportPreset {

        StudioExportPreset.catalog.first {
            $0.id == selectedPresetID
        } ?? StudioExportPreset.catalog[0]
    }

    private var studioBackground: StudioBackground {

        StudioBackground.catalog.first {
            $0.id == selectedBackgroundID
        } ?? StudioBackground.catalog[0]
    }

    private var effectiveZoom: CGFloat {

        min(max(zoom * gestureZoom, 0.25), 3)
    }

    private var invalidAppIcon: Bool {

        preset.id == "app_icon"
            && studioBackground.type == .transparent
    }

    private var canExport: Bool {

        !isExporting && !invalidAppIcon
    }

    // MARK: - Export Configuration

    private struct ExportConfiguration: Equatable {

        let carID: String
        let presetID: String
        let backgroundID: String
        let rotation: Double
        let zoom: CGFloat
        let position: CGSize
        let showLogo: Bool
        let showName: Bool
        let showStats: Bool
    }

    private var exportConfiguration: ExportConfiguration {

        ExportConfiguration(
            carID: selectedCar.id,
            presetID: preset.id,
            backgroundID: studioBackground.id,
            rotation: rotation,
            zoom: zoom,
            position: position,
            showLogo: showLogo,
            showName: showName,
            showStats: showStats
        )
    }

    // MARK: - Body

    var body: some View {

        VStack(spacing: 16) {

            GameHeader(
                title: "STUDIO",
                onBack: onBack
            )

            studioNavigation

            ScrollView {

                VStack(spacing: 24) {

                    previewView

                    carSelection

                    transformControls

                    backgroundSelection

                    formatSelection

                    overlayControls

                    exportControls
                }
                .disabled(isExporting)
            }
            .scrollIndicators(.hidden)

            GameFooter()
        }
        .padding(24)
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .foregroundStyle(Color.appWhite)
        .background(Color.black)
        .preferredColorScheme(.dark)
        .onAppear {

            if availableCars.contains(
                where: { $0.id == equippedCar }
            ) {

                selectedCarID = equippedCar

            } else {

                selectedCarID =
                    availableCars.first?.id ?? "striker"
            }
        }
        .onChange(of: exportConfiguration) {

            shareURL = nil
        }
        .sheet(isPresented: $showBrandStudio) {

            BrandStudioView {

                showBrandStudio = false
            }
            .presentationDragIndicator(.visible)
            .preferredColorScheme(.dark)
        }
        .alert(
            "STUDIO",
            isPresented: $showAlert
        ) {

            Button("OK", role: .cancel) {}

        } message: {

            Text(alertMessage)
        }
    }

    // MARK: - Studio Navigation

    private var studioNavigation: some View {

        HStack(spacing: 10) {

            HStack(spacing: 10) {

                GameIconView(id: "garage")
                    .frame(width: 30, height: 30)

                Text("HYPERCAR")
                    .font(.caption.bold())
                    .italic()
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                Color.appBlue.opacity(0.20),
                in: RoundedRectangle(cornerRadius: 12)
            )
            .overlay {

                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(
                        Color.appBlue,
                        lineWidth: 1.5
                    )
            }

            Button {

                showBrandStudio = true

            } label: {

                HStack(spacing: 10) {

                    BrandLogoShape()
                        .fill(
                            LinearGradient(
                                colors: Color.appGradientColors,
                                startPoint: .bottomLeading,
                                endPoint: .topTrailing
                            )
                        )
                        .frame(width: 30, height: 30)

                    Text("BRAND")
                        .font(.caption.bold())
                        .italic()

                    Image(systemName: "chevron.right")
                        .font(.caption2.bold())
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    Color.white.opacity(0.06),
                    in: RoundedRectangle(cornerRadius: 12)
                )
            }
            .buttonStyle(.plain)
            .disabled(isExporting)
        }
    }

    // MARK: - Canvas

    private func canvas(
        rotation: Double,
        zoom: CGFloat,
        position: CGSize
    ) -> StudioCanvasView {

        StudioCanvasView(
            car: selectedCar,
            background: studioBackground,
            rotation: rotation,
            zoom: zoom,
            position: position,
            showLogo: showLogo,
            showName: showName,
            showStats: showStats
        )
    }

    // MARK: - Preview

    private var previewView: some View {

        VStack(spacing: 12) {

            HStack {

                sectionTitle("PREVIEW")

                Spacer()

                Button {

                    gesturesEnabled.toggle()

                } label: {

                    Image(
                        systemName: gesturesEnabled
                            ? "lock.open"
                            : "lock"
                    )
                    .font(.subheadline.bold())
                    .foregroundStyle(
                        gesturesEnabled
                            ? Color.appBlue
                            : Color.secondary
                    )
                    .frame(width: 36, height: 36)
                    .background(
                        Color.white.opacity(0.06),
                        in: RoundedRectangle(cornerRadius: 8)
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    gesturesEnabled
                        ? "Lock preview"
                        : "Unlock preview"
                )
            }

            Color.clear
                .aspectRatio(
                    preset.aspectRatio,
                    contentMode: .fit
                )
                .overlay {

                    GeometryReader { geometry in

                        previewCanvas(
                            size: geometry.size
                        )
                    }
                }
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )
                .overlay {

                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(
                            Color.white.opacity(0.15)
                        )
                        .allowsHitTesting(false)
                }

            HStack {

                Text(preset.resolution)

                Spacer()

                Text(
                    studioBackground.type == .transparent
                        ? "PNG • ALPHA"
                        : "PNG"
                )
            }
            .font(.caption2.monospaced())
            .foregroundStyle(.secondary)

            Text(
                gesturesEnabled
                    ? "Drag, pinch or rotate to customize."
                    : "Preview locked. Use sliders to customize."
            )
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
    }

    private func previewCanvas(
        size: CGSize
    ) -> some View {

        ZStack {

            if studioBackground.type == .transparent {

                checkerboard
            }

            canvas(
                rotation: rotation + gestureRotation.degrees,
                zoom: effectiveZoom,
                position: clampedPosition(
                    CGSize(
                        width: position.width
                            + gesturePosition.width
                            / max(size.width, 1),

                        height: position.height
                            + gesturePosition.height
                            / max(size.height, 1)
                    )
                )
            )
        }
        .contentShape(Rectangle())
        .gesture(
            dragGesture(size: size),
            including: gesturesEnabled ? .all : .none
        )
        .simultaneousGesture(
            rotationGesture,
            including: gesturesEnabled ? .all : .none
        )
        .simultaneousGesture(
            zoomGesture,
            including: gesturesEnabled ? .all : .none
        )
    }

    // MARK: - Checkerboard

    private var checkerboard: some View {

        Canvas { context, size in

            let tile: CGFloat = 14

            let rows = Int(ceil(size.height / tile))
            let columns = Int(ceil(size.width / tile))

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
                                ? Color(white: 0.25)
                                : Color(white: 0.4)
                        )
                    )
                }
            }
        }
    }

    // MARK: - Gestures

    private var rotationGesture: some Gesture {

        RotateGesture()
            .updating($gestureRotation) { value, state, _ in

                state = value.rotation
            }
            .onEnded { value in

                rotation = normalizedRotation(
                    rotation + value.rotation.degrees
                )
            }
    }

    private var zoomGesture: some Gesture {

        MagnifyGesture()
            .updating($gestureZoom) { value, state, _ in

                state = value.magnification
            }
            .onEnded { value in

                zoom = min(
                    max(zoom * value.magnification, 0.25),
                    3
                )
            }
    }

    private func dragGesture(
        size: CGSize
    ) -> some Gesture {

        DragGesture()
            .updating($gesturePosition) { value, state, _ in

                state = value.translation
            }
            .onEnded { value in

                position = clampedPosition(
                    CGSize(
                        width: position.width
                            + value.translation.width
                            / max(size.width, 1),

                        height: position.height
                            + value.translation.height
                            / max(size.height, 1)
                    )
                )
            }
    }

    private func clampedPosition(
        _ value: CGSize
    ) -> CGSize {

        CGSize(
            width: min(max(value.width, -0.45), 0.45),
            height: min(max(value.height, -0.45), 0.45)
        )
    }

    private func normalizedRotation(
        _ value: Double
    ) -> Double {

        let result = value.truncatingRemainder(
            dividingBy: 360
        )

        return result < 0 ? result + 360 : result
    }

    // MARK: - Car Selection

    private var carSelection: some View {

        VStack(alignment: .leading, spacing: 12) {

            HStack {

                sectionTitle("HYPERCAR")

                Spacer()

                Text("\(availableCars.count) OWNED")
                    .font(.caption2.monospaced())
                    .foregroundStyle(.secondary)
            }

            ScrollView(.horizontal) {

                HStack(spacing: 10) {

                    ForEach(availableCars) { car in

                        Button {

                            selectedCarID = car.id

                        } label: {

                            VStack(spacing: 10) {

                                HypercarPreview(car: car)
                                    .frame(
                                        width: 44,
                                        height: 74
                                    )

                                Text(car.name.uppercased())
                                    .font(.caption2.bold())
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)

                                Text(car.rarity.uppercased())
                                    .font(
                                        .system(
                                            size: 8,
                                            weight: .bold,
                                            design: .monospaced
                                        )
                                    )
                                    .foregroundStyle(car.color)
                            }
                            .frame(width: 108)
                            .padding(.vertical, 14)
                            .background {

                                selectionBackground(
                                    selected: selectedCar.id == car.id
                                )
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
    }

    // MARK: - Transform Controls

    private var transformControls: some View {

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
                in: 0...360,
                step: 1
            )
            .tint(Color.appBlue)

            HStack(spacing: 8) {

                ForEach([0, 90, 180, 270], id: \.self) { angle in

                    Button {

                        withAnimation(.easeInOut(duration: 0.2)) {

                            rotation = Double(angle)
                        }

                    } label: {

                        Text("\(angle)°")
                            .font(.caption.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background {

                                selectionBackground(
                                    selected: normalizedRotation(rotation)
                                        == Double(angle)
                                )
                            }
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack {

                Text("Zoom")

                Spacer()

                Text("\(Int(zoom * 100))%")
                    .monospacedDigit()
            }

            Slider(
                value: $zoom,
                in: 0.25...3,
                step: 0.01
            )
            .tint(Color.appBlue)

            HStack(spacing: 10) {

                Button {

                    withAnimation(.easeInOut(duration: 0.2)) {

                        position = .zero
                    }

                } label: {

                    controlLabel(
                        "CENTER",
                        icon: "scope"
                    )
                }
                .buttonStyle(.plain)

                Button {

                    resetTransform()

                } label: {

                    controlLabel(
                        "RESET",
                        icon: "arrow.counterclockwise"
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .font(.subheadline)
        .padding(16)
        .background {

            panelBackground
        }
    }

    private func resetTransform() {

        withAnimation(.easeInOut(duration: 0.2)) {

            rotation = 0
            zoom = 1
            position = .zero
        }
    }

    private func controlLabel(
        _ title: String,
        icon: String
    ) -> some View {

        HStack(spacing: 8) {

            Image(systemName: icon)

            Text(title)
        }
        .font(.caption.bold())
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(
            Color.white.opacity(0.06),
            in: RoundedRectangle(cornerRadius: 8)
        )
    }

    // MARK: - Background Selection

    private var backgroundSelection: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("BACKGROUND")

            ScrollView(.horizontal) {

                HStack(spacing: 12) {

                    ForEach(StudioBackground.catalog) { item in

                        Button {

                            selectedBackgroundID = item.id

                        } label: {

                            VStack(spacing: 8) {

                                ZStack {

                                    if item.type == .transparent {

                                        checkerboard
                                    }

                                    StudioBackgroundView(
                                        background: item
                                    )
                                }
                                .frame(width: 64, height: 64)
                                .clipShape(
                                    RoundedRectangle(cornerRadius: 10)
                                )
                                .overlay {

                                    RoundedRectangle(cornerRadius: 10)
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
                                    .minimumScaleFactor(0.6)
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

    // MARK: - Export Format

    private var formatSelection: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("EXPORT FORMAT")

            LazyVGrid(
                columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                ],
                spacing: 10
            ) {

                ForEach(StudioExportPreset.catalog) { item in

                    Button {

                        selectedPresetID = item.id

                    } label: {

                        HStack(spacing: 12) {

                            RoundedRectangle(cornerRadius: 3)
                                .strokeBorder(
                                    selectedPresetID == item.id
                                        ? Color.appBlue
                                        : Color.secondary,
                                    lineWidth: 2
                                )
                                .aspectRatio(
                                    item.aspectRatio,
                                    contentMode: .fit
                                )
                                .frame(width: 30, height: 30)

                            VStack(
                                alignment: .leading,
                                spacing: 5
                            ) {

                                Text(item.name)
                                    .font(.caption.bold())
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)

                                Text(item.resolution)
                                    .font(
                                        .system(
                                            size: 9,
                                            design: .monospaced
                                        )
                                    )
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                            }

                            Spacer(minLength: 0)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity)
                        .background {

                            selectionBackground(
                                selected: selectedPresetID == item.id
                            )
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Overlay Controls

    private var overlayControls: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("OVERLAYS")

            VStack(spacing: 16) {

                Toggle(
                    "Game Logo",
                    isOn: $showLogo
                )

                Divider()

                Toggle(
                    "Hypercar Name",
                    isOn: $showName
                )

                Divider()

                Toggle(
                    "Hypercar Stats",
                    isOn: $showStats
                )
            }
            .font(.subheadline)
            .tint(Color.appBlue)
            .padding(16)
            .background {

                panelBackground
            }

            Button {

                showLogo = false
                showName = false
                showStats = false

            } label: {

                controlLabel(
                    "HIDE ALL OVERLAYS",
                    icon: "eye.slash"
                )
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Export Controls

    private var exportControls: some View {

        VStack(spacing: 12) {

            sectionTitle("EXPORT")

            if invalidAppIcon {

                HStack(spacing: 10) {

                    Image(systemName: "exclamationmark.triangle")

                    Text(
                        "App icons require an opaque background."
                    )
                    .font(.caption)
                }
                .foregroundStyle(Color.orange)
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
                .padding(12)
                .background(
                    Color.orange.opacity(0.08),
                    in: RoundedRectangle(cornerRadius: 10)
                )
            }

            Button {

                exportToPhotos()

            } label: {

                HStack(spacing: 12) {

                    if isExporting {

                        ProgressView()
                            .tint(Color.appWhite)

                    } else {

                        GameIconView(id: "studio_export")
                            .frame(width: 24, height: 24)
                    }

                    Text(
                        isExporting
                            ? "EXPORTING..."
                            : "EXPORT TO PHOTOS"
                    )
                    .font(.subheadline.bold())
                    .italic()
                }
                .frame(maxWidth: .infinity)
                .padding(18)
                .background(
                    Color.appBlue,
                    in: RoundedRectangle(cornerRadius: 12)
                )
            }
            .buttonStyle(.plain)
            .disabled(!canExport)
            .opacity(canExport ? 1 : 0.5)

            if let shareURL {

                ShareLink(item: shareURL) {

                    controlLabel(
                        "SHARE PNG",
                        icon: "square.and.arrow.up"
                    )
                }
                .buttonStyle(.plain)
                .disabled(!canExport)

            } else {

                Button {

                    prepareShare()

                } label: {

                    controlLabel(
                        "PREPARE SHARE",
                        icon: "square.and.arrow.up"
                    )
                }
                .buttonStyle(.plain)
                .disabled(!canExport)
                .opacity(canExport ? 1 : 0.5)
            }

            Text("PNG • \(preset.resolution)")
                .font(.caption2.monospaced())
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Render

    private func renderData() throws -> Data {

        try StudioExportManager.render(
            content: canvas(
                rotation: rotation,
                zoom: zoom,
                position: position
            ),
            preset: preset
        )
    }

    // MARK: - Save to Photos

    private func exportToPhotos() {

        guard canExport else { return }

        isExporting = true

        Task { @MainActor in

            defer {

                isExporting = false
                showAlert = true
            }

            do {

                let data = try renderData()

                try await StudioExportManager
                    .saveToPhotos(data)

                alertMessage =
                    "Image saved to Photos."

            } catch {

                alertMessage =
                    error.localizedDescription
            }
        }
    }

    // MARK: - Share PNG

    private func prepareShare() {

        guard canExport else { return }

        do {

            let data = try renderData()

            shareURL =
                try StudioExportManager
                .createShareFile(
                    data: data,
                    name: "\(selectedCar.id)-\(preset.id)"
                )

        } catch {

            alertMessage = error.localizedDescription
            showAlert = true
        }
    }

    // MARK: - Shared Appearance

    private var panelBackground: some View {

        RoundedRectangle(cornerRadius: 12)
            .fill(Color.white.opacity(0.04))
            .overlay {

                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(
                        Color.white.opacity(0.08)
                    )
            }
    }

    private func selectionBackground(
        selected: Bool
    ) -> some View {

        RoundedRectangle(cornerRadius: 10)
            .fill(
                selected
                    ? Color.appBlue.opacity(0.15)
                    : Color.white.opacity(0.06)
            )
            .overlay {

                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(
                        selected
                            ? Color.appBlue
                            : Color.white.opacity(0.06),
                        lineWidth: selected ? 1.5 : 1
                    )
            }
    }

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
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
    }
}

// MARK: - Preview

#Preview {

    HypercarStudioView {}
}
