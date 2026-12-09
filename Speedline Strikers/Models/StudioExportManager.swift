//
//  StudioExportManager.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import Photos
import SwiftUI
import UIKit

@MainActor
enum StudioExportManager {

    enum ExportError: LocalizedError {

        case renderingFailed
        case encodingFailed
        case permissionDenied

        var errorDescription: String? {

            switch self {

            case .renderingFailed:
                return "Unable to render the image."

            case .encodingFailed:
                return "Unable to create the PNG file."

            case .permissionDenied:
                return "Photo library access was denied."
            }
        }
    }

    // MARK: - Render

    static func render<V: View>(
        content: V,
        preset: StudioExportPreset
    ) throws -> Data {

        let width = CGFloat(preset.width)
        let height = CGFloat(preset.height)

        let renderer = ImageRenderer(
            content:
                content
                .frame(
                    width: width,
                    height: height
                )
                .environment(\.colorScheme, .dark)
        )

        renderer.proposedSize = ProposedViewSize(
            width: width,
            height: height
        )

        renderer.scale = 1

        renderer.isOpaque = false

        guard let image = renderer.uiImage else {

            throw ExportError.renderingFailed
        }

        guard let data = image.pngData() else {

            throw ExportError.encodingFailed
        }

        return data
    }

    // MARK: - Photos

    static func saveToPhotos(
        _ data: Data
    ) async throws {

        let status =
            await PHPhotoLibrary
            .requestAuthorization(for: .addOnly)

        guard
            status == .authorized
                || status == .limited
        else {

            throw ExportError.permissionDenied
        }

        try await PHPhotoLibrary.shared()
            .performChanges {

                let request =
                    PHAssetCreationRequest
                    .forAsset()

                let options = PHAssetResourceCreationOptions()

                options.uniformTypeIdentifier = "public.png"

                request.addResource(
                    with: .photo,
                    data: data,
                    options: options
                )
            }
    }

    // MARK: - Share File

    static func createShareFile(
        data: Data,
        name: String
    ) throws -> URL {

        let directory = FileManager.default
            .temporaryDirectory
            .appendingPathComponent(
                UUID().uuidString,
                isDirectory: true
            )

        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )

        let url = directory.appendingPathComponent(
            "\(name).png"
        )

        try data.write(
            to: url,
            options: .atomic
        )

        return url
    }
}
