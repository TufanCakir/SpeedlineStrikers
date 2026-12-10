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
    
    @State private var showCarSelector = false
    @State private var showBackgroundSelector = false
    @State private var showFormatSelector = false
    @State private var showOverlayControls = false

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    private var activeOverlayCount: Int {
        [showLogo, showName, showStats]
            .filter { $0 }
            .count
    }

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

        VStack(spacing: 12) {

            GameHeader(
                title: "STUDIO",
                onBack: onBack
            )

            studioNavigation

            ScrollView {

                VStack(spacing: 12) {

                    previewView

                    sectionDivider

                    VStack(spacing: 0) {

                        carSelection

                        backgroundSelection

                        formatSelection

                        overlayControls
                    }

                    sectionDivider

                    transformControls
                }
            }
            .scrollIndicators(.hidden)
            .disabled(isExporting)

            exportControls

            GameFooter()
        }
        .foregroundStyle(Color.appWhite)
        .background(Color.black.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .tint(.appBlue)
        .onAppear {

            selectedCarID = availableCars.contains {
                $0.id == equippedCar
            }
            ? equippedCar
            : availableCars.first?.id ?? "striker"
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
        .alert("STUDIO", isPresented: $showAlert) {

            Button("OK", role: .cancel) {}

        } message: {

            Text(alertMessage)
        }
    }

    // MARK: - Studio Navigation

    private var studioNavigation: some View {

        HStack(spacing: 12) {

            HStack(spacing: 8) {

                GameIconView(id: "garage")
                    .frame(width: 24, height: 24)

                Text("HYPERCAR")
                    .font(.subheadline.weight(.black))
                    .italic()
            }
            .foregroundStyle(Color.appBlue)

            Spacer()

            Button {

                showBrandStudio = true

            } label: {

                HStack(spacing: 8) {

                    BrandLogoShape()
                        .fill(brandGradient)
                        .frame(width: 24, height: 24)

                    Text("BRAND")
                        .font(.subheadline.weight(.heavy))
                        .italic()

                    Image(systemName: "chevron.right")
                        .font(.caption2.bold())
                }
                .foregroundStyle(.white)
                .frame(minHeight: 44)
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

        VStack(spacing: 8) {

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
                    .frame(width: 44, height: 44)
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

                        previewCanvas(size: geometry.size)
                    }
                }
                .clipped()
                .overlay {

                    Rectangle()
                        .strokeBorder(
                            Color.white.opacity(0.15),
                            lineWidth: 1
                        )
                        .allowsHitTesting(false)
                }
                .frame(maxWidth: 420)

            HStack {

                Text(preset.resolution)

                Spacer()

                Text(
                    studioBackground.type == .transparent
                        ? "PNG · ALPHA"
                        : "PNG"
                )
            }
            .font(.caption2.monospaced())
            .foregroundStyle(.secondary)
        }
    }
    
    
    private func selectionRow(
        _ title: String,
        value: String,
        icon: String
    ) -> some View {

        HStack(spacing: 12) {

            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.appBlue)
                .frame(width: 24)

            Text(title)
                .font(.caption.weight(.heavy))

            Spacer(minLength: 8)

            Text(value)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.appBlue)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Image(systemName: "chevron.down")
                .font(.caption2.bold())
                .foregroundStyle(Color.appBlue)
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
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

        Button {

            showCarSelector = true

        } label: {

            selectionRow(
                "HYPERCAR",
                value: selectedCar.name.uppercased(),
                icon: "car.side"
            )
        }
        .buttonStyle(.plain)
        .popover(isPresented: $showCarSelector) {

            VStack(alignment: .leading, spacing: 8) {

                sectionTitle("SELECT HYPERCAR")
                    .padding(.horizontal)
                    .padding(.top)

                List {

                    ForEach(availableCars) { car in

                        Button {

                            selectedCarID = car.id
                            showCarSelector = false

                        } label: {

                            HStack(spacing: 12) {

                                HypercarPreview(car: car)
                                    .frame(width: 28, height: 44)

                                VStack(alignment: .leading, spacing: 4) {

                                    Text(car.name.uppercased())
                                        .font(.subheadline.weight(.heavy))
                                        .italic()

                                    Text(car.rarity)
                                        .font(.caption2.bold())
                                        .foregroundStyle(car.color)
                                }

                                Spacer()

                                if selectedCar.id == car.id {

                                    Image(systemName: "checkmark")
                                        .foregroundStyle(Color.appBlue)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(
                            selectedCar.id == car.id
                                ? .isSelected
                                : []
                        )
                    }
                }
                .listStyle(.plain)
            }
            .frame(width: 280, height: 340)
            .presentationCompactAdaptation(.popover)
            .preferredColorScheme(.dark)
        }
    }
    
    private func resetTransform() {
        withAnimation(
            reduceMotion
                ? nil
                : .easeInOut(duration: 0.2)
        ) {
            rotation = 0
            zoom = 1
            position = .zero
        }
    }

    // MARK: - Transform Controls

    private var transformControls: some View {

        VStack(alignment: .leading, spacing: 10) {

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
                    .font(.caption2.bold())
                    .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
                .foregroundStyle(Color.appBlue)
            }

            HStack {

                Text("Rotation")

                Spacer()

                Text("\(Int(rotation))°")
                    .monospacedDigit()
                    .foregroundStyle(Color.appBlue)
            }

            Slider(
                value: $rotation,
                in: 0...360,
                step: 1
            )
            .accessibilityLabel("Rotation")

            ControlGroup {

                ForEach([0, 90, 180, 270], id: \.self) { angle in

                    Button("\(angle)°") {

                        withAnimation(
                            reduceMotion
                                ? nil
                                : .easeInOut(duration: 0.2)
                        ) {

                            rotation = Double(angle)
                        }
                    }
                }
            }

            HStack {

                Text("Zoom")

                Spacer()

                Text("\(Int(zoom * 100))%")
                    .monospacedDigit()
                    .foregroundStyle(Color.appBlue)
            }

            Slider(
                value: $zoom,
                in: 0.25...3,
                step: 0.01
            )
            .accessibilityLabel("Zoom")

            Button {

                withAnimation(
                    reduceMotion
                        ? nil
                        : .easeInOut(duration: 0.2)
                ) {

                    position = .zero
                }

            } label: {

                Label("CENTER", systemImage: "scope")
                    .font(.caption.weight(.heavy))
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 36)
            }
            .buttonStyle(.bordered)
        }
        .font(.subheadline)
        .tint(.appBlue)
    }

    // MARK: - Background Selection

    private var backgroundSelection: some View {

        Button {

            showBackgroundSelector = true

        } label: {

            selectionRow(
                "BACKGROUND",
                value: studioBackground.name.uppercased(),
                icon: "paintpalette"
            )
        }
        .buttonStyle(.plain)
        .popover(isPresented: $showBackgroundSelector) {

            VStack(alignment: .leading, spacing: 12) {

                sectionTitle("SELECT BACKGROUND")

                ScrollView {

                    LazyVGrid(
                        columns: [
                            GridItem(.adaptive(minimum: 72))
                        ],
                        spacing: 12
                    ) {

                        ForEach(StudioBackground.catalog) { item in

                            Button {

                                selectedBackgroundID = item.id
                                showBackgroundSelector = false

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
                                    .aspectRatio(1, contentMode: .fit)
                                    .clipShape(
                                        RoundedRectangle(cornerRadius: 6)
                                    )
                                    .overlay {

                                        RoundedRectangle(cornerRadius: 6)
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
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(
                                selectedBackgroundID == item.id
                                    ? .isSelected
                                    : []
                            )
                        }
                    }
                }
                .scrollIndicators(.hidden)
            }
            .padding(16)
            .frame(width: 280, height: 300)
            .presentationCompactAdaptation(.popover)
            .preferredColorScheme(.dark)
        }
    }

    // MARK: - Export Format

    private var formatSelection: some View {

        Button {

            showFormatSelector = true

        } label: {

            selectionRow(
                "FORMAT",
                value: preset.name.uppercased(),
                icon: "aspectratio"
            )
        }
        .buttonStyle(.plain)
        .popover(isPresented: $showFormatSelector) {

            VStack(alignment: .leading, spacing: 8) {

                sectionTitle("EXPORT FORMAT")
                    .padding(.horizontal)
                    .padding(.top)

                List {

                    ForEach(StudioExportPreset.catalog) { item in

                        Button {

                            selectedPresetID = item.id
                            showFormatSelector = false

                        } label: {

                            HStack(spacing: 12) {

                                Rectangle()
                                    .strokeBorder(
                                        Color.appBlue,
                                        lineWidth: 2
                                    )
                                    .aspectRatio(
                                        item.aspectRatio,
                                        contentMode: .fit
                                    )
                                    .frame(width: 26, height: 26)

                                VStack(alignment: .leading, spacing: 4) {

                                    Text(item.name.uppercased())
                                        .font(.caption.weight(.heavy))

                                    Text(item.resolution)
                                        .font(.caption2.monospaced())
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                if selectedPresetID == item.id {

                                    Image(systemName: "checkmark")
                                        .foregroundStyle(Color.appBlue)
                                }
                            }
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(
                            selectedPresetID == item.id
                                ? .isSelected
                                : []
                        )
                    }
                }
                .listStyle(.plain)
            }
            .frame(width: 280, height: 300)
            .presentationCompactAdaptation(.popover)
            .preferredColorScheme(.dark)
        }
    }

    // MARK: - Overlay Controls

    private var overlayControls: some View {

        Button {

            showOverlayControls = true

        } label: {

            selectionRow(
                "OVERLAYS",
                value: "\(activeOverlayCount) ACTIVE",
                icon: "square.3.layers.3d"
            )
        }
        .buttonStyle(.plain)
        .popover(isPresented: $showOverlayControls) {

            VStack(alignment: .leading, spacing: 12) {

                sectionTitle("OVERLAYS")

                Toggle("Game Logo", isOn: $showLogo)

                Toggle("Hypercar Name", isOn: $showName)

                Toggle("Hypercar Stats", isOn: $showStats)

                Divider()

                Button {

                    showLogo = false
                    showName = false
                    showStats = false

                } label: {

                    Label(
                        "HIDE ALL",
                        systemImage: "eye.slash"
                    )
                    .font(.caption.weight(.heavy))
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 44)
                }
                .buttonStyle(.bordered)
            }
            .font(.subheadline)
            .tint(.appBlue)
            .padding(16)
            .frame(width: 260)
            .presentationCompactAdaptation(.popover)
            .preferredColorScheme(.dark)
        }
    }

    // MARK: - Export Controls

    private var exportControls: some View {

        VStack(spacing: 8) {

            if invalidAppIcon {

                Label(
                    "App icons require an opaque background.",
                    systemImage: "exclamationmark.triangle"
                )
                .font(.caption2)
                .foregroundStyle(.orange)
            }

            HStack(spacing: 8) {

                Button {

                    exportToPhotos()

                } label: {

                    HStack(spacing: 8) {

                        if isExporting {

                            ProgressView()
                                .tint(.white)

                        } else {

                            GameIconView(id: "studio_export")
                                .frame(width: 20, height: 20)
                        }

                        Text(
                            isExporting
                                ? "EXPORTING..."
                                : "SAVE PNG"
                        )
                        .font(.subheadline.weight(.heavy))
                        .italic()
                    }
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 44)
                }
                .buttonStyle(.borderedProminent)
                .disabled(!canExport)

                if let shareURL {

                    ShareLink(item: shareURL) {

                        Image(systemName: "square.and.arrow.up")
                            .frame(width: 36, height: 44)
                    }
                    .buttonStyle(.bordered)
                    .disabled(!canExport)
                    .accessibilityLabel("Share PNG")

                } else {

                    Button {

                        prepareShare()

                    } label: {

                        Image(systemName: "doc.badge.plus")
                            .frame(width: 36, height: 44)
                    }
                    .buttonStyle(.bordered)
                    .disabled(!canExport)
                    .accessibilityLabel("Prepare PNG for sharing")
                }
            }

            Text("PNG · \(preset.resolution)")
                .font(.caption2.monospaced())
                .foregroundStyle(.secondary)
        }
    }
    
    private var brandGradient: LinearGradient {

        LinearGradient(
            colors: Color.appGradientColors,
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    private var sectionDivider: some View {

        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        Color.appBlue,
                        Color.white.opacity(0.15),
                        Color.clear
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: 1)
    }

    private func sectionTitle(_ title: String) -> some View {

        Text(title)
            .font(.caption2.weight(.heavy))
            .tracking(3)
            .foregroundStyle(brandGradient)
            .frame(maxWidth: .infinity, alignment: .leading)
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
}

// MARK: - Preview

#Preview {

    HypercarStudioView {}
}
