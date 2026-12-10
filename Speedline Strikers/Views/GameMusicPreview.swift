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

    @State private var showTrackSelector = false
    @State private var showAudioInformation = false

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

        if music.isPlaying && music.isMuted {
            return .orange
        }

        return music.isPlaying ? .appBlue : .secondary
    }

    // MARK: - Body

    var body: some View {

        VStack(spacing: 12) {

            GameHeader(
                title: "MUSIC STUDIO",
                showCredits: false,
                showEventCurrency: false,
                onBack: onBack
            )

            ScrollView {

                VStack(spacing: 20) {

                    soundtrackView

                    waveformView

                    playbackStatus

                    statistics

                    sectionDivider

                    playbackControls

                    volumeControls

                    sectionDivider

                    informationButton

                    errorSection
                }
                .padding(.vertical, 12)
            }
            .scrollIndicators(.hidden)
            .defaultScrollAnchor(.center)

            GameFooter()
        }
        .foregroundStyle(Color.appWhite)
        .background(Color.black.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .tint(.appBlue)
    }

    // MARK: - Soundtrack

    private var soundtrackView: some View {

        VStack(spacing: 12) {

            BrandLogoShape()
                .fill(brandGradient)
                .frame(width: 90, height: 90)
                .accessibilityHidden(true)

            Text(
                music.currentTrack?.name.uppercased()
                    ?? "SOUNDTRACK"
            )
            .font(.system(size: 28, weight: .black))
            .italic()
            .multilineTextAlignment(.center)

            trackSelector

            Text("ORIGINAL PROCEDURAL SOUNDTRACK")
                .font(.caption2.weight(.heavy))
                .tracking(2)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Track Selector

    private var trackSelector: some View {

        Button {

            showTrackSelector = true

        } label: {

            HStack(spacing: 8) {

                Text(
                    music.currentTrack?.style.uppercased()
                        ?? "SELECT SOUNDTRACK"
                )
                .font(.caption.weight(.heavy))

                Image(systemName: "chevron.down")
                    .font(.caption2.bold())
            }
            .foregroundStyle(Color.appBlue)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(music.isGenerating)
        .accessibilityLabel("Select soundtrack")
        .popover(isPresented: $showTrackSelector) {

            trackSelectorContent
                .presentationCompactAdaptation(.popover)
                .preferredColorScheme(.dark)
        }
    }

    private var trackSelectorContent: some View {

        VStack(alignment: .leading, spacing: 12) {

            sectionTitle("SELECT SOUNDTRACK")
                .padding(.horizontal)
                .padding(.top)

            List {

                ForEach(music.tracks) { track in

                    Button {

                        music.select(track.id)
                        showTrackSelector = false

                    } label: {

                        HStack(spacing: 12) {

                            Image(systemName: "music.note")
                                .font(.title3)
                                .foregroundStyle(Color.appBlue)

                            VStack(alignment: .leading, spacing: 4) {

                                Text(track.name.uppercased())
                                    .font(.subheadline.weight(.heavy))
                                    .italic()

                                Text(track.style)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            if music.selectedID == track.id {

                                Image(systemName: "checkmark")
                                    .foregroundStyle(Color.appBlue)
                            }
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(
                        music.selectedID == track.id
                            ? .isSelected
                            : []
                    )
                }
            }
            .listStyle(.plain)
        }
        .frame(width: 280, height: 300)
    }

    // MARK: - Waveform

    private var waveformView: some View {

        TimelineView(
            .animation(
                minimumInterval: 1.0 / 30.0,
                paused: !music.isPlaying
                    || music.isMuted
                    || music.volume == 0
                    || reduceMotion
            )
        ) { timeline in

            Canvas { context, size in

                let barCount = 48
                let spacing: CGFloat = 2

                let barWidth = max(
                    1,
                    (size.width
                        - CGFloat(barCount - 1) * spacing) / CGFloat(barCount)
                )

                let time = timeline.date
                    .timeIntervalSinceReferenceDate

                let isActive =
                    music.isPlaying
                    && !music.isMuted
                    && music.volume > 0

                for index in 0..<barCount {

                    let phase = Double(index) * 0.42

                    let motion =
                        reduceMotion
                        ? 0
                        : time * 5

                    let amplitude =
                        isActive
                        ? abs(
                            sin(phase + motion)
                                * cos(phase * 1.7 - motion * 0.8)
                        )
                        : 0.04

                    let height = max(
                        3,
                        size.height
                            * CGFloat(amplitude)
                            * CGFloat(music.volume)
                    )

                    let rect = CGRect(
                        x: CGFloat(index) * (barWidth + spacing),
                        y: (size.height - height) / 2,
                        width: barWidth,
                        height: height
                    )

                    let path = Path(
                        roundedRect: rect,
                        cornerRadius: barWidth / 2
                    )

                    let color: Color =
                        index.isMultiple(of: 3)
                        ? .appWhite
                        : .appBlue

                    context.fill(
                        path,
                        with: .color(
                            color.opacity(isActive ? 1 : 0.25)
                        )
                    )
                }
            }
        }
        .frame(height: 60)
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
                .font(.caption2.weight(.heavy))
                .tracking(2)
                .foregroundStyle(statusColor)
        }
        .animation(
            reduceMotion ? nil : .easeInOut(duration: 0.2),
            value: statusText
        )
        .accessibilityElement(children: .combine)
    }

    // MARK: - Statistics

    private var statistics: some View {

        HStack {

            statistic(
                Int(music.bpm).formatted(),
                title: "BPM"
            )

            statistic(
                music.duration.formatted(
                    .number.precision(.fractionLength(1))
                ),
                title: "SECONDS"
            )

            statistic(
                (music.sampleRate / 1000).formatted(
                    .number.precision(.fractionLength(1))
                ),
                title: "kHz"
            )
        }
    }

    private func statistic(
        _ value: String,
        title: String
    ) -> some View {

        VStack(spacing: 4) {

            Text(value)
                .font(.title2.weight(.black))
                .italic()
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)

            Text(title)
                .font(.caption2.weight(.medium))
                .tracking(1)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Playback Controls

    private var playbackControls: some View {

        HStack(spacing: 24) {

            controlButton(
                icon: "arrow.counterclockwise",
                label: "Restart"
            ) {
                music.restart()
            }

            Button {

                music.togglePlayback()

            } label: {

                Group {

                    if music.isGenerating {

                        ProgressView()
                            .tint(.white)

                    } else {

                        Image(
                            systemName: music.isPlaying
                                ? "stop.fill"
                                : "play.fill"
                        )
                        .font(.title.weight(.bold))
                    }
                }
                .foregroundStyle(.white)
                .frame(width: 64, height: 64)
                .background(Color.appBlue, in: Circle())
            }
            .accessibilityLabel(
                music.isPlaying ? "Stop music" : "Play music"
            )

            controlButton(
                icon: music.isMuted
                    ? "speaker.slash.fill"
                    : "speaker.wave.2.fill",
                label: music.isMuted ? "Unmute" : "Mute"
            ) {
                music.toggleMute()
            }
            .foregroundStyle(
                music.isMuted ? Color.orange : Color.appWhite
            )
        }
        .buttonStyle(.plain)
        .disabled(music.isGenerating)
        .animation(
            reduceMotion ? nil : .easeInOut(duration: 0.2),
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
                .font(.title3.weight(.semibold))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(label)
    }

    // MARK: - Volume

    private var volumeControls: some View {

        VStack(spacing: 8) {

            HStack {

                sectionTitle("MASTER VOLUME")

                Spacer()

                Text(
                    music.volume.formatted(
                        .percent.precision(.fractionLength(0))
                    )
                )
                .font(.subheadline.weight(.heavy))
                .monospacedDigit()
                .foregroundStyle(Color.appBlue)
            }

            HStack(spacing: 12) {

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
                .accessibilityLabel("Master volume")

                Image(systemName: "speaker.wave.3.fill")
                    .foregroundStyle(.secondary)
            }

            if music.isMuted {

                Text("Audio is currently muted.")
                    .font(.caption2)
                    .foregroundStyle(.orange)
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )
            }
        }
    }

    // MARK: - Audio Information Button

    private var informationButton: some View {

        Button {

            showAudioInformation = true

        } label: {

            HStack(spacing: 12) {

                Image(systemName: "waveform")
                    .font(.title3)
                    .foregroundStyle(brandGradient)

                VStack(alignment: .leading, spacing: 4) {

                    Text("AUDIO ENGINE")
                        .font(.subheadline.weight(.heavy))
                        .italic()

                    Text("GENERATED WITH SWIFT")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "info.circle")
                    .foregroundStyle(Color.appBlue)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .popover(isPresented: $showAudioInformation) {

            audioInformation
                .presentationCompactAdaptation(.popover)
                .preferredColorScheme(.dark)
        }
    }

    // MARK: - Audio Information

    private var audioInformation: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 12) {

                sectionTitle("AUDIO ENGINE")

                informationRow(
                    "Framework",
                    value: "AVFoundation"
                )

                informationRow(
                    "Generation",
                    value: "Procedural"
                )

                informationRow(
                    "Audio Format",
                    value: "32-bit Float"
                )

                informationRow(
                    "Channels",
                    value: "Mono"
                )

                informationRow(
                    "Beat Count",
                    value: music.beatCount.formatted()
                )

                informationRow(
                    "Buffer Memory",
                    value: bufferMemory
                )

                informationRow(
                    "Loop",
                    value: "Infinite"
                )

                informationRow(
                    "Audio Assets",
                    value: "None"
                )

                Divider()

                instrumentsSection

                Divider()

                Text("GENERATED WITH SWIFT")
                    .font(.caption2.weight(.heavy))
                    .tracking(2)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
            .padding(16)
        }
        .scrollIndicators(.hidden)
        .frame(width: 280, height: 440)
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
                .foregroundStyle(.secondary)

            Spacer(minLength: 8)

            Text(value)
                .fontWeight(.semibold)
                .multilineTextAlignment(.trailing)
        }
        .font(.caption)
        .accessibilityElement(children: .combine)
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

        VStack(alignment: .leading, spacing: 8) {

            sectionTitle("INSTRUMENTS")

            ForEach(instruments) { instrument in

                HStack(spacing: 10) {

                    Image(systemName: instrument.icon)
                        .foregroundStyle(brandGradient)
                        .frame(width: 22)

                    Text(instrument.name)
                        .font(.caption.weight(.heavy))

                    Spacer()

                    Text(instrument.waveform)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(minHeight: 28)
                .accessibilityElement(children: .combine)
            }
        }
    }

    // MARK: - Error

    @ViewBuilder
    private var errorSection: some View {

        if let error = music.errorMessage {

            VStack(alignment: .leading, spacing: 8) {

                Label(
                    "AUDIO ERROR",
                    systemImage: "exclamationmark.triangle"
                )
                .font(.caption.weight(.heavy))
                .foregroundStyle(.red)

                Text(error)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Button("TRY AGAIN") {
                    music.restart()
                }
                .font(.caption.weight(.heavy))
                .buttonStyle(.borderedProminent)
                .disabled(music.isGenerating)
            }
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
        }
    }

    // MARK: - Section Title

    private func sectionTitle(
        _ title: String
    ) -> some View {

        Text(title)
            .font(.caption2.weight(.heavy))
            .tracking(3)
            .foregroundStyle(brandGradient)
    }

    // MARK: - Section Divider

    private var sectionDivider: some View {

        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        Color.appBlue,
                        Color.white.opacity(0.15),
                        Color.clear,
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: 1)
    }
}

// MARK: - Preview

#Preview("Music Studio") {

    GameMusicPreview {
        print("Back")
    }
    .preferredColorScheme(.dark)
}
