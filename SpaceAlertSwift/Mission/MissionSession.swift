//
//  MissionSession.swift
//  SpaceAlert
//

/// A mission that is ready to play: generated, sounds loaded, player set up but not started.
struct MissionSession: Identifiable {
    let player: MissionPlayer
    /// The texts of the mission screen, in the language of the voice.
    let texts: MissionEventText

    var id: ObjectIdentifier { ObjectIdentifier(player) }

    /// Loads the sound lengths of the voice, generates the mission, and sets up the audio and
    /// the player. Throws if the sounds cannot be loaded.
    static func prepare(settings: MissionSettings, voice: VoicePack) async throws -> MissionSession {
        let durations = try await SoundDurations.load(voice: voice)
        var generator = SystemRandomNumberGenerator()
        let mission = MissionGenerator.generate(settings: settings, soundDuration: durations.duration(of:),
                                                using: &generator)
        let output = try AVMissionAudioOutput(voice: voice)
        try await output.preload(for: mission)
        let player = MissionPlayer(mission: mission, clock: ContinuousMissionClock(), output: output)
        return MissionSession(player: player, texts: .forLanguage(voice.textLanguage))
    }
}
