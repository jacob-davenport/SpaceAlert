//
//  MissionEventText.swift
//  SpaceAlert
//

/// The language of the texts on the mission screen. It follows the voice, not the device, so
/// players read the same language they hear.
nonisolated enum MissionTextLanguage: Sendable {
    case english, french, german, spanish, italian, czech, russian
}

extension VoicePack {
    /// Voices without their own texts, such as Swedish, show English.
    nonisolated var textLanguage: MissionTextLanguage {
        switch self {
        case .englishSimone, .englishOriginal, .swedishSimon: .english
        case .frenchPhilippe: .french
        case .germanClaudia, .germanOriginal: .german
        case .spanishJuanlu: .spanish
        case .italianTheGoblin: .italian
        case .czechAles, .czechOriginal: .czech
        case .russianArtem: .russian
        }
    }
}

/// The texts of the mission screen in one language.
nonisolated struct MissionEventText: Sendable {

    private let firstPhaseBegins: String
    private let firstPhaseEndsIn1Minute: String
    private let firstPhaseEndsIn20Seconds: String
    private let firstPhaseEndsIn7Seconds: String
    private let secondPhaseBegins: String
    private let secondPhaseEndsIn1Minute: String
    private let secondPhaseEndsIn20Seconds: String
    private let secondPhaseEndsIn7Seconds: String
    private let thirdPhaseBegins: String
    private let operationEndsIn1Minute: String
    private let operationEndsIn20Seconds: String
    private let operationEndsIn7Seconds: String
    private let operationEnded: String
    private let incomingData: String
    private let dataTransfer: String
    private let dataTransferComplete: String
    private let communicationsDown: String
    private let communicationsRestored: String

    private let internalThreat: String
    private let seriousInternalThreat: String
    /// Ends with a space; the zone follows.
    private let threat: String
    /// Ends with a space; the zone follows.
    private let seriousThreat: String
    /// Comes between the threat and the zone name, for example "zone ".
    private let zonePrefix: String
    private let white: String
    private let red: String
    private let blue: String

    /// The text for `kind`. Threats start with their turn, for example "T+3 Threat zone red".
    func text(for kind: MissionEventKind) -> String {
        switch kind {
        case .firstPhaseBegins: firstPhaseBegins
        case .firstPhaseEndsIn1Minute: firstPhaseEndsIn1Minute
        case .firstPhaseEndsIn20Seconds: firstPhaseEndsIn20Seconds
        case .firstPhaseEndsIn7Seconds: firstPhaseEndsIn7Seconds
        case .secondPhaseBegins: secondPhaseBegins
        case .secondPhaseEndsIn1Minute: secondPhaseEndsIn1Minute
        case .secondPhaseEndsIn20Seconds: secondPhaseEndsIn20Seconds
        case .secondPhaseEndsIn7Seconds: secondPhaseEndsIn7Seconds
        case .thirdPhaseBegins: thirdPhaseBegins
        case .operationEndsIn1Minute: operationEndsIn1Minute
        case .operationEndsIn20Seconds: operationEndsIn20Seconds
        case .operationEndsIn7Seconds: operationEndsIn7Seconds
        case .operationEnded: operationEnded
        case .threat(let threat): "T+\(threat.turn) " + text(for: threat)
        case .incomingData: incomingData
        case .dataTransfer: dataTransfer
        case .dataTransferComplete: dataTransferComplete
        case .communicationsDown: communicationsDown
        case .communicationsRestored: communicationsRestored
        }
    }

    private func text(for threat: Threat) -> String {
        let zone: String
        switch threat.zone {
        case .internal: return threat.isSerious ? seriousInternalThreat : internalThreat
        case .white: zone = white
        case .red: zone = red
        case .blue: zone = blue
        }
        return (threat.isSerious ? seriousThreat : self.threat) + zonePrefix + zone
    }

    // MARK: Tables

    static func forLanguage(_ language: MissionTextLanguage) -> MissionEventText {
        switch language {
        case .english: english
        case .french: french
        case .german: german
        case .spanish: spanish
        case .italian: italian
        case .czech: czech
        case .russian: russian
        }
    }

    static let english = MissionEventText(
        firstPhaseBegins: "Begin first phase",
        firstPhaseEndsIn1Minute: "First phase ends in 1 minute",
        firstPhaseEndsIn20Seconds: "First phase ends in 20 seconds",
        firstPhaseEndsIn7Seconds: "First phase ends in 7 seconds",
        secondPhaseBegins: "Begin second phase",
        secondPhaseEndsIn1Minute: "Second phase ends in 1 minute",
        secondPhaseEndsIn20Seconds: "Second phase ends in 20 seconds",
        secondPhaseEndsIn7Seconds: "Second phase ends in 7 seconds",
        thirdPhaseBegins: "Begin third phase",
        operationEndsIn1Minute: "Operation ends in 1 minute",
        operationEndsIn20Seconds: "Operation ends in 20 seconds",
        operationEndsIn7Seconds: "Operation ends in 7 seconds",
        operationEnded: "Operation has ended",
        incomingData: "Incoming data",
        dataTransfer: "Data transfer",
        dataTransferComplete: "Data transfer complete",
        communicationsDown: "Communications system down",
        communicationsRestored: "Communications restored",
        internalThreat: "Internal threat",
        seriousInternalThreat: "Serious internal threat",
        threat: "Threat ",
        seriousThreat: "Serious threat ",
        zonePrefix: "zone ",
        white: "white",
        red: "red",
        blue: "blue"
    )

    static let french = MissionEventText(
        firstPhaseBegins: "Commencez la première phase",
        firstPhaseEndsIn1Minute: "Première phase termine dans 1 minute",
        firstPhaseEndsIn20Seconds: "Première phase termine dans 20 sec.",
        firstPhaseEndsIn7Seconds: "Première phase termine dans 7 sec.",
        secondPhaseBegins: "Début de la seconde phase",
        secondPhaseEndsIn1Minute: "Seconde phase termine dans 1 minute",
        secondPhaseEndsIn20Seconds: "Seconde phase termine dans 20 sec.",
        secondPhaseEndsIn7Seconds: "Seconde phase termine dans 7 sec.",
        thirdPhaseBegins: "Début de la troisième phase",
        operationEndsIn1Minute: "Les opérations terminent dans 1 minute",
        operationEndsIn20Seconds: "Les opérations terminent dans 20 sec.",
        operationEndsIn7Seconds: "Les opérations terminent dans 7 sec.",
        operationEnded: "Mission terminée",
        incomingData: "Données entrantes",
        dataTransfer: "Transfert de données",
        dataTransferComplete: "Transfert de données terminé",
        communicationsDown: "Système de communication en panne",
        communicationsRestored: "Communications rétablies",
        internalThreat: "Menace interne",
        seriousInternalThreat: "Menace interne sérieuse",
        threat: "Menace ",
        seriousThreat: "Menace sérieuse ",
        zonePrefix: "zone ",
        white: "blanche",
        red: "rouge",
        blue: "bleue"
    )

    static let german = MissionEventText(
        firstPhaseBegins: "Starten Sie die 1. Phase",
        firstPhaseEndsIn1Minute: "1. Phase endet in einer Minute",
        firstPhaseEndsIn20Seconds: "1. Phase endet in 20 Sekunden",
        firstPhaseEndsIn7Seconds: "1. Phase endet in 7 Sekunden",
        secondPhaseBegins: "Mit 2. Phase beginnen",
        secondPhaseEndsIn1Minute: "2. Phase endet in einer Minute",
        secondPhaseEndsIn20Seconds: "2. Phase endet in 20 Sekunden",
        secondPhaseEndsIn7Seconds: "2. Phase endet in 7 Sekunden",
        thirdPhaseBegins: "Mit 3. Phase beginnen",
        operationEndsIn1Minute: "Operation endet in einer Minute",
        operationEndsIn20Seconds: "Operation endet in 20 Sekunden",
        operationEndsIn7Seconds: "Operation endet in 7 Sekunden",
        operationEnded: "Mission beendet",
        incomingData: "Eingehende Daten",
        dataTransfer: "Datenübertragung",
        dataTransferComplete: "Datenübertragung beendet",
        communicationsDown: "Kommunikation ausgefallen",
        communicationsRestored: "Kommunikation wiederhergestellt",
        internalThreat: "Interne Bedrohung",
        seriousInternalThreat: "Ernsthafte interne Bedrohung",
        threat: "Bedrohung ",
        seriousThreat: "Ernsthafte Bedrohung ",
        zonePrefix: "Zone ",
        white: "Weiss",
        red: "Rot",
        blue: "Blau"
    )

    static let spanish = MissionEventText(
        firstPhaseBegins: "Inicia la primera fase",
        firstPhaseEndsIn1Minute: "La primera fase acabará en un minuto",
        firstPhaseEndsIn20Seconds: "La primera fase acabará en 20 seg",
        firstPhaseEndsIn7Seconds: "La primera fase acabará en 7 seg",
        secondPhaseBegins: "Inicia la segunda fase",
        secondPhaseEndsIn1Minute: "La segunda fase acabará en un minuto",
        secondPhaseEndsIn20Seconds: "La segunda fase acabará en 20 seg",
        secondPhaseEndsIn7Seconds: "La segunda fase acabará en 7 seg",
        thirdPhaseBegins: "Inicia la tercera fase",
        operationEndsIn1Minute: "La operación acabará en un minuto",
        operationEndsIn20Seconds: "La operación acabará en 20 seg",
        operationEndsIn7Seconds: "La operación acabará en 7 seg",
        operationEnded: "Ha acabado la operación",
        incomingData: "Recibiendo datos",
        dataTransfer: "Transferencia de datos",
        dataTransferComplete: "Transferencia de datos completada",
        communicationsDown: "Sistema de comunicaciones inactivo",
        communicationsRestored: "Comunicaciones restituidas",
        internalThreat: "Amenaza interna",
        seriousInternalThreat: "Amenaza grave interna",
        threat: "Amenaza ",
        seriousThreat: "Amenaza grave ",
        zonePrefix: "zona ",
        white: "blanca",
        red: "roja",
        blue: "azul"
    )

    static let italian = MissionEventText(
        firstPhaseBegins: "Prego, iniziate la prima fase",
        firstPhaseEndsIn1Minute: "Fine prima fase tra un minuto",
        firstPhaseEndsIn20Seconds: "Fine prima fase tra 20 secondi",
        firstPhaseEndsIn7Seconds: "Fine prima fase tra 7 secondi",
        secondPhaseBegins: "Prego, iniziate la seconda fase",
        secondPhaseEndsIn1Minute: "Fine seconda fase tra un minuto",
        secondPhaseEndsIn20Seconds: "Fine seconda fase tra 20 secondi",
        secondPhaseEndsIn7Seconds: "Fine seconda fase tra 7 secondi",
        thirdPhaseBegins: "Prego, iniziate la terza fase",
        operationEndsIn1Minute: "L'operazione termina tra un minuto",
        operationEndsIn20Seconds: "Fine operazione tra 20 secondi",
        operationEndsIn7Seconds: "Fine operazione tra 7 secondi",
        operationEnded: "Missione completata",
        incomingData: "Dati in arrivo",
        dataTransfer: "Trasferimento dati",
        dataTransferComplete: "Trasferimento dati completato",
        communicationsDown: "Malfunzionamento comunicazioni",
        communicationsRestored: "Comunicazioni ripristinate",
        internalThreat: "Minaccia interna",
        seriousInternalThreat: "Minaccia interna grave",
        threat: "Minaccia ",
        seriousThreat: "Minaccia grave ",
        zonePrefix: "zona ",
        white: "bianca",
        red: "rossa",
        blue: "blu"
    )

    static let czech = MissionEventText(
        firstPhaseBegins: "Zahájena první fáze operace",
        firstPhaseEndsIn1Minute: "Konec první fáze za jednu minutu",
        firstPhaseEndsIn20Seconds: "Konec první fáze za dvacet vteřin",
        firstPhaseEndsIn7Seconds: "Konec první fáze za sedm vteřin",
        secondPhaseBegins: "Zahájena druhá fáze",
        secondPhaseEndsIn1Minute: "Konec druhé fáze za jednu minutu",
        secondPhaseEndsIn20Seconds: "Konec druhé fáze za dvacet vteřin",
        secondPhaseEndsIn7Seconds: "Konec druhé fáze za sedm vteřin",
        thirdPhaseBegins: "Zahájena třetí fáze",
        operationEndsIn1Minute: "Konec operace za jednu minutu",
        operationEndsIn20Seconds: "Konec operace za dvacet vteřin",
        operationEndsIn7Seconds: "Konec operace za sedm vteřin",
        operationEnded: "Operace ukončena",
        incomingData: "Příchozí data",
        dataTransfer: "Přenos dat",
        dataTransferComplete: "Přenos dat ukončen",
        communicationsDown: "Ztráta spojení",
        communicationsRestored: "Spojení obnoveno",
        internalThreat: "Vnitřní ohrožení",
        seriousInternalThreat: "Vážné vnitřní ohrožení",
        threat: "Ohrožení ",
        seriousThreat: "Vážné ohrožení ",
        zonePrefix: "v ",
        white: "bílé zóně",
        red: "červené zóně",
        blue: "modré zóně"
    )

    /// Russian puts the zone without a prefix: "Угроза красный сектор".
    static let russian = MissionEventText(
        firstPhaseBegins: "Пожалуйста, начните первую фазу",
        firstPhaseEndsIn1Minute: "Завершение первой фазы через 1 минуту",
        firstPhaseEndsIn20Seconds: "Завершение первой фазы через 20 секунд",
        firstPhaseEndsIn7Seconds: "Завершение первой фазы через 7 секунд",
        secondPhaseBegins: "Начните вторую фазу",
        secondPhaseEndsIn1Minute: "Завершение второй фазы через 1 минуту",
        secondPhaseEndsIn20Seconds: "Завершение второй фазы через 20 секунд",
        secondPhaseEndsIn7Seconds: "Завершение второй фазы через 7 секунд",
        thirdPhaseBegins: "Начните третью фазу",
        operationEndsIn1Minute: "Завершение операции через 1 минуту",
        operationEndsIn20Seconds: "Завершение операции через 20 секунд",
        operationEndsIn7Seconds: "Завершение операции через 7 секунд",
        operationEnded: "Задание завершено",
        incomingData: "Входящие данные",
        dataTransfer: "Передача данных",
        dataTransferComplete: "Передача данных завершена",
        communicationsDown: "Система связи повреждена",
        communicationsRestored: "Связь восстановлена",
        internalThreat: "Внутренняя угроза",
        seriousInternalThreat: "Серьезная внутренняя угроза",
        threat: "Угроза ",
        seriousThreat: "Серьезная угроза ",
        zonePrefix: "",
        white: "белый сектор",
        red: "красный сектор",
        // The original has a Latin "c" at the start of "синий"; this uses the Cyrillic letter.
        blue: "синий сектор"
    )
}
