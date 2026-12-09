//
//  BrandLogoView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct BrandLogoView: View {

    var colors: [Color] = Color.appGradientColors

    var body: some View {

        BrandLogoShape()
            .fill(
                LinearGradient(
                    colors: colors,
                    startPoint: .bottomLeading,
                    endPoint: .topTrailing
                )
            )
            .aspectRatio(1, contentMode: .fit)
            .accessibilityLabel("Speedline Strikers")
    }
}

#Preview {

    BrandLogoView()
        .frame(width: 200, height: 200)
        .padding()
        .background(.black)
}
