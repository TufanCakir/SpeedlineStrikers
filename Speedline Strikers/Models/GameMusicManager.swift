//
//  GameMusicManager.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import AVFoundation
import Foundation
import Observation

struct MusicTrack: Decodable, Identifiable, Sendable {
    let id: String
    let name: String
    let style: String
    let bpm: Double
    let beatCount: Int
    let bass: [Double]
    let lead: [Double]
    let bassLevel: Double
    let leadLevel: Double
    let kickLevel: Double
    let hatLevel: Double
    let snareLevel: Double

    var isValid: Bool {
        bpm >= 40 && bpm <= 240 && (1...128).contains(beatCount)
            && !bass.isEmpty && !lead.isEmpty
            && (bass + lead).allSatisfy { (0...127).contains($0) }
            && [bassLevel, leadLevel, kickLevel, hatLevel, snareLevel]
                .allSatisfy { (0...1).contains($0) }
    }
}

@MainActor
@Observable
final class GameMusicManager {
    static let shared = GameMusicManager()

    @ObservationIgnored private let audio = AudioSessionController()
    private var buffers: [String: [Float]] = [:]
    @ObservationIgnored private var generationTask: Task<Void, Never>?
    @ObservationIgnored private var renderTask: Task<[Float], Error>?
    @ObservationIgnored private var audioTask: Task<Void, Never>?
    private var revision: UInt64 = 0
    private var wantsPlayback = false
    private var enabled = true

    let sampleRate: Double = 44_100
    private(set) var tracks: [MusicTrack] = []
    private(set) var selectedID = "menu"
    private(set) var isPlaying = false
    private(set) var isGenerating = false
    private(set) var errorMessage: String?
    var volume: Double = 0.7 { didSet { updateVolume() } }
    var isMuted = false { didSet { updateVolume() } }

    var currentTrack: MusicTrack? { tracks.first { $0.id == selectedID } }
    var bpm: Double { currentTrack?.bpm ?? 0 }
    var beatCount: Int { currentTrack?.beatCount ?? 0 }
    var duration: TimeInterval { bpm > 0 ? 60 / bpm * Double(beatCount) : 0 }
    var isReady: Bool { buffers[selectedID] != nil }
    var hasGeneratedMusic: Bool { isReady }

    private init() {
        do {
            let loaded: [MusicTrack] = try GameDataLoader.load("music")
            guard loaded.allSatisfy(\.isValid),
                Set(loaded.map(\.id)).count == loaded.count,
                Set(["menu", "race", "nitro", "gameOver"]).isSubset(
                    of: Set(loaded.map(\.id))
                )
            else {
                throw CocoaError(.fileReadCorruptFile)
            }
            tracks = loaded
        } catch {
            errorMessage = "Unable to load music: \(error.localizedDescription)"
        }
    }

    // Audio commands execute in request order, including across asynchronous activation.
    private func enqueue(_ operation: @escaping @MainActor () async -> Void) {
        let previous = audioTask
        audioTask = Task {
            await previous?.value
            await operation()
        }
    }

    func select(_ id: String) {
        guard tracks.contains(where: { $0.id == id }), selectedID != id else {
            return
        }
        let resume = wantsPlayback
        stop()
        selectedID = id
        if enabled && resume { play() }
    }

    func prepare() {
        guard !isReady, !isGenerating, let track = currentTrack else { return }
        isGenerating = true
        errorMessage = nil
        let request = revision
        let rate = sampleRate
        let worker = Task.detached(priority: .userInitiated) {
            try Self.render(track, sampleRate: rate)
        }
        renderTask = worker
        generationTask = Task {
            do {
                let samples = try await worker.value
                guard !Task.isCancelled, request == revision,
                    selectedID == track.id
                else { return }
                buffers[track.id] = samples
                isGenerating = false
                renderTask = nil
                generationTask = nil
                if enabled && wantsPlayback { start(samples, request: request) }
            } catch {
                guard request == revision else { return }
                isGenerating = false
                renderTask = nil
                generationTask = nil
                if !(error is CancellationError) {
                    errorMessage = error.localizedDescription
                }
            }
        }
    }

    func play() {
        guard enabled, !wantsPlayback else { return }
        wantsPlayback = true
        errorMessage = nil
        if let samples = buffers[selectedID] {
            start(samples, request: revision)
        } else {
            prepare()
        }
    }

    private func start(_ samples: [Float], request: UInt64) {
        enqueue { [weak self] in
            guard let self, self.revision == request, self.wantsPlayback,
                self.enabled
            else { return }
            do {
                try await self.audio.start(
                    samples: samples,
                    sampleRate: self.sampleRate,
                    volume: self.effectiveVolume
                )
                guard self.revision == request, self.wantsPlayback, self.enabled
                else { return }
                self.isPlaying = true
            } catch {
                guard self.revision == request else { return }
                self.isPlaying = false
                self.wantsPlayback = false
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func stop() {
        revision &+= 1
        wantsPlayback = false
        renderTask?.cancel()
        generationTask?.cancel()
        renderTask = nil
        generationTask = nil
        isGenerating = false
        isPlaying = false
        enqueue { [audio] in await audio.stop() }
    }

    func togglePlayback() {
        if wantsPlayback || isGenerating { stop() } else { play() }
    }
    func restart() {
        stop()
        play()
    }
    func setVolume(_ value: Double) { volume = min(max(value, 0), 1) }
    func toggleMute() { isMuted.toggle() }
    private var effectiveVolume: Float {
        isMuted ? 0 : Float(min(max(volume, 0), 1))
    }
    private func updateVolume() {
        let value = effectiveVolume
        enqueue { [audio] in await audio.setVolume(value) }
    }

    func configure(enabled: Bool, volume: Double) {
        self.enabled = enabled
        setVolume(volume)
        if enabled { play() } else { stop() }
    }

    func releaseMusic() {
        stop()
        buffers.removeAll()
    }

    nonisolated private static func render(
        _ track: MusicTrack,
        sampleRate: Double
    ) throws -> [Float] {
        let beat = 60 / track.bpm
        let step = beat / 2
        let duration = beat * Double(track.beatCount)
        let count = Int(duration * sampleRate)
        let bass = track.bass.map { 440 * pow(2, ($0 - 69) / 12) }
        let lead = track.lead.map { 440 * pow(2, ($0 - 69) / 12) }
        var noiseState: UInt64 = 1_234_567
        var result = [Float](repeating: 0, count: count)
        for frame in 0..<count {
            if frame % 4096 == 0 { try Task.checkCancellation() }
            let time = Double(frame) / sampleRate
            let bi = Int(time / beat)
            let si = Int(time / step)
            let bt = time.truncatingRemainder(dividingBy: beat)
            let st = time.truncatingRemainder(dividingBy: step)
            let phase = (bt * bass[bi % bass.count]).truncatingRemainder(
                dividingBy: 1
            )
            let bassWave =
                (1 - 4 * abs(phase - 0.5)) * envelope(bt, beat)
                * track.bassLevel
            let frequency = lead[si % lead.count]
            let leadWave =
                (sin(2 * .pi * frequency * st) + 0.25
                    * sin(4 * .pi * frequency * st)) * envelope(st, step)
                * track.leadLevel
            let kick =
                sin(2 * .pi * (45 * bt + 4 * (1 - exp(-30 * bt))))
                * exp(-bt * 22) * track.kickLevel
            noiseState = noiseState &* 6_364_136_223_846_793_005 &+ 1
            let noise = Double(noiseState >> 32) / Double(UInt32.max) * 2 - 1
            let hat =
                noise * exp(-st * 65) * min(st / 0.002, 1) * track.hatLevel
            let snare =
                bi % 2 == 1
                ? noise * exp(-bt * 18) * min(bt / 0.002, 1) * track.snareLevel
                : 0
            let fade = min(1, time / 0.005, max(0, duration - time) / 0.005)
            result[frame] = Float(
                tanh(bassWave + leadWave + kick + hat + snare) * fade
            )
        }
        return result
    }

    nonisolated private static func envelope(_ time: Double, _ duration: Double)
        -> Double
    {
        min(time / 0.008, 1) * min(max(duration - time, 0) / 0.025, 1)
            * exp(-time * 3)
    }
}
