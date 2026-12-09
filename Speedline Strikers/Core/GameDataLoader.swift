//
//  GameDataLoader.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import Foundation

enum GameDataLoader {

    enum LoadingError: Error {
        case fileNotFound(String)
    }

    static func load<T: Decodable>(
        _ filename: String
    ) throws -> T {

        guard
            let url = Bundle.main.url(
                forResource: filename,
                withExtension: "json"
            )
        else {
            throw LoadingError.fileNotFound(filename)
        }

        let data = try Data(contentsOf: url)

        return try JSONDecoder().decode(
            T.self,
            from: data
        )
    }
}
