//
//  MissionTimelineView.swift
//  SpaceAlert
//

#if DEBUG
import SwiftUI

/// Debug only: the whole mission with every event and its sounds. Tapping an event jumps there,
/// the slider jumps to any second.
struct MissionTimelineView: View {
    let player: MissionPlayer
    let texts: MissionEventText
    @State private var sliderSeconds: Double = 0
    @State private var isDraggingSlider = false
    @Environment(\.dismiss) private var dismiss

    private var endSeconds: Double {
        Double(player.mission.phases.end.components.seconds)
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                List {
                    Section {
                        scrubber
                    }
                    Section("Events") {
                        ForEach(Array(player.timeline.events.enumerated()), id: \.offset) { index, event in
                            eventRow(event, hasFired: index < player.log.count)
                                .id(index)
                        }
                    }
                }
                .onAppear {
                    sliderSeconds = Double(player.time.components.seconds)
                    let next = player.log.count
                    if next < player.timeline.events.count {
                        proxy.scrollTo(next, anchor: .center)
                    }
                }
            }
            .navigationTitle("Timeline")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var scrubber: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(verbatim: MissionTimeline.clockText(.seconds(Int(sliderSeconds))))
                    .monospacedDigit()
                Spacer()
                Text(verbatim: "\(statusText) · now \(player.clockText)")
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            Slider(value: $sliderSeconds, in: 0...endSeconds, step: 1) { editing in
                isDraggingSlider = editing
                if !editing {
                    player.seek(to: .seconds(Int(sliderSeconds)))
                }
            }
            HStack {
                Button("−10 s") { jump(by: -10) }
                Spacer()
                Button(player.status == .playing ? "Pause" : "Resume") {
                    if player.status == .playing { player.pause() } else { player.resume() }
                }
                Spacer()
                Button("+10 s") { jump(by: 10) }
            }
            .buttonStyle(.bordered)
        }
        .onChange(of: player.time) { _, time in
            if !isDraggingSlider {
                sliderSeconds = Double(time.components.seconds)
            }
        }
    }

    private var statusText: String {
        switch player.status {
        case .ready: "ready"
        case .playing: "playing"
        case .paused: "paused"
        case .finished: "finished"
        }
    }

    private func jump(by seconds: Int) {
        let target = max(0, Int(player.time.components.seconds) + seconds)
        player.seek(to: .seconds(target))
    }

    private func eventRow(_ event: MissionEvent, hasFired: Bool) -> some View {
        Button {
            player.seek(to: event.time)
            dismiss()
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(verbatim: preciseTime(event.time))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: texts.text(for: event.kind))
                    ForEach(Array(event.sounds.enumerated()), id: \.offset) { _, sound in
                        Text(verbatim: soundText(sound))
                            .font(.caption)
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .opacity(hasFired ? 0.5 : 1)
        }
        .tint(.primary)
    }

    /// `m:ss.ss`, because events and sounds sit on 10 ms steps.
    private func preciseTime(_ time: Duration) -> String {
        let hundredths = Int(time.components.attoseconds / 10_000_000_000_000_000)
        return MissionTimeline.clockText(time) + (hundredths < 10 ? ".0" : ".") + "\(hundredths)"
    }

    private func soundText(_ sound: ScheduledSound) -> String {
        var text = "\(preciseTime(sound.start)) \(sound.cue)"
        if sound.loops { text += " (loops)" }
        if sound.volume != 1 { text += " vol \(sound.volume)" }
        return text
    }
}
#endif
