//
//  SoundSamplePlayer.swift
//  SpaceAlert
//

import AVFAudio
import os

/// Plays a `SoundSample` in a given voice. Starting a sample stops the one that is playing.
///
/// All recordings of a sample are scheduled up front on the device clock, so they follow each
/// other without gaps.
final class SoundSamplePlayer {

    private nonisolated static let logger = Logger(subsystem: "SpaceAlertSwift", category: "Audio")

    private let bundle: Bundle
    /// The players of the sample that is playing. Kept so they are not released while playing.
    private var players: [AVAudioPlayer] = []
    /// Prepares the sample that is about to play. Cancelled when another sample starts or on `stop()`.
    private var loadTask: Task<Void, Never>?

    init(bundle: Bundle = .main) {
        self.bundle = bundle
    }

    func play(_ sample: SoundSample, voice: VoicePack) {
        stop()
        let recordings: [Recording] = sample.cues.compactMap { cue in
            guard let url = voice.url(for: cue, in: bundle) else {
                Self.logger.error("No recording of \(cue.fileName, privacy: .public) in \(voice.directoryName, privacy: .public)")
                return nil
            }
            return Recording(url: url, startOffset: SoundSample.startOffset(of: cue) / .seconds(1))
        }

        loadTask = Task {
            let prepared = await Self.prepare(recordings)
            guard !Task.isCancelled else { return }
            players = prepared

            guard var startTime = players.first?.deviceCurrentTime else { return }
            for player in players {
                let remaining = player.duration - player.currentTime
                player.play(atTime: startTime)
                startTime += remaining
            }
        }
    }

    func stop() {
        loadTask?.cancel()
        loadTask = nil
        players.forEach { $0.stop() }
        players = []
    }

    /// A recording file and the position in seconds where playback starts.
    private struct Recording: Sendable {
        let url: URL
        let startOffset: TimeInterval
    }

    /// Activates the audio session and loads the players. Runs off the main thread, because
    /// activating the session (also implicitly through `prepareToPlay()`) can block.
    @concurrent
    private nonisolated static func prepare(_ recordings: [Recording]) async -> sending [AVAudioPlayer] {
        do {
            // Same category as the mission, so samples play with the ring/silent switch on silent.
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback)
            try session.setActive(true)
        } catch {
            logger.error("Cannot activate the audio session: \(error, privacy: .public)")
        }

        return recordings.compactMap { recording in
            do {
                let player = try AVAudioPlayer(contentsOf: recording.url)
                player.currentTime = recording.startOffset
                player.prepareToPlay()
                return player
            } catch {
                logger.error("Cannot load \(recording.url.lastPathComponent, privacy: .public): \(error, privacy: .public)")
                return nil
            }
        }
    }
}
