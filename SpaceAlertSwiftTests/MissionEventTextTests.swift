//
//  MissionEventTextTests.swift
//  SpaceAlertSwiftTests
//

import Testing
@testable import SpaceAlertSwift

struct MissionEventTextTests {

    @Test(arguments: [
        (VoicePack.englishSimone, MissionTextLanguage.english),
        (.englishOriginal, .english),
        (.swedishSimon, .english),
        (.frenchPhilippe, .french),
        (.germanClaudia, .german),
        (.germanOriginal, .german),
        (.spanishJuanlu, .spanish),
        (.italianTheGoblin, .italian),
        (.czechAles, .czech),
        (.czechOriginal, .czech),
        (.russianArtem, .russian),
    ])
    func voiceDecidesTheLanguage(_ voice: VoicePack, _ language: MissionTextLanguage) {
        #expect(voice.textLanguage == language)
    }

    @Test func englishTextsMatchTheOriginal() {
        let texts = MissionEventText.english
        #expect(texts.text(for: .firstPhaseBegins) == "Begin first phase")
        #expect(texts.text(for: .operationEnded) == "Operation has ended")
        #expect(texts.text(for: .communicationsDown) == "Communications system down")
        #expect(texts.text(for: .dataTransferComplete) == "Data transfer complete")
    }

    /// Threat texts as the original assembles them, one per language and kind of zone.
    @Test(arguments: [
        (MissionTextLanguage.english, Threat(turn: 3, isSerious: false, zone: .red), "T+3 Threat zone red"),
        (.english, Threat(turn: 5, isSerious: true, zone: .blue), "T+5 Serious threat zone blue"),
        (.english, Threat(turn: 2, isSerious: false, zone: .internal), "T+2 Internal threat"),
        (.english, Threat(turn: 6, isSerious: true, zone: .internal), "T+6 Serious internal threat"),
        (.german, Threat(turn: 1, isSerious: false, zone: .white), "T+1 Bedrohung Zone Weiss"),
        (.french, Threat(turn: 4, isSerious: true, zone: .red), "T+4 Menace sérieuse zone rouge"),
        (.spanish, Threat(turn: 7, isSerious: false, zone: .blue), "T+7 Amenaza zona azul"),
        (.italian, Threat(turn: 8, isSerious: true, zone: .white), "T+8 Minaccia grave zona bianca"),
        (.czech, Threat(turn: 2, isSerious: false, zone: .red), "T+2 Ohrožení v červené zóně"),
        (.russian, Threat(turn: 3, isSerious: false, zone: .blue), "T+3 Угроза синий сектор"),
        (.russian, Threat(turn: 1, isSerious: true, zone: .internal), "T+1 Серьезная внутренняя угроза"),
    ])
    func threatTexts(_ language: MissionTextLanguage, _ threat: Threat, _ expected: String) {
        #expect(MissionEventText.forLanguage(language).text(for: .threat(threat)) == expected)
    }

    @Test(arguments: [MissionTextLanguage.english, .french, .german, .spanish, .italian, .czech, .russian])
    func everyEventHasAText(_ language: MissionTextLanguage) {
        let texts = MissionEventText.forLanguage(language)
        let kinds: [MissionEventKind] = [
            .firstPhaseBegins, .firstPhaseEndsIn1Minute, .firstPhaseEndsIn20Seconds, .firstPhaseEndsIn7Seconds,
            .secondPhaseBegins, .secondPhaseEndsIn1Minute, .secondPhaseEndsIn20Seconds, .secondPhaseEndsIn7Seconds,
            .thirdPhaseBegins, .operationEndsIn1Minute, .operationEndsIn20Seconds, .operationEndsIn7Seconds,
            .operationEnded, .incomingData, .dataTransfer, .dataTransferComplete,
            .communicationsDown, .communicationsRestored,
        ]
        for kind in kinds {
            #expect(!texts.text(for: kind).isEmpty, "\(kind)")
        }
    }
}
