//
//  MissionSetup.swift
//  SpaceAlert
//

import Foundation
import Observation

/// The state of the Setup screen: mission settings, the selected mission type and the voice.
///
/// Rules:
/// - Choosing a preset sets all five values. Choosing "Custom" (`preset == nil`) changes nothing.
/// - Changing any single value switches the mission type to "Custom", even if the values
///   then match a preset.
/// - In short missions the threat level is at most 4. Shortening the mission lowers it to 4;
///   lengthening the mission again does not raise it back.
///
/// Every change is saved to `defaults` and restored on the next launch.
@Observable
final class MissionSetup {

    static let defaultPreset = MissionPreset.standard5Players

    private(set) var settings: MissionSettings {
        didSet { save() }
    }

    /// The selected mission type; `nil` means "Custom".
    var preset: MissionPreset? {
        didSet {
            if let preset {
                settings = Self.capped(preset.settings)
            }
            save()
        }
    }

    var voice: VoicePack {
        didSet { save() }
    }

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        let stored = defaults.string(forKey: Key.preset)
        preset = stored.map { MissionPreset(rawValue: $0) } ?? Self.defaultPreset

        let fallback = Self.defaultPreset.settings
        func value(_ key: String, _ fallbackValue: Int) -> Int {
            defaults.object(forKey: key) as? Int ?? fallbackValue
        }
        // `MissionSettings` clamps stored values that are out of range.
        settings = Self.capped(MissionSettings(
            missionLength: value(Key.missionLength, fallback.missionLength),
            threatLevel: value(Key.threatLevel, fallback.threatLevel),
            incomingData: value(Key.incomingData, fallback.incomingData),
            dataTransfer: value(Key.dataTransfer, fallback.dataTransfer),
            communicationsDown: value(Key.communicationsDown, fallback.communicationsDown)
        ))

        voice = defaults.string(forKey: Key.voice).flatMap(VoicePack.init(rawValue:)) ?? .default
    }

    // MARK: Single values

    var missionLength: Int {
        get { settings.missionLength }
        set { edit(missionLength: newValue) }
    }

    var threatLevel: Int {
        get { settings.threatLevel }
        set { edit(threatLevel: newValue) }
    }

    var incomingData: Int {
        get { settings.incomingData }
        set { edit(incomingData: newValue) }
    }

    var dataTransfer: Int {
        get { settings.dataTransfer }
        set { edit(dataTransfer: newValue) }
    }

    var communicationsDown: Int {
        get { settings.communicationsDown }
        set { edit(communicationsDown: newValue) }
    }

    /// The threat levels the user can choose for the current mission length.
    var threatLevelRange: ClosedRange<Int> {
        let range = MissionSettings.threatLevelRange
        return settings.isShort
            ? range.lowerBound...MissionSettings.maximumShortMissionThreatLevel
            : range
    }

    // MARK: Private

    private func edit(missionLength: Int? = nil, threatLevel: Int? = nil, incomingData: Int? = nil,
                      dataTransfer: Int? = nil, communicationsDown: Int? = nil) {
        settings = Self.capped(MissionSettings(
            missionLength: missionLength ?? settings.missionLength,
            threatLevel: threatLevel ?? settings.threatLevel,
            incomingData: incomingData ?? settings.incomingData,
            dataTransfer: dataTransfer ?? settings.dataTransfer,
            communicationsDown: communicationsDown ?? settings.communicationsDown
        ))
        preset = nil
    }

    /// Lowers the threat level to 4 in short missions.
    private static func capped(_ settings: MissionSettings) -> MissionSettings {
        guard settings.isShort, settings.threatLevel > MissionSettings.maximumShortMissionThreatLevel else {
            return settings
        }
        return MissionSettings(
            missionLength: settings.missionLength,
            threatLevel: MissionSettings.maximumShortMissionThreatLevel,
            incomingData: settings.incomingData,
            dataTransfer: settings.dataTransfer,
            communicationsDown: settings.communicationsDown
        )
    }

    private func save() {
        defaults.set(preset?.rawValue ?? Key.customPreset, forKey: Key.preset)
        defaults.set(settings.missionLength, forKey: Key.missionLength)
        defaults.set(settings.threatLevel, forKey: Key.threatLevel)
        defaults.set(settings.incomingData, forKey: Key.incomingData)
        defaults.set(settings.dataTransfer, forKey: Key.dataTransfer)
        defaults.set(settings.communicationsDown, forKey: Key.communicationsDown)
        defaults.set(voice.rawValue, forKey: Key.voice)
    }

    private enum Key {
        static let preset = "setup.preset"
        /// Stored for "Custom", so it is not mistaken for "nothing stored yet".
        static let customPreset = "custom"
        static let missionLength = "setup.missionLength"
        static let threatLevel = "setup.threatLevel"
        static let incomingData = "setup.incomingData"
        static let dataTransfer = "setup.dataTransfer"
        static let communicationsDown = "setup.communicationsDown"
        static let voice = "setup.voice"
    }
}
