//
//  RaceView.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI
import SpriteKit

struct RaceView: View {
    
    @Environment(\.scenePhase) private var scenePhase

    let mode: RaceMode
    let onExit: () -> Void
    
     @State private var showShop = false
    @State private var isPaused = false
    
    @State private var scene: GameScene
    
    var body: some View {
        SpriteView(scene: scene)
            .ignoresSafeArea()
            .overlay(alignment: .topLeading) {
                Button {
                    scene.leaveRace()
                    onExit()
                } label: {
                    Image(systemName: "xmark")
                        .padding()
                        .background(.black.opacity(0.7), in: Circle())
                }
                .accessibilityLabel("Exit race")
                .padding()
            }
            .onChange(of: scenePhase, initial: true) {
                scene.setRacePaused(scenePhase != .active)
            }
    }

    init(
        mode: RaceMode,
        onExit: @escaping () -> Void
    ) {
        
        self.mode = mode
        self.onExit = onExit
        
        let scene = GameScene()
        
        scene.raceMode = mode
        scene.size = CGSize(width: 393, height: 852)
        scene.scaleMode = .aspectFill
        scene.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        
        _scene = State(initialValue: scene)
    }
}
