//
//  SoundSampleTests.swift
//  SpaceAlertSwiftTests
//

import Foundation
import Testing
@testable import SpaceAlertSwift

struct SoundSampleTests {

    /// Sequences as in the original About screen.
    @Test(arguments: [
        (SoundSample.threat, ["time_t_plus_3", "threat", "zone_blue", "repeat", "time_t_plus_3", "threat", "zone_blue"]),
        (.phaseEnds, ["first_phase_ends", "second_phase_begins"]),
        (.incomingData, ["incoming_data"]),
        (.dataTransfer, ["data_transfer"]),
        (.communicationsDown, ["communications_down", "white_noise", "communications_restored"]),
    ])
    func cuesMatchTheOriginal(_ sample: SoundSample, _ fileNames: [String]) {
        #expect(sample.cues.map(\.fileName) == fileNames)
    }

    @Test func onlyWhiteNoiseSkipsItsStart() {
        #expect(SoundSample.startOffset(of: .whiteNoise) == .seconds(14))
        #expect(SoundSample.startOffset(of: .communicationsDown) == .zero)
    }

    /// Every voice can play every sample, with the default voice filling gaps.
    @Test(arguments: VoicePack.allCases)
    func everySampleHasRecordings(_ voice: VoicePack) {
        for cue in SoundSample.allCases.flatMap(\.cues) {
            #expect(voice.url(for: cue) != nil, "\(cue.fileName) in \(voice.directoryName)")
        }
    }
}
