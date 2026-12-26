//
//  AboutView.swift
//  SpaceAlert
//

import SwiftUI

/// Credits, links, and sample sounds in the selected voice for teaching the game.
struct AboutView: View {
    let voice: VoicePack

    @State private var samplePlayer = SoundSamplePlayer()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {
            Section {
                Text("The Space Alert board game and The New Frontier expansion are designed by Vlaada Chvátil and published by Czech Games.")
                Link("Space Alert", destination: Links.spaceAlert)
                Link("The New Frontier", destination: Links.newFrontier)
                Link("More About This App", destination: Links.app)
            }

            Section {
                ForEach(SoundSample.allCases, id: \.self) { sample in
                    Button {
                        samplePlayer.play(sample, voice: voice)
                    } label: {
                        Label(sample.title, systemImage: "speaker.wave.2")
                    }
                }
            } header: {
                Text("Sample Sounds")
            } footer: {
                Text("When teaching the game, play these sounds so new players know what to expect.")
            }
        }
        .navigationTitle("About")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") { dismiss() }
            }
        }
        .onDisappear {
            samplePlayer.stop()
        }
    }

    /// Fixed, valid URLs; unwrapping them cannot fail.
    private enum Links {
        static let spaceAlert = URL(string: "https://czechgames.com/en/space-alert")!
        static let newFrontier = URL(string: "https://czechgames.com/en/space-alert-the-new-frontier")!
        static let app = URL(string: "https://www.playagaingames.com/games/space-alert-mission-generator")!
    }
}

extension SoundSample {
    /// Button title, as in the original app.
    var title: LocalizedStringResource {
        switch self {
        case .threat: "Sample Threat"
        case .phaseEnds: "Phase Ends"
        case .incomingData: "Incoming Data"
        case .dataTransfer: "Data Transfer"
        case .communicationsDown: "Communications Down"
        }
    }
}

#Preview {
    NavigationStack {
        AboutView(voice: .default)
    }
}
