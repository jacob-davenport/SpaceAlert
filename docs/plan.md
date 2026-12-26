# Migrationsplan

Stand der Migration und offene Schritte. Erledigte Schritte bleiben als Überblick stehen.

## Erledigt

- Missionsgenerator mit allen Regeln aus der [Spezifikation](missionsgenerator.md)
- Sound-Längen je Stimme aus den echten Aufnahmen
- Missionsplayer: Uhr, Zeitplan, Audioausgabe
- Setup-Bildschirm (`SetupViewController`), siehe unten
- About (`AboutViewController`), siehe unten
- Missionsbildschirm (`RunningViewController` ohne Auswertung), siehe unten

## Setup-Bildschirm

Übernommen wie im Original:

- Ein Missionstyp setzt alle fünf Werte, „Custom Mission“ ändert nichts.
- Jede Änderung eines einzelnen Werts schaltet auf „Custom Mission“, auch wenn die Werte danach einem Missionstyp entsprechen.
- In kurzen Missionen (bis 8 Minuten) ist die Bedrohungsstufe höchstens 4. Wird die Mission verkürzt, sinkt sie auf 4 und steigt beim Verlängern nicht wieder.
- Standard beim ersten Start: Standard Mission, 5 Players, Stimme English – Simone.

Bewusst anders als im Original:

- Kein Schwierigkeitsbonus. Das Original zeigt ihn nur an, er wirkt nicht auf die Mission.
- Einstellungen, Missionstyp und Stimme werden gespeichert und beim nächsten Start wiederhergestellt. Das Original setzt sie bei jedem Start zurück.
- Native Bedienelemente: Stepper für Länge, Bedrohungsstufe, Daten und Transfers, ein Slider für den Funkausfall. Die möglichen Werte sind dieselben wie im Original.
- Missionstyp und Stimme werden in einer eigenen Liste gewählt. „Custom Mission“ steht dort für sich ganz oben, im Original zwischen „Lone Wolf“ und „Training Mission“.
- Die Bedrohungsstufe zeigt das aktuelle Maximum mit an, z. B. „8/16“ oder in kurzen Missionen „3/4“.
- Kein Tab für die Mission. Setup ist der einzige Bildschirm, About öffnet sich als Sheet, die Mission bildschirmfüllend.

## About

Übernommen wie im Original:

- Hinweis auf Autor und Verlag, Links zu Space Alert, The New Frontier und der Seite der App.
- Fünf Hörproben in der gewählten Stimme mit denselben Folgen von Ansagen. Beim Rauschen fehlen wie im Original die ersten 14 Sekunden.
- Eine neue Hörprobe beendet die laufende.

Bewusst anders als im Original:

- Links über `https` statt `http`.
- Hörproben spielen auch bei stummgeschaltetem Telefon, wie die Mission. Schließen des Sheets beendet die Hörprobe.
- About pausiert keine laufende Mission mehr, weil About während der Mission nicht erreichbar ist.

## Missionsbildschirm

Übernommen wie im Original:

- Die Mission startet direkt nach dem Erzeugen, ohne weiteren Tipp.
- Uhr in `m:ss`, aktuelles Ereignis in einer Zeile, darunter das Log mit `m:ss` vor jedem Eintrag, neuester unten.
- Ereignistexte in der Sprache der Stimme, nicht des Geräts: Französisch, Deutsch, Spanisch, Italienisch, Tschechisch, Russisch, alle anderen Stimmen Englisch (auch Schwedisch). Die Tabellen und der Aufbau der Bedrohungstexte („T+3 Threat zone red“) stammen aus dem Original.
- Pause hält Uhr und Sounds an, „Paused“ wird angezeigt. Der Bildschirm bleibt an, solange die Mission läuft.

Bewusst anders als im Original:

- Bildschirmfüllend statt als Tab. Abbrechen und Pause/Fortsetzen sind Schaltflächen unten statt Tabs.
- Abbrechen fragt nach. Im Original bricht ein Tipp auf den Setup-Tab sofort ab.
- Nach „Operation has ended“ bleibt der Bildschirm mit dem ganzen Log stehen, „Close“ führt zum Setup zurück. Das Original startet nach 10 Sekunden die Auswertung und zeigt ab Phase 3 eine Hyperspace-Schaltfläche; beides gehört zur Auswertung (siehe unten).
- Das Log füllt sich von oben. Das Original füllt 100 leere Zeilen vor, damit die ersten Einträge unten stehen.
- Die Mission wird auf dem Setup-Bildschirm vorbereitet: „Start Mission“ zeigt dabei einen Fortschrittsindikator, der Missionsbildschirm öffnet sich erst mit fertiger Mission. Das Original wechselt sofort und zeigt „. . .“ und „preparing mission“; dieser Text entfällt.
- Lassen sich die Sounds nicht laden, erscheint auf dem Setup-Bildschirm eine Meldung.
- Russisch „синий сектор“ mit kyrillischem „с“; das Original hat dort ein lateinisches „c“.
- Nur in Debug-Builds: Eine Schaltfläche oben rechts öffnet die ganze Zeitleiste mit allen Ereignissen und ihren Sounds. Ein Tipp auf ein Ereignis springt dorthin, ein Slider an jede Sekunde (`MissionPlayer.seek(to:)`). Die laufende Ansage bricht dabei ab, alles vor dem Ziel landet ohne Ton im Log.

## Offen

1. **Schwedische Stimme**: die nummerierten Aufnahmen `01.mp3` bis `32.mp3` den Cues zuordnen (TODO in `VoicePack.swift`).

## Offene Entscheidung: Auswertung nach der Mission

Das Original führt nach der Mission Schritt für Schritt durch die Auswertung (`walkThrough`, `nextStep`, `showMultiButton`, `hyperspaceButton`). Bisher ist davon nur die Stimmenwahl (`VoicePack.walkthroughVoice`) übernommen.

Noch nicht entschieden, ob die Auswertung nachgebaut wird. Sie kann auch ganz entfallen. Falls sie nachgebaut wird, zuerst die Logik spezifizieren wie beim Missionsgenerator.
