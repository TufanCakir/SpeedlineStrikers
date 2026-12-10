//
//  AudioSessionController.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import AVFoundation

/// Owns the audio graph and performs potentially blocking audio work away from the UI.
actor AudioSessionController {
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private var configured = false
    private var activated = false
    private var format: AVAudioFormat?

    func start(samples: [Float], sampleRate: Double, volume: Float) async throws
    {
        if !configured {
            guard
                let format = AVAudioFormat(
                    standardFormatWithSampleRate: sampleRate,
                    channels: 1
                )
            else {
                throw AudioError.invalidFormat
            }
            self.format = format
            engine.attach(player)
            engine.connect(player, to: engine.mainMixerNode, format: format)
            engine.prepare()
            try AVAudioSession.sharedInstance().setCategory(
                .ambient,
                mode: .default
            )
            configured = true
        }

        if !activated {
            let session = AVAudioSession.sharedInstance()
            if #available(iOS 27.0, *) {
                guard try await session.activate() else {
                    throw AudioError.activationFailed
                }
            } else {
                try session.setActive(true)
            }
            activated = true
        }

        guard let format,
            let buffer = AVAudioPCMBuffer(
                pcmFormat: format,
                frameCapacity: AVAudioFrameCount(samples.count)
            ),
            let channel = buffer.floatChannelData?[0]
        else {
            throw AudioError.invalidFormat
        }
        buffer.frameLength = AVAudioFrameCount(samples.count)
        samples.withUnsafeBufferPointer { source in
            if let base = source.baseAddress {
                channel.update(from: base, count: samples.count)
            }
        }
        if !engine.isRunning { try engine.start() }
        player.stop()
        player.volume = volume
        scheduleLoop(buffer)
        player.play()
    }

    private func scheduleLoop(_ buffer: AVAudioPCMBuffer) {
        player.scheduleBuffer(buffer, at: nil, options: .loops)
    }

    func stop() {
        player.stop()
        engine.pause()
    }

    func setVolume(_ volume: Float) {
        player.volume = volume
    }

    private enum AudioError: LocalizedError {
        case invalidFormat
        case activationFailed

        var errorDescription: String? {
            switch self {
            case .invalidFormat: "Unable to create the audio buffer."
            case .activationFailed: "Unable to activate the audio session."
            }
        }
    }
}
