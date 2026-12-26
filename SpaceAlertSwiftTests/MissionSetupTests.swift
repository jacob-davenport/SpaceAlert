//
//  MissionSetupTests.swift
//  SpaceAlertSwiftTests
//

import Foundation
import Testing
@testable import SpaceAlertSwift

@MainActor
struct MissionSetupTests {

    /// A fresh, empty defaults domain per test.
    private func makeDefaults() throws -> UserDefaults {
        try #require(UserDefaults(suiteName: "MissionSetupTests.\(UUID().uuidString)"))
    }

    @Test func startsWithStandardMissionFor5PlayersAndDefaultVoice() throws {
        let setup = MissionSetup(defaults: try makeDefaults())
        #expect(setup.preset == .standard5Players)
        #expect(setup.settings == MissionPreset.standard5Players.settings)
        #expect(setup.voice == .englishSimone)
    }

    @Test(arguments: MissionPreset.allCases)
    func choosingAPresetSetsAllValues(_ preset: MissionPreset) throws {
        let setup = MissionSetup(defaults: try makeDefaults())
        setup.preset = preset
        #expect(setup.settings == preset.settings)
        #expect(setup.preset == preset)
    }

    @Test func choosingCustomKeepsTheValues() throws {
        let setup = MissionSetup(defaults: try makeDefaults())
        setup.preset = .advanced4Players
        setup.preset = nil
        #expect(setup.settings == MissionPreset.advanced4Players.settings)
    }

    @Test func changingAValueSwitchesToCustom() throws {
        let changes: [(MissionSetup) -> Void] = [
            { $0.missionLength = 12 },
            { $0.threatLevel = 9 },
            { $0.incomingData = 3 },
            { $0.dataTransfer = 4 },
            { $0.communicationsDown = 30 },
        ]
        for change in changes {
            let setup = MissionSetup(defaults: try makeDefaults())
            change(setup)
            #expect(setup.preset == nil)
        }
    }

    @Test func matchingAPresetByHandStaysCustom() throws {
        let setup = MissionSetup(defaults: try makeDefaults())
        setup.threatLevel = 7
        #expect(setup.settings == MissionPreset.standard4Players.settings)
        #expect(setup.preset == nil)
    }

    @Test func shorteningTheMissionLowersTheThreatLevelTo4() throws {
        let setup = MissionSetup(defaults: try makeDefaults())
        setup.missionLength = 8
        #expect(setup.threatLevel == 4)
        #expect(setup.threatLevelRange == 1...4)
    }

    @Test func lengtheningTheMissionAgainKeepsThreatLevel4() throws {
        let setup = MissionSetup(defaults: try makeDefaults())
        setup.missionLength = 8
        setup.missionLength = 10
        #expect(setup.threatLevel == 4)
        #expect(setup.threatLevelRange == 1...16)
    }

    @Test func threatLevelIsAtMost4InShortMissions() throws {
        let setup = MissionSetup(defaults: try makeDefaults())
        setup.preset = .training
        setup.threatLevel = 6
        #expect(setup.threatLevel == 4)
    }

    @Test func threatLevelIsNotCappedAtLength9() throws {
        let setup = MissionSetup(defaults: try makeDefaults())
        setup.missionLength = 9
        #expect(setup.threatLevel == 8)
    }

    @Test func restoresCustomSettingsAndVoice() throws {
        let defaults = try makeDefaults()
        let first = MissionSetup(defaults: defaults)
        first.missionLength = 12
        first.communicationsDown = 33
        first.voice = .germanClaudia

        let second = MissionSetup(defaults: defaults)
        #expect(second.preset == nil)
        #expect(second.missionLength == 12)
        #expect(second.communicationsDown == 33)
        #expect(second.voice == .germanClaudia)
    }

    @Test func restoresPreset() throws {
        let defaults = try makeDefaults()
        MissionSetup(defaults: defaults).preset = .loneWolf

        let second = MissionSetup(defaults: defaults)
        #expect(second.preset == .loneWolf)
        #expect(second.settings == MissionPreset.loneWolf.settings)
    }

    @Test func ignoresInvalidStoredValues() throws {
        let defaults = try makeDefaults()
        defaults.set("not a preset", forKey: "setup.preset")
        defaults.set(99, forKey: "setup.missionLength")
        defaults.set("Klingon -- Worf", forKey: "setup.voice")

        let setup = MissionSetup(defaults: defaults)
        #expect(setup.preset == nil)
        #expect(setup.missionLength == 14)
        #expect(setup.voice == .default)
    }
}
