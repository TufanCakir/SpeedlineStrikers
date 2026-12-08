//
//  ContentView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 08.12.26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()

            VStack {
                Text("Speedline Strikers")
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color(hex: "0051FFFF"),
                                Color(hex: "#FFFFFF"),
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .font(.system(size: 40, weight: .bold))

                Image(.speedlinesStrikerLogo)
                    .resizable()
                    .scaledToFit()
                    .padding()

                Text("Speedline Strikers")
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color(hex: "0051FFFF"),
                                Color(hex: "#FFFFFF"),
                            ],
                            startPoint: .trailing,
                            endPoint: .leading
                        )
                    )
                    .font(.system(size: 40, weight: .bold))
                    .italic()
            }
        }
    }
}

#Preview {
    ContentView()
}
