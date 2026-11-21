import SwiftUI
import LightEngine

struct HotkeyMapView: View {
    @EnvironmentObject private var session: ShowSession
    @State private var action: HotkeyAction = .go
    @State private var mode: HotkeyMode = .press
    @State private var playbackID = ""
    @State private var groupID = ""
    @State private var cueID = ""
    @State private var effectID = ""
    @State private var presetID = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Controls").font(.headline)
                Spacer()
                Button("Close") { session.showHotkeyMap = false }
                    .buttonStyle(ConsoleChipStyle(selected: false))
            }
            Text(session.canEditHotkeys
                 ? "Click Learn, then press the key. Hold flashes while the key is down. Toggle flips on each press."
                 : "Hotkeys are locked. The keys still run. Unlock programming, then unlock the map, to change them.")
                .font(.caption)
                .foregroundStyle(ConsoleTheme.secondary)
            if session.canEditHotkeys {
                learnRow
                HStack {
                    Toggle("Lock map", isOn: lockBinding)
                    Toggle("Background hotkeys", isOn: globalBinding)
                }
                .toggleStyle(.checkbox)
                HStack {
                    Button("Save as global default") { session.saveHotkeysAsDefault() }
                    Button("Load global default") { session.useGlobalHotkeys() }
                }
                .buttonStyle(ConsoleChipStyle(selected: false))
            }
            if !session.hotkeyConflicts.isEmpty {
                ForEach(conflictLines, id: \.self) { line in
                    Text(line).font(.caption).foregroundStyle(.orange)
                }
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 4) {
                    if session.activeHotkeys.isEmpty {
                        Text("No keys yet. Space still runs GO.").font(.caption).foregroundStyle(ConsoleTheme.secondary)
                    }
                    ForEach(session.activeHotkeys) { binding in
                        HStack {
                            Text(binding.inputLabel).font(.body.monospaced().weight(.semibold)).frame(minWidth: 90, alignment: .leading)
                            Text(binding.mode.rawValue).font(.caption).foregroundStyle(ConsoleTheme.secondary).frame(width: 54, alignment: .leading)
                            Text(binding.summary).font(.caption)
                            Spacer()
                            if session.canEditHotkeys {
                                Button("Delete") { session.deleteHotkey(binding.id) }
                                    .buttonStyle(ConsoleChipStyle(selected: false))
                            }
                        }
                    }
                }
            }
        }
        .padding(12)
        .frame(width: 420)
        .background(ConsoleTheme.panel)
        .onAppear {
            playbackID = session.show.playbacks.first?.id ?? ""
            groupID = session.show.groups.first?.id ?? ""
            cueID = session.show.cues.first?.id ?? ""
            effectID = session.show.cues.flatMap(\.effects).first?.id ?? ""
            presetID = session.show.presets.first?.id ?? ""
        }
    }

    private var learnRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Picker("Action", selection: $action) {
                    ForEach(HotkeyAction.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                Picker("Mode", selection: $mode) {
                    ForEach(HotkeyMode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
            }
            targetPicker
            Button(session.hotkeyLearnText == nil ? "Learn" : "Listening…") { arm() }
                .buttonStyle(ConsoleChipStyle(selected: session.hotkeyLearnText != nil))
        }
    }

    @ViewBuilder private var targetPicker: some View {
        switch action {
        case .go, .back, .release, .flash, .toggle, .temp, .swap:
            Picker("Playback", selection: $playbackID) {
                ForEach(session.show.playbacks, id: \.id) { Text($0.name).tag($0.id) }
            }
        case .selectGroup:
            Picker("Group", selection: $groupID) {
                ForEach(session.show.groups) { Text($0.name).tag($0.id) }
            }
        case .cue, .macro:
            Picker("Cue", selection: $cueID) {
                ForEach(session.show.cues, id: \.id) { Text($0.name).tag($0.id) }
            }
        case .effect:
            Picker("Effect", selection: $effectID) {
                let effects = session.show.cues.flatMap(\.effects) + session.show.presets.flatMap(\.effects)
                ForEach(effects) { Text($0.id).tag($0.id) }
            }
        case .blackout, .grandMaster:
            EmptyView()
        case .preset:
            Picker("Preset", selection: $presetID) {
                ForEach(session.show.presets, id: \.id) { Text($0.name).tag($0.id) }
            }
        case .fader:
            Picker("Fader", selection: $playbackID) {
                ForEach(session.show.playbacks, id: \.id) { Text($0.name).tag($0.id) }
            }
        }
    }

    private var conflictLines: [String] {
        session.hotkeyConflicts.map { conflict in
            switch conflict {
            case .duplicate(let chord): return "\(chord.label) is assigned more than once."
            case .reserved(let chord, let reason): return "\(chord.label) is already \(reason)."
            }
        }
    }

    private var lockBinding: Binding<Bool> {
        Binding(get: { session.show.hotkeysLocked }, set: { session.setHotkeysLocked($0) })
    }

    private var globalBinding: Binding<Bool> {
        Binding(get: { session.show.globalHotkeys }, set: { session.setGlobalHotkeys($0) })
    }

    private func arm() {
        session.learnHotkey(HotkeyLearn(
            action: action,
            mode: mode,
            playbackID: playbackID.isEmpty ? nil : playbackID,
            cueID: cueID.isEmpty ? nil : cueID,
            groupID: groupID.isEmpty ? nil : groupID,
            effectID: effectID.isEmpty ? nil : effectID,
            presetID: action == .preset ? presetID : nil,
            level: action == .grandMaster ? 0 : nil
        ))
    }
}
