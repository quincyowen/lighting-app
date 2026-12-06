import AppKit
import SwiftUI

@main
struct LightingApp: App {
    @StateObject private var session = ShowSession()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(session)
        }
        Window("Live", id: "live-desk") {
            LiveView()
                .environmentObject(session)
        }
        Window("Stage", id: "stage-visualizer") {
            SimulatedOutputWindow()
                .environmentObject(session)
        }
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Show") { session.newShow() }
                    .keyboardShortcut("n")
                Button("Open…") { session.openShow() }
                    .keyboardShortcut("o")
                Button("Import Lightkey Project…") { session.importFile(extensions: ["lightkeyproj"]) }
                    .keyboardShortcut("i", modifiers: [.command, .shift])
                Button("Save") { session.save() }
                    .keyboardShortcut("s")
                Button("Save As…") { session.saveAs() }
                    .keyboardShortcut("s", modifiers: [.command, .shift])
            }
            CommandMenu("Import") {
                importButton("GDTF Fixture…", extensions: ["gdtf"])
                importButton("Open Fixture Library JSON…", extensions: ["json"])
                importButton("QLC+ Fixture…", extensions: ["qxf", "xml"])
                importButton("Lightkey CSV or TSV…", extensions: ["csv", "tsv", "txt"])
                importButton("Lightkey Project…", extensions: ["lightkeyproj"])
                Divider()
                Button("grandMA2 XML…") { session.reportUnavailable(.grandma2) }
                Button("grandMA3 XML…") { session.reportUnavailable(.grandma3) }
                Button("Avolites D4…") { session.reportUnavailable(.avolitesD4) }
                Button("Freestyler…") { session.reportUnavailable(.freestyler) }
                Button("Hog XML…") { session.reportUnavailable(.hog) }
                Button("MVR…") { session.reportUnavailable(.mvr) }
            }
            CommandMenu("Show") {
                Button(session.locked ? "Unlock Programming…" : "Lock for Volunteers") {
                    if session.locked { session.showUnlock = true } else { session.lock() }
                }
                .keyboardShortcut("l")
                Button("Undo") { session.undo() }
                    .keyboardShortcut("z")
                    .disabled(!session.canUndo)
                Button("Redo") { session.redo() }
                    .keyboardShortcut("z", modifiers: [.command, .shift])
                    .disabled(!session.canRedo)
                Button("Save a Copy…") { session.saveACopy() }
                Button("Clear Programmer") { session.clearProgrammer() }
                Button("Import Cues from Clipboard") { session.importCuesFromClipboard() }
                Button("Cancel MIDI Learn") { session.cancelLearn() }
                Divider()
                Button("Renumber Cues") { 
                    if let playbackID = session.selectedPlayback?.id {
                        session.renumberCues(in: playbackID)
                    }
                }
                .disabled(session.selectedPlayback == nil || (session.selectedPlayback?.cueIDs.count ?? 0) < 2)
                Button("Remove Cue Numbers") { 
                    if let playbackID = session.selectedPlayback?.id {
                        session.removeCueNumbers(in: playbackID)
                    }
                }
                .disabled(session.selectedPlayback == nil || (session.selectedPlayback?.cueIDs.count ?? 0) < 2)
            }
        }
    }

    private func importButton(_ title: String, extensions: [String]) -> some View {
        Button(title) { session.importFile(extensions: extensions) }
    }
}

struct RootView: View {
    @EnvironmentObject private var session: ShowSession
    @Environment(\.openWindow) private var openWindow
    @State private var unlockCode = ""

    private func openLiveWindow() {
        openWindow(id: "live-desk")
    }

    private func openStageWindow() {
        openWindow(id: "stage-visualizer")
    }

    var body: some View {
        VStack(spacing: 0) {
            toolbar
            ConsoleShell()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            statusBar
        }
        .overlay(alignment: .bottomTrailing) {
            if session.showAssignControl {
                AssignControlCard()
                    .padding(16)
            }
        }
        .frame(minWidth: 1180, minHeight: 740)
        .background(ConsoleTheme.background)
        .foregroundStyle(ConsoleTheme.text)
        .preferredColorScheme(.dark)
        .alert(session.profileLeaveTitle, isPresented: profileLeaveShown) {
            Button("Yes") { session.profileLeaveChoice = true }
            Button("No", role: .cancel) { session.profileLeaveChoice = false }
        }
        .alert("Channel count changed", isPresented: profileFlagShown) {
            Button("Yes") { session.profileFlagChoice = true }
            Button("No", role: .cancel) { session.profileFlagChoice = false }
        } message: {
            Text(session.profileFlagPrompt ?? "")
        }
        .alert("Lighting", isPresented: alertShown) {
            Button("OK", role: .cancel) { session.alertText = nil }
        } message: {
            Text(session.alertText ?? "")
        }
        .sheet(isPresented: $session.showUnlock) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Admin unlock").font(.title3.weight(.semibold))
                Text("Volunteers stay on the live controls. Enter the show's admin code to program.")
                    .foregroundStyle(ConsoleTheme.secondary)
                SecureField("Admin code", text: $unlockCode)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit { session.unlock(code: unlockCode) }
                HStack {
                    Button("Cancel") { session.showUnlock = false }
                    Spacer()
                    Button("Unlock") { session.unlock(code: unlockCode) }
                        .keyboardShortcut(.defaultAction)
                        .accessibilityIdentifier(AX.unlock)
                }
            }
            .padding(20)
            .frame(width: 380)
        }
        .onAppear {
            NSApp.activate(ignoringOtherApps: true)
            DispatchQueue.main.async {
                NSApp.activate(ignoringOtherApps: true)
                guard let window = NSApp.windows.first(where: { $0.canBecomeMain }) ?? NSApp.windows.first else { return }
                if window.frame.width < 1200 {
                    window.setContentSize(NSSize(width: 1440, height: 900))
                    window.center()
                }
                window.makeKeyAndOrderFront(nil)
            }
            if LaunchArgs.has(CommandLine.arguments, "-LightingStage") { openStageWindow() }
            guard let directory = session.exportDirectory else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                exportShots(to: directory)
            }
        }
    }

    private var toolbar: some View {
        HStack(spacing: 12) {
            Spacer()
            VStack(spacing: 0) {
                TextField("Show", text: showName)
                    .textFieldStyle(.plain)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 280)
                    .disabled(session.locked)
                Text(session.fileLabel)
                    .font(.caption2)
                    .foregroundStyle(ConsoleTheme.secondary)
            }
            Spacer()
            Text(session.programmerOn ? "Overrides" : "No overrides")
                .font(.caption.weight(.semibold))
                .foregroundStyle(session.programmerOn ? ConsoleTheme.go : ConsoleTheme.secondary)
            Button("Clear") { session.clearProgrammer() }
                .buttonStyle(ConsoleChipStyle(selected: false))
                .disabled(!session.programmerOn)
            Button("Live Window") { openLiveWindow() }
                .buttonStyle(ConsoleChipStyle(selected: false))
            Button("Stage") { openStageWindow() }
                .buttonStyle(ConsoleChipStyle(selected: false))
                .accessibilityIdentifier(AX.stageVisualizer)
            Button(session.locked ? "Unlock" : "Lock") {
                if session.locked { session.showUnlock = true } else { session.lock() }
            }
            .buttonStyle(ConsoleChipStyle(selected: session.locked))
            .accessibilityIdentifier(AX.lock)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(ConsoleTheme.panel)
    }

    private var statusBar: some View {
        HStack(spacing: 16) {
            Text(session.status)
            if session.profileUpdateUndo != nil {
                Button("Undo") { session.undoProfileUpdate() }
                    .buttonStyle(.plain)
            }
            Text(session.oscStatus)
            if !session.mcpStatus.isEmpty {
                Text(session.mcpStatus)
            }
            Text(session.controlStatus)
            Text(session.midiSources == 0 ? "MIDI waiting for a source" : "MIDI sources \(session.midiSources)")
            if let learning = session.hotkeyLearnText ?? session.learningText {
                Text(learning).foregroundStyle(ConsoleTheme.go)
                Button("Cancel") {
                    if session.hotkeyLearnText != nil { session.cancelHotkeyLearn() } else { session.cancelLearn() }
                }
                    .buttonStyle(.plain)
                    .foregroundStyle(ConsoleTheme.secondary)
            }
            Spacer()
            Text(session.programmerOn ? "Programmer live" : "Programmer clear")
                .foregroundStyle(session.programmerOn ? ConsoleTheme.go : ConsoleTheme.secondary)
        }
        .font(.caption)
        .foregroundStyle(ConsoleTheme.secondary)
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .background(ConsoleTheme.panel)
    }

    private var showName: Binding<String> {
        Binding(
            get: { session.show.name },
            set: { value in session.edit { $0.name = value } }
        )
    }

    private var profileLeaveShown: Binding<Bool> {
        Binding(
            get: { session.profileLeaveQuestion != nil },
            set: { shown in
                guard !shown else { return }
                DispatchQueue.main.async { session.settleProfileLeave() }
            }
        )
    }

    private var profileFlagShown: Binding<Bool> {
        Binding(
            get: { session.profileFlagPrompt != nil },
            set: { shown in
                guard !shown else { return }
                DispatchQueue.main.async { session.settleProfileFlags() }
            }
        )
    }

    private var alertShown: Binding<Bool> {
        Binding(
            get: { session.alertText != nil },
            set: { shown in if !shown { session.alertText = nil } }
        )
    }

    private func exportShots(to directory: URL) {
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        write(DesignView().environmentObject(session).frame(width: 1440, height: 900), to: directory.appendingPathComponent("design.png"))
        write(LiveView().environmentObject(session).frame(width: 1440, height: 900), to: directory.appendingPathComponent("live.png"))
        write(SimulatedOutputWindow().environmentObject(session).frame(width: 1440, height: 900), to: directory.appendingPathComponent("stage.png"))
    }

    private func write<V: View>(_ view: V, to url: URL) {
        let renderer = ImageRenderer(content: view.environment(\.colorScheme, .dark))
        renderer.proposedSize = ProposedViewSize(width: 1440, height: 900)
        renderer.scale = 2
        guard let image = renderer.nsImage,
              let tiff = image.tiffRepresentation,
              let rep = NSBitmapImageRep(data: tiff),
              let png = rep.representation(using: .png, properties: [:]) else { return }
        try? png.write(to: url)
    }
}
