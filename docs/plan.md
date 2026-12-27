# Migration plan

State of the migration and open steps. Finished steps stay listed as an overview.

## Done

- Mission generator with all rules from the [specification](mission-generator.md)
- Sound lengths per voice from the real recordings
- Mission player: clock, timeline, audio output
- Setup screen (`SetupViewController`), see below
- About (`AboutViewController`), see below
- Mission screen (`RunningViewController` without post-mission walkthrough), see below

## Setup screen

Taken over as in the original:

- A mission type sets all five values, "Custom Mission" changes nothing.
- Every change to a single value switches to "Custom Mission", even if the values then match a mission type.
- In short missions (up to 8 minutes), the threat level is at most 4. If the mission is shortened, it drops to 4 and doesn't go back up when the mission is lengthened.
- Default on first launch: Standard Mission, 5 Players, voice English – Simone.

Intentionally different from the original:

- No difficulty bonus. The original only displays it, it has no effect on the mission.
- Settings, mission type and voice are saved and restored on the next launch. The original resets them on every launch.
- Native controls: steppers for length, threat level, data and transfers, a slider for the communications outage. The possible values are the same as in the original.
- Mission type and voice are picked in a separate list. "Custom Mission" stands on its own at the top there, in the original between "Lone Wolf" and "Training Mission".
- The threat level also shows the current maximum, e.g. "8/16" or in short missions "3/4".
- No tab for the mission. Setup is the only screen, About opens as a sheet, the mission full screen.

## About

Taken over as in the original:

- Note on the author and publisher, links to Space Alert, The New Frontier and the app's page.
- Five sound samples in the chosen voice with the same sequences of announcements. As in the original, the static is missing its first 14 seconds.
- A new sound sample stops the one that is playing.

Intentionally different from the original:

- Links use `https` instead of `http`.
- Sound samples also play when the phone is muted, like the mission. Closing the sheet stops the sound sample.
- About no longer pauses a running mission, because About can't be reached during the mission.

## Mission screen

Taken over as in the original:

- The mission starts right after it is generated, without another tap.
- Clock in `m:ss`, current event in one line, below it the log with `m:ss` before each entry, newest at the bottom.
- Event texts in the language of the voice, not of the device: French, German, Spanish, Italian, Czech, Russian, all other voices English (including Swedish). The tables and the structure of the threat texts ("T+3 Threat zone red") come from the original.
- Pause stops the clock and sounds, "Paused" is shown. The screen stays on while the mission is running.

Intentionally different from the original:

- Full screen instead of a tab. Abort and Pause/Resume are buttons at the bottom instead of tabs.
- Abort asks for confirmation. In the original, a tap on the Setup tab aborts at once.
- After "Operation has ended", the screen stays with the whole log, "Close" goes back to Setup. The original starts the post-mission walkthrough after 10 seconds and shows a hyperspace button from phase 3; both belong to the post-mission walkthrough (see below).
- The log fills from the top. The original pre-fills 100 empty rows so the first entries are at the bottom.
- The mission is prepared on the Setup screen: "Start Mission" shows a progress indicator meanwhile, and the mission screen only opens once the mission is ready. The original switches at once and shows ". . ." and "preparing mission"; this text is dropped.
- If the sounds can't be loaded, a message appears on the Setup screen.
- Russian "синий сектор" with Cyrillic "с"; the original has a Latin "c" there.
- Debug builds only: a button at the top right opens the whole timeline with all events and their sounds. A tap on an event jumps there, a slider to any second (`MissionPlayer.seek(to:)`). The playing announcement is cut off, everything before the target goes into the log without sound.

## Open

1. **Swedish voice**: map the numbered recordings `01.mp3` to `32.mp3` to the cues (TODO in `VoicePack.swift`).

## Open decision: post-mission walkthrough

After the mission, the original guides step by step through the post-mission walkthrough (`walkThrough`, `nextStep`, `showMultiButton`, `hyperspaceButton`). So far only the voice choice (`VoicePack.walkthroughVoice`) has been taken over.

Not yet decided whether the post-mission walkthrough will be rebuilt. It may also be dropped entirely. If it is rebuilt, first specify the logic, as with the mission generator.
