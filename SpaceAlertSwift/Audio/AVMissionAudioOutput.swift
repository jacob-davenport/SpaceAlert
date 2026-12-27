//
//  AVMissionAudioOutput.swift
//  SpaceAlert
//

import AVFAudio
import Foundation
import os

/// Plays the mission through an `AVAudioEngine` with one `AVAudioPlayerNode` per channel.
///
/// An engine rather than one `AVAudioPlayer` per sound:
/// - The engine runs for the whole mission and plays silence between sounds. To the system the
///   app keeps playing audio, so it is not suspended in the background with the screen locked.
/// - Starting a sound on a node does not touch the audio session. `AVAudioPlayer.play()`
///   activates the session on every start after a `stop()` or a natural end, on the main thread,
///   which can make the UI unresponsive.
///
/// All recordings are decoded up front and converted to one format, because a node plays buffers
/// only in the format it is connected with. The voices mix mono and stereo at 8 to 44.1 kHz.
final class AVMissionAudioOutput: MissionAudioOutput {

    private nonisolated static let logger = Logger(subsystem: "SpaceAlertSwift", category: "Audio")
    private nonisolated static let sampleRate = 44_100.0
    private nonisolated static let channelCount: AVAudioChannelCount = 2

    /// A started sound. The id tells a current completion from one of a replaced sound.
    private struct Playback {
        let id: Int
        let finished: @MainActor () -> Void
    }

    let voice: VoicePack
    private let bundle: Bundle
    private let engine = AVAudioEngine()
    private let announcementNode = AVAudioPlayerNode()
    private let alarmNode = AVAudioPlayerNode()
    /// One decoded recording per cue, created by `preload(for:)` or on first use.
    private var buffers: [SoundCue: AVAudioPCMBuffer] = [:]
    /// The sound on each channel, until it is stopped, replaced or ends by itself.
    private var current: [AudioChannel: Playback] = [:]
    private var paused: Set<AudioChannel> = []
    private var lastPlaybackID = 0

    var systemPaused: (() -> Void)?

    /// Sets up the audio session with the playback category, so sound keeps playing when the
    /// ring/silent switch is set to silent or the screen is locked. `preload(for:)` activates it
    /// and starts the engine.
    init(voice: VoicePack, bundle: Bundle = .main) throws {
        self.voice = voice
        self.bundle = bundle
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playback)

        guard let format = AVAudioFormat(standardFormatWithSampleRate: Self.sampleRate,
                                         channels: Self.channelCount) else {
            throw CocoaError(.featureUnsupported)
        }
        for node in [announcementNode, alarmNode] {
            engine.attach(node)
            engine.connect(node, to: engine.mainMixerNode, format: format)
        }

        NotificationCenter.default.addObserver(self, selector: #selector(sessionWasInterrupted(_:)),
                                               name: AVAudioSession.interruptionNotification, object: session)
        NotificationCenter.default.addObserver(self, selector: #selector(routeDidChange(_:)),
                                               name: AVAudioSession.routeChangeNotification, object: session)
        NotificationCenter.default.addObserver(self, selector: #selector(engineConfigurationDidChange(_:)),
                                               name: .AVAudioEngineConfigurationChange, object: engine)
    }

    /// Decodes every sound of `mission` and all alarm sounds, activates the audio session and
    /// starts the engine. Call before the mission starts. Everything slow runs off the main thread.
    func preload(for mission: Mission) async throws {
        let cues = Set(mission.events.flatMap(\.sounds).map(\.cue))
            .union(SoundCue.phases.map { .redAlert(phase: $0) })
            .subtracting(buffers.keys)
        let recordings: [(cue: SoundCue, url: URL)] = cues.compactMap { cue in
            guard let url = url(for: cue) else { return nil }
            return (cue, url)
        }
        let decoded = await Self.decode(recordings.map(\.url))
        for (recording, buffer) in zip(recordings, decoded) {
            guard let buffer, buffers[recording.cue] == nil else { continue }
            buffers[recording.cue] = buffer
        }
        try await startEngine()
    }

    // MARK: MissionAudioOutput

    func play(_ cue: SoundCue, on channel: AudioChannel, loops: Bool, volume: Double,
              finished: @escaping @MainActor () -> Void) {
        stop(channel)
        guard let buffer = buffer(for: cue) else {
            // Nothing to play; tell the player right away so the alarm is not ducked for nothing.
            finished()
            return
        }
        lastPlaybackID += 1
        let id = lastPlaybackID
        current[channel] = Playback(id: id, finished: finished)

        let node = node(for: channel)
        node.volume = Float(volume)
        node.scheduleBuffer(buffer, at: nil, options: loops ? .loops : [],
                            completionCallbackType: .dataPlayedBack) { [weak self] _ in
            let output = self
            Task { @MainActor in
                output?.soundDidFinish(id, on: channel)
            }
        }
        // While the engine restarts, `startEngine()` starts the node afterwards.
        if engine.isRunning {
            node.play()
        }
    }

    func stop(_ channel: AudioChannel) {
        // Cleared first: `stop()` calls the completion handler, which must find nothing to finish.
        current[channel] = nil
        paused.remove(channel)
        node(for: channel).stop()
    }

    /// Pauses the sound on `channel` unless it has ended. Also works while the engine is stopped
    /// after an interruption, so the sound continues on `resume`.
    func pause(_ channel: AudioChannel) {
        guard current[channel] != nil else { return }
        node(for: channel).pause()
        paused.insert(channel)
    }

    func resume(_ channel: AudioChannel) {
        guard paused.remove(channel) != nil, current[channel] != nil else { return }
        if engine.isRunning {
            node(for: channel).play()
        } else {
            // An interruption stops the engine; `startEngine()` continues the sound once it runs.
            restartEngine()
        }
    }

    func setVolume(_ volume: Double, on channel: AudioChannel) {
        guard current[channel] != nil else { return }
        node(for: channel).volume = Float(volume)
    }

    /// Calls the finish handler, unless the sound was stopped or replaced in the meantime.
    /// A paused sound that ended just before the pause counts as ended too.
    private func soundDidFinish(_ id: Int, on channel: AudioChannel) {
        guard let playback = current[channel], playback.id == id else { return }
        current[channel] = nil
        paused.remove(channel)
        playback.finished()
    }

    // MARK: Engine

    private func node(for channel: AudioChannel) -> AVAudioPlayerNode {
        switch channel {
        case .announcement: announcementNode
        case .alarm: alarmNode
        }
    }

    /// Activates the session and starts the engine off the main thread, then starts every node
    /// that should be playing.
    private func startEngine() async throws {
        try await EngineStarter(engine: engine).start()
        for channel in current.keys where !paused.contains(channel) {
            node(for: channel).play()
        }
    }

    private func restartEngine() {
        Task {
            do {
                try await startEngine()
            } catch {
                Self.logger.error("Cannot start the audio engine: \(error, privacy: .public)")
            }
        }
    }

    /// `AVAudioEngine` is not `Sendable`. Starting it is the only call made off the main thread;
    /// everything else happens on the main actor.
    private nonisolated struct EngineStarter: @unchecked Sendable {
        let engine: AVAudioEngine

        @concurrent
        func start() async throws {
            try AVAudioSession.sharedInstance().setActive(true)
            if !engine.isRunning {
                try engine.start()
            }
        }
    }

    // MARK: System pauses

    /// The system has stopped the sound, for example for a phone call, Siri or an alarm.
    @objc nonisolated private func sessionWasInterrupted(_ notification: Notification) {
        guard let rawType = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
              AVAudioSession.InterruptionType(rawValue: rawType) == .began else { return }
        Task { @MainActor in
            self.systemPaused?()
        }
    }

    /// Headphones or another output were removed. Pause, as Apple recommends, so the mission
    /// does not suddenly play from the speaker.
    @objc nonisolated private func routeDidChange(_ notification: Notification) {
        guard let rawReason = notification.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt,
              AVAudioSession.RouteChangeReason(rawValue: rawReason) == .oldDeviceUnavailable else { return }
        Task { @MainActor in
            self.systemPaused?()
        }
    }

    /// The output hardware changed its sample rate or channel count and the engine stopped.
    /// The nodes keep their connections; the mixer converts to the new format.
    @objc nonisolated private func engineConfigurationDidChange(_ notification: Notification) {
        Task { @MainActor [weak self] in
            self?.restartEngine()
        }
    }

    // MARK: Recordings

    /// Returns the buffer for `cue`, decoding it on the main thread if `preload(for:)` has not.
    private func buffer(for cue: SoundCue) -> AVAudioPCMBuffer? {
        if let buffer = buffers[cue] {
            return buffer
        }
        guard let url = url(for: cue), let buffer = Self.decode(url) else { return nil }
        buffers[cue] = buffer
        return buffer
    }

    private func url(for cue: SoundCue) -> URL? {
        guard let url = voice.url(for: cue, in: bundle) else {
            Self.logger.error("No recording of \(cue.fileName, privacy: .public) in \(self.voice.directoryName, privacy: .public)")
            return nil
        }
        return url
    }

    /// Decodes one buffer per URL off the main thread, `nil` where decoding failed.
    @concurrent
    private nonisolated static func decode(_ urls: [URL]) async -> sending [AVAudioPCMBuffer?] {
        urls.map(decode)
    }

    /// Reads the whole file and converts it to the format the nodes are connected with.
    private nonisolated static func decode(_ url: URL) -> AVAudioPCMBuffer? {
        do {
            let file = try AVAudioFile(forReading: url)
            guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: channelCount),
                  let input = AVAudioPCMBuffer(pcmFormat: file.processingFormat,
                                               frameCapacity: AVAudioFrameCount(file.length)) else {
                throw CocoaError(.featureUnsupported)
            }
            try file.read(into: input)
            if input.format == format {
                return input
            }

            let ratio = format.sampleRate / input.format.sampleRate
            guard let converter = AVAudioConverter(from: input.format, to: format),
                  let output = AVAudioPCMBuffer(
                    pcmFormat: format,
                    frameCapacity: AVAudioFrameCount((Double(input.frameLength) * ratio).rounded(.up)) + 1024) else {
                throw CocoaError(.featureUnsupported)
            }
            var inputGiven = false
            var conversionError: NSError?
            let status = converter.convert(to: output, error: &conversionError) { _, inputStatus in
                if inputGiven {
                    inputStatus.pointee = .endOfStream
                    return nil
                }
                inputGiven = true
                inputStatus.pointee = .haveData
                return input
            }
            if status == .error {
                throw conversionError ?? CocoaError(.featureUnsupported)
            }
            return output
        } catch {
            logger.error("Cannot load \(url.lastPathComponent, privacy: .public): \(error, privacy: .public)")
            return nil
        }
    }
}
