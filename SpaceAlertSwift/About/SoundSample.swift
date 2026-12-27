//
//  SoundSample.swift
//  SpaceAlert
//

/// Short announcement sequences that let new players hear what to expect during a mission.
/// The case order is the display order.
nonisolated enum SoundSample: CaseIterable, Sendable {
    case threat
    case phaseEnds
    case incomingData
    case dataTransfer
    case communicationsDown

    /// The white noise recording starts with a long lead-in; the sample skips it.
    static let whiteNoiseOffset: Duration = .seconds(14)

    /// The cues, played one after another without gaps.
    var cues: [SoundCue] {
        switch self {
        case .threat:
            [.turn(3), .threat, .zoneBlue, .repeat, .turn(3), .threat, .zoneBlue]
        case .phaseEnds:
            [.firstPhaseEnds, .secondPhaseBegins]
        case .incomingData:
            [.incomingData]
        case .dataTransfer:
            [.dataTransfer]
        case .communicationsDown:
            [.communicationsDown, .whiteNoise, .communicationsRestored]
        }
    }

    /// Where playback of `cue` starts within its recording.
    static func startOffset(of cue: SoundCue) -> Duration {
        cue == .whiteNoise ? whiteNoiseOffset : .zero
    }
}
