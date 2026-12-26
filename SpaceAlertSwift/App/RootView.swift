//
//  RootView.swift
//  SpaceAlert
//

import SwiftUI

/// The Setup screen. About opens as a sheet; a started mission covers the whole screen.
struct RootView: View {
    @State private var setup = MissionSetup()
    @State private var isShowingAbout = false
    @State private var isMissionRunning = false

    var body: some View {
        NavigationStack {
            SetupView(setup: setup) {
                isMissionRunning = true
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("About", systemImage: "info.circle") {
                        isShowingAbout = true
                    }
                }
            }
        }
        .sheet(isPresented: $isShowingAbout) {
            // Placeholder until the About screen is migrated.
            NavigationStack {
                Text("About")
                    .toolbar {
                        Button("Done") { isShowingAbout = false }
                    }
            }
        }
        .fullScreenCover(isPresented: $isMissionRunning) {
            // Placeholder until the mission screen is migrated.
            NavigationStack {
                Text("Mission")
                    .toolbar {
                        Button("Close") { isMissionRunning = false }
                    }
            }
        }
    }
}

#Preview {
    RootView()
}
