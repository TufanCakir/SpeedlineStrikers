//
//  Speedline_StrikersApp.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 08.12.26.
//

import SwiftUI

@main
struct Speedline_StrikersApp: App {

    var body: some Scene {
        WindowGroup {
            Group {
                if let error = GameDatabase.shared.loadError {
                    ContentUnavailableView(
                        "Game Data Unavailable",
                        systemImage: "exclamationmark.triangle",
                        description: Text(
                            "Please check for an update or contact support."
                        )
                    )
                    .onAppear {
                        #if DEBUG
                            print(error)
                        #endif
                    }
                } else {
                    ContentView()
                }
            }
            .background(Color.black.ignoresSafeArea())
            .tint(Color.appBlue)
            .preferredColorScheme(.dark)
        }
    }
}
