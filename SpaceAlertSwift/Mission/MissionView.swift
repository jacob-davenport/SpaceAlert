//
//  MissionView.swift
//  SpaceAlert
//

import SwiftUI

/// The running mission, full screen: clock, current event, log, and the controls.
/// Starts the prepared mission when it appears and aborts it when it goes away.
struct MissionView: View {
    let session: MissionSession
    @State private var isConfirmingAbort = false
    #if DEBUG
    @State private var isShowingTimeline = false
    #endif
    @Environment(\.dismiss) private var dismiss

    private var player: MissionPlayer { session.player }

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            log
        }
        .safeAreaInset(edge: .bottom) {
            controls
                .padding()
        }
        .onAppear {
            // Keep the screen on while the mission runs.
            UIApplication.shared.isIdleTimerDisabled = true
            player.start()
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            player.abort()
        }
    }

    // MARK: Header

    private var header: some View {
        VStack(spacing: 8) {
            Text(verbatim: player.clockText)
                .font(.system(size: 72, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(isPaused ? .secondary : .primary)
            Text(verbatim: player.currentEvent.map { session.texts.text(for: $0.kind) } ?? "")
                .font(.title3)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Text("Paused")
                .font(.headline)
                .foregroundStyle(.blue)
                .opacity(isPaused ? 1 : 0)
                .accessibilityHidden(!isPaused)
        }
        .padding()
        .frame(maxWidth: .infinity)
        #if DEBUG
        .overlay(alignment: .topTrailing) {
            Button {
                isShowingTimeline = true
            } label: {
                Label("Timeline", systemImage: "list.bullet.below.rectangle")
                    .labelStyle(.iconOnly)
            }
            .buttonStyle(.bordered)
            .padding()
            .sheet(isPresented: $isShowingTimeline) {
                MissionTimelineView(player: player, texts: session.texts)
            }
        }
        #endif
    }

    private var isPaused: Bool {
        player.status == .paused
    }

    private var isFinished: Bool {
        player.status == .finished
    }

    // MARK: Log

    private var log: some View {
        ScrollViewReader { proxy in
            List {
                ForEach(Array(player.log.enumerated()), id: \.offset) { index, entry in
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(verbatim: MissionTimeline.clockText(entry.time))
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                        Text(verbatim: session.texts.text(for: entry.kind))
                    }
                    .id(index)
                }
            }
            .listStyle(.plain)
            .defaultScrollAnchor(.bottom)
            .onChange(of: player.log.count) { _, count in
                guard count > 0 else { return }
                withAnimation {
                    proxy.scrollTo(count - 1, anchor: .bottom)
                }
            }
        }
    }

    // MARK: Controls

    @ViewBuilder
    private var controls: some View {
        if isFinished {
            Button {
                dismiss()
            } label: {
                Text("Close")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        } else {
            HStack(spacing: 12) {
                Button(role: .destructive) {
                    isConfirmingAbort = true
                } label: {
                    Text("Abort")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .confirmationDialog("Do you want to abort the mission?", isPresented: $isConfirmingAbort, titleVisibility: .visible) {
                    Button("Yes, abort", role: .destructive) {
                        dismiss()
                    }
                }

                Button {
                    if isPaused {
                        player.resume()
                    } else {
                        player.pause()
                    }
                } label: {
                    Label(isPaused ? "Resume" : "Pause", systemImage: isPaused ? "play.fill" : "pause.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
        }
    }
}
