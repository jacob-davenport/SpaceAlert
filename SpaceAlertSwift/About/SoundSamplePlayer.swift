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

    private static let logger = Logger(subsystem: "SpaceAlertSwift", category: "Audio")

    private let bundle: Bundle
    /// The players of the sample that is playing. Kept so they are not released while playing.
    private var players: [AVAudioPlayer] = []

    init(bundle: Bundle = .main) {
        self.bundle = bundle
    }

    func play(_ sample: SoundSample, voice: VoicePack) {
        stop()
        do {
            // Same category as the mission, so samples play with the ring/silent switch on silent.
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback)
            try session.setActive(true)
        } catch {
            Self.logger.error("Cannot activate the audio session: \(error, privacy: .public)")
        }

        players = sample.cues.compactMap { cue in
            guard let url = voice.url(for: cue, in: bundle) else {
                Self.logger.error("No recording of \(cue.fileName, privacy: .public) in \(voice.directoryName, privacy: .public)")
                return nil
            }
            do {
                let player = try AVAudioPlayer(contentsOf: url)
                player.currentTime = SoundSample.startOffset(of: cue) / .seconds(1)
                player.prepareToPlay()
                return player
            } catch {
                Self.logger.error("Cannot load \(url.lastPathComponent, privacy: .public): \(error, privacy: .public)")
                return nil
            }
        }

        guard var startTime = players.first?.deviceCurrentTime else { return }
        for player in players {
            let remaining = player.duration - player.currentTime
            player.play(atTime: startTime)
            startTime += remaining
        }
    }

    func stop() {
        players.forEach { $0.stop() }
        players = []
    }
}
