//
//  GameMusicPreview.swift
//  Speedline Strikers
//
//  Created by Tufan Cakir on 09.12.26.
//

import SwiftUI

struct GameMusicPreview: View {

    var onBack: (() -> Void)? = nil

    @Bindable private var music = GameMusicManager.shared

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    // MARK: - Appearance

    private var brandGradient: LinearGradient {

        LinearGradient(
            colors: Color.appGradientColors,
            startPoint: .bottomLeading,
            endPoint: .topTrailing
        )
    }

    private var statusText: String {

        if music.isGenerating {
            return "GENERATING AUDIO"
        }

        if music.errorMessage != nil {
            return "AUDIO ERROR"
        }

        if music.isPlaying {
            return music.isMuted ? "MUTED" : "NOW PLAYING"
        }

        return music.isReady ? "READY TO PLAY" : "STANDBY"
    }

    private var statusColor: Color {

        if music.errorMessage != nil {
            return .red
        }

        if music.isMuted {
            return .orange
        }

        return music.isPlaying
            ? Color.appBlue
            : .secondary
    }

    // MARK: - Body

    var body: some View {

        VStack(spacing: 20) {

            GameHeader(
                title: "MUSIC STUDIO",
                showCredits: false,
                onBack: onBack
            )

            ScrollView {

                VStack(spacing: 14) {

                    Picker(
                        "Soundtrack",
                        selection: Binding(
                            get: { music.selectedID },
                            set: { music.select($0) }
                        )
                    ) {
                        ForEach(music.tracks) { track in
                            Text("\(track.name) · \(track.style)").tag(track.id)
                        }
                    }
                    .pickerStyle(.menu)

                    soundtrackCard

                    playbackControls

                    volumeControls

                    instrumentsSection

                    informationSection

                    errorSection
                }
            }
            .scrollIndicators(.hidden)

            GameFooter()
        }
        .padding(16)
        .foregroundStyle(Color.appWhite)
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .background {

            Color.black
                .ignoresSafeArea()
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Soundtrack Card

    private var soundtrackCard: some View {

        VStack(spacing: 20) {

            BrandLogoShape()
                .fill(brandGradient)
                .frame(width: 110, height: 110)
                .accessibilityHidden(true)

            VStack(spacing: 6) {

                Text(music.currentTrack?.name.uppercased() ?? "SOUNDTRACK")
                    .font(.title2.weight(.black))
                    .italic()
                    .multilineTextAlignment(.center)

                Text("ORIGINAL PROCEDURAL SOUNDTRACK")
                    .font(.caption2.bold())
                    .tracking(2)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            waveformView

            playbackStatus

            Divider()

            statistics
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background {

            RoundedRectangle(cornerRadius: 16)
                .fill(.white.opacity(0.06))
        }
        .overlay {

            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(
                    .white.opacity(0.08),
                    lineWidth: 1
                )
        }
    }

    // MARK: - Waveform

    private var waveformView: some View {

        TimelineView(
            .animation(
                minimumInterval: 1.0 / 30.0,
                paused: !music.isPlaying
                    || music.isMuted
                    || reduceMotion
            )
        ) { timeline in

            Canvas { context, size in

                let barCount = 48

                let spacing: CGFloat = 3

                let barWidth = max(
                    1,
                    (size.width
                        - CGFloat(barCount - 1) * spacing)
                        / CGFloat(barCount)
                )

                let time = timeline.date
                    .timeIntervalSinceReferenceDate

                for index in 0..<barCount {

                    let phase = Double(index) * 0.42

                    let amplitude: Double

                    if music.isPlaying && !music.isMuted {

                        let motion =
                            reduceMotion
                            ? 0
                            : time * 5

                        let first = sin(
                            phase + motion
                        )

                        let second = cos(
                            phase * 1.7 - motion * 0.8
                        )

                        amplitude = abs(first * second)

                    } else {

                        amplitude = 0.04
                    }

                    let height = max(
                        4,
                        size.height
                            * CGFloat(amplitude)
                            * CGFloat(music.volume)
                    )

                    let x =
                        CGFloat(index)
                        * (barWidth + spacing)

                    let y = (size.height - height) / 2

                    let rect = CGRect(
                        x: x,
                        y: y,
                        width: barWidth,
                        height: height
                    )

                    let path = Path(
                        roundedRect: rect,
                        cornerRadius: barWidth / 2
                    )

                    let color: Color =
                        index % 3 == 0
                        ? .appWhite
                        : .appBlue

                    context.fill(
                        path,
                        with: .color(
                            color.opacity(
                                music.isPlaying
                                    && !music.isMuted
                                    ? 1
                                    : 0.25
                            )
                        )
                    )
                }
            }
        }
        .frame(height: 76)
        .accessibilityHidden(true)
    }

    // MARK: - Playback Status

    private var playbackStatus: some View {

        HStack(spacing: 8) {

            if music.isGenerating {

                ProgressView()
                    .controlSize(.small)

            } else {

                Circle()
                    .fill(statusColor)
                    .frame(width: 7, height: 7)
            }

            Text(statusText)
                .font(.caption2.bold())
                .tracking(2)
                .foregroundStyle(statusColor)
        }
        .animation(
            .easeInOut(duration: 0.2),
            value: statusText
        )
    }

    // MARK: - Statistics

    private var statistics: some View {

        HStack(spacing: 8) {

            statistic(
                "\(Int(music.bpm))",
                title: "BPM"
            )

            statisticDivider

            statistic(
                music.duration.formatted(
                    .number.precision(
                        .fractionLength(1)
                    )
                ),
                title: "SECONDS"
            )

            statisticDivider

            statistic(
                (music.sampleRate / 1000).formatted(
                    .number.precision(
                        .fractionLength(1)
                    )
                ),
                title: "kHz"
            )
        }
    }

    private var statisticDivider: some View {

        Rectangle()
            .fill(.white.opacity(0.1))
            .frame(width: 1, height: 36)
    }

    private func statistic(
        _ value: String,
        title: String
    ) -> some View {

        VStack(spacing: 6) {

            Text(value)
                .font(.title2.weight(.black))
                .italic()
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)

            Text(title)
                .font(.caption2.bold())
                .tracking(1)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Playback Controls

    private var playbackControls: some View {

        HStack(spacing: 28) {

            controlButton(
                icon: "arrow.counterclockwise",
                label: "Restart"
            ) {

                music.restart()
            }

            Button {

                music.togglePlayback()

            } label: {

                ZStack {

                    Circle()
                        .fill(Color.appBlue)

                    if music.isGenerating {

                        ProgressView()
                            .tint(Color.appWhite)

                    } else {

                        Image(
                            systemName: music.isPlaying
                                ? "stop.fill"
                                : "play.fill"
                        )
                        .font(
                            .system(
                                size: 28,
                                weight: .bold
                            )
                        )
                        .contentTransition(
                            .symbolEffect(.replace)
                        )
                    }
                }
                .frame(width: 76, height: 76)
            }
            .accessibilityLabel(
                music.isPlaying
                    ? "Stop music"
                    : "Play music"
            )

            controlButton(
                icon: music.isMuted
                    ? "speaker.slash.fill"
                    : "speaker.wave.2.fill",
                label: music.isMuted
                    ? "Unmute"
                    : "Mute"
            ) {

                music.toggleMute()
            }
        }
        .buttonStyle(.plain)
        .disabled(music.isGenerating)
        .animation(
            .easeInOut(duration: 0.2),
            value: music.isPlaying
        )
    }

    private func controlButton(
        icon: String,
        label: String,
        action: @escaping () -> Void
    ) -> some View {

        Button(action: action) {

            Image(systemName: icon)
                .font(
                    .system(
                        size: 20,
                        weight: .semibold
                    )
                )
                .contentTransition(
                    .symbolEffect(.replace)
                )
                .frame(width: 52, height: 52)
                .background(
                    .white.opacity(0.06),
                    in: Circle()
                )
        }
        .accessibilityLabel(label)
    }

    // MARK: - Volume

    private var volumeControls: some View {

        VStack(spacing: 16) {

            HStack {

                sectionTitle("MASTER VOLUME")

                Spacer()

                Text(
                    music.volume.formatted(
                        .percent.precision(
                            .fractionLength(0)
                        )
                    )
                )
                .font(.headline.monospacedDigit())
                .contentTransition(.numericText())
            }

            HStack(spacing: 14) {

                Image(systemName: "speaker.fill")
                    .foregroundStyle(.secondary)

                Slider(
                    value: Binding(
                        get: { music.volume },
                        set: { music.setVolume($0) }
                    ),
                    in: 0...1,
                    step: 0.01
                )
                .tint(Color.appBlue)
                .accessibilityLabel("Master volume")

                Image(systemName: "speaker.wave.3.fill")
                    .foregroundStyle(.secondary)
            }

            if music.isMuted {

                Text("Audio is currently muted.")
                    .font(.caption)
                    .foregroundStyle(.orange)
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )
            }
        }
        .padding(18)
        .background(
            .white.opacity(0.06),
            in: RoundedRectangle(cornerRadius: 12)
        )
    }

    // MARK: - Instruments

    private struct Instrument: Identifiable {

        let id: String
        let name: String
        let waveform: String
        let icon: String
    }

    private let instruments: [Instrument] = [

        Instrument(
            id: "bass",
            name: "BASS",
            waveform: "Triangle",
            icon: "waveform.path"
        ),

        Instrument(
            id: "lead",
            name: "LEAD",
            waveform: "Sine",
            icon: "waveform.path"
        ),

        Instrument(
            id: "kick",
            name: "KICK",
            waveform: "Pitch Sweep",
            icon: "waveform"
        ),

        Instrument(
            id: "hihat",
            name: "HI-HAT",
            waveform: "Noise",
            icon: "waveform"
        ),

        Instrument(
            id: "snare",
            name: "SNARE",
            waveform: "Hybrid",
            icon: "waveform"
        ),
    ]

    private var instrumentsSection: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("INSTRUMENTS")

            LazyVGrid(
                columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                ],
                spacing: 10
            ) {

                ForEach(instruments) { instrument in

                    instrumentCard(instrument)
                }
            }
        }
    }

    private func instrumentCard(
        _ instrument: Instrument
    ) -> some View {

        VStack(spacing: 10) {

            Image(systemName: instrument.icon)
                .font(.system(size: 24))
                .foregroundStyle(brandGradient)

            Text(instrument.name)
                .font(.caption.bold())

            Text(instrument.waveform)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            .white.opacity(0.06),
            in: RoundedRectangle(cornerRadius: 12)
        )
    }

    // MARK: - Engine Information

    private var informationSection: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("AUDIO ENGINE")

            VStack(spacing: 14) {

                informationRow(
                    "Framework",
                    value: "AVFoundation"
                )

                Divider()

                informationRow(
                    "Generation",
                    value: "Procedural"
                )

                Divider()

                informationRow(
                    "Audio Format",
                    value: "32-bit Float"
                )

                Divider()

                informationRow(
                    "Channels",
                    value: "Mono"
                )

                Divider()

                informationRow(
                    "Beat Count",
                    value: "\(music.beatCount)"
                )

                Divider()

                informationRow(
                    "Buffer Memory",
                    value: bufferMemory
                )

                Divider()

                informationRow(
                    "Loop",
                    value: "Infinite"
                )

                Divider()

                informationRow(
                    "Audio Assets",
                    value: "None"
                )
            }
            .padding(18)
            .background(
                .white.opacity(0.06),
                in: RoundedRectangle(cornerRadius: 12)
            )

            Text("GENERATED WITH SWIFT")
                .font(.caption2.bold())
                .tracking(3)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .padding(.top, 8)
        }
    }

    private var bufferMemory: String {

        let bytes =
            Int64(
                music.duration * music.sampleRate
            ) * Int64(MemoryLayout<Float>.size)

        return ByteCountFormatter.string(
            fromByteCount: bytes,
            countStyle: .memory
        )
    }

    private func informationRow(
        _ title: String,
        value: String
    ) -> some View {

        HStack {

            Text(title)

            Spacer()

            Text(value)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
    }

    // MARK: - Error

    @ViewBuilder
    private var errorSection: some View {

        if let error = music.errorMessage {

            VStack(alignment: .leading, spacing: 12) {

                Label(
                    "AUDIO ERROR",
                    systemImage: "exclamationmark.triangle"
                )
                .font(.caption.bold())
                .foregroundStyle(.red)

                Text(error)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Button("TRY AGAIN") {

                    music.restart()
                }
                .font(.caption.bold())
                .foregroundStyle(Color.appWhite)
                .padding(12)
                .background(
                    Color.appBlue,
                    in: RoundedRectangle(cornerRadius: 8)
                )
            }
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .padding(18)
            .background(
                .red.opacity(0.08),
                in: RoundedRectangle(cornerRadius: 12)
            )
        }
    }

    // MARK: - Section Title

    private func sectionTitle(
        _ title: String
    ) -> some View {

        Text(title)
            .font(.caption.bold())
            .tracking(3)
            .foregroundStyle(brandGradient)
    }
}

// MARK: - Preview

#Preview {

    GameMusicPreview {}
}
