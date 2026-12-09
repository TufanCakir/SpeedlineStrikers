//
//  GameDataLoader.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import Foundation

enum GameDataLoader {

    // MARK: - Errors

    enum LoadingError: LocalizedError {

        case fileNotFound(String)

        case decodingFailed(
            file: String,
            details: String
        )

        case readingFailed(
            file: String,
            details: String
        )

        var errorDescription: String? {

            switch self {

            case .fileNotFound(let file):

                return "JSON file not found: \(file).json"

            case .decodingFailed(let file, let details):

                return """
                    JSON decoding failed.

                    File: \(file).json
                    \(details)
                    """

            case .readingFailed(let file, let details):

                return """
                    JSON reading failed.

                    File: \(file).json
                    \(details)
                    """
            }
        }
    }

    // MARK: - Loading

    static func load<T: Decodable>(
        _ filename: String
    ) throws -> T {

        print("[GameDataLoader] Loading \(filename).json")

        let url =
            Bundle.main.url(
                forResource: filename,
                withExtension: "json"
            )
            ?? Bundle.main.url(
                forResource: filename,
                withExtension: "json",
                subdirectory: "Data"
            )

        guard let url else {

            throw LoadingError.fileNotFound(filename)
        }

        do {

            let data = try Data(contentsOf: url)

            let decoder = JSONDecoder()

            let result = try decoder.decode(
                T.self,
                from: data
            )

            print(
                "[GameDataLoader] Successfully loaded \(filename).json"
            )

            return result

        } catch let error as DecodingError {

            let details = describe(error)

            print(
                """
                [GameDataLoader] ERROR

                File: \(filename).json
                \(details)
                """
            )

            throw LoadingError.decodingFailed(
                file: filename,
                details: details
            )

        } catch {

            throw LoadingError.readingFailed(
                file: filename,
                details: error.localizedDescription
            )
        }
    }

    // MARK: - Decoding Diagnostics

    private static func describe(
        _ error: DecodingError
    ) -> String {

        switch error {

        case .keyNotFound(let key, let context):

            return """
                Error: Missing key
                Key: \(key.stringValue)
                Path: \(codingPath(context.codingPath))
                Details: \(context.debugDescription)
                """

        case .typeMismatch(let type, let context):

            return """
                Error: Type mismatch
                Expected: \(type)
                Path: \(codingPath(context.codingPath))
                Details: \(context.debugDescription)
                """

        case .valueNotFound(let type, let context):

            return """
                Error: Missing value
                Expected: \(type)
                Path: \(codingPath(context.codingPath))
                Details: \(context.debugDescription)
                """

        case .dataCorrupted(let context):

            return """
                Error: Corrupted data
                Path: \(codingPath(context.codingPath))
                Details: \(context.debugDescription)
                Underlying error: \(String(describing: context.underlyingError))
                """

        @unknown default:

            return String(describing: error)
        }
    }

    // MARK: - Coding Path

    private static func codingPath(
        _ path: [CodingKey]
    ) -> String {

        guard !path.isEmpty else {

            return "Root"
        }

        return path.map { key in

            if let index = key.intValue {

                return "[\(index)]"
            }

            return key.stringValue

        }
        .joined(separator: " → ")
    }
}
