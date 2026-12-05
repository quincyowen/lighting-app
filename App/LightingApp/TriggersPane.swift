#if canImport(SwiftUI)
import SwiftUI
import LightEngine

struct TriggersPane: View {
    @EnvironmentObject private var session: ShowSession
    @State private var draft = ShowSettings()
    @State private var ready = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Triggers")
                    .font(.title2.weight(.semibold))
                Text("MIDI notes, control changes, and program changes can learn any live button, fader, or cue. Mappings are stored in the show. CC faders follow the controller. OSC uses the /light addresses below, and Companion can read them on the control API at port \(ControlServer.defaultPort).")
                    .foregroundStyle(ConsoleTheme.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                Text("MIDI input")
                    .font(.headline)
                Picker("Source", selection: $draft.midiInputSource) {
                    Text("Any source").tag("")
                    ForEach(session.midiSourceChoices) { source in
                        Text("\(source.name) (\(source.id))").tag(source.id)
                    }
                }
                .frame(maxWidth: 420)
                Toggle("Live Triggers on channel 16", isOn: $draft.liveTriggerScheme)
                    .toggleStyle(.checkbox)
                Toggle("Send button notes back out", isOn: $draft.midiButtonFeedback)
                    .toggleStyle(.checkbox)
                Text(session.midiSources == 0 ? "No MIDI source is connected." : "\(session.midiSources) MIDI source\(session.midiSources == 1 ? "" : "s") connected.")
                    .font(.caption)
                    .foregroundStyle(ConsoleTheme.secondary)

                HStack {
                    Button("Learn button") {
                        guard let playback = session.selectedPlayback else { return }
                        let action = MIDIAction(rawValue: playback.button.rawValue) ?? .toggle
                        session.learn(action: action, playback: playback.id)
                    }
                    Button("Learn fader") {
                        guard let playback = session.selectedPlayback else { return }
                        session.learn(action: .go, playback: playback.id, velocityIsFader: true)
                    }
                    Button("Learn cue") {
                        guard let cue = session.show.cues.first(where: { $0.id == session.selectedCueID }) else { return }
                        session.learn(action: .cue, playback: session.selectedPlaybackID, cue: cue.name)
                    }
                    Button("Learn page") {
                        guard let page = session.currentPage else { return }
                        session.learn(action: .page, livePage: page.id)
                    }
                }
                .buttonStyle(ConsoleChipStyle(selected: false))

                Text("Mappings")
                    .font(.headline)
                if session.show.midi.isEmpty {
                    Text("No mappings yet.")
                        .foregroundStyle(ConsoleTheme.secondary)
                }
                ForEach(Array(session.show.midi.enumerated()), id: \.offset) { index, binding in
                    HStack {
                        Text(MIDIBindingText.line(binding))
                            .font(.callout)
                        Spacer()
                        Button("Remove") { session.deleteMIDI(at: IndexSet(integer: index)) }
                            .buttonStyle(ConsoleChipStyle(selected: false))
                    }
                }

                Text("OSC addresses")
                    .font(.headline)
                Text("Leave a field as the default to keep the built-in /light route. <name> and <id> are replaced by the path. An empty field turns that extra route off; the built-in /light route still works.")
                    .font(.callout)
                    .foregroundStyle(ConsoleTheme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                addressField("Cue go", text: $draft.oscTriggers.cueGo, hint: OSCTriggerAddresses.standard.cueGo)
                addressField("Cue back", text: $draft.oscTriggers.cueBack, hint: OSCTriggerAddresses.standard.cueBack)
                addressField("Button fire", text: $draft.oscTriggers.buttonFire, hint: OSCTriggerAddresses.standard.buttonFire)
                addressField("Button release", text: $draft.oscTriggers.buttonRelease, hint: OSCTriggerAddresses.standard.buttonRelease)
                addressField("Fader", text: $draft.oscTriggers.faderSet, hint: OSCTriggerAddresses.standard.faderSet)
                addressField("Blackout", text: $draft.oscTriggers.blackout, hint: OSCTriggerAddresses.standard.blackout)

                Text("Tempo")
                    .font(.headline)
                Picker("Source", selection: $draft.tempoSource) {
                    Text("Tap").tag("tap")
                    Text("MIDI clock").tag("midiClock")
                    Text("Ableton Link").tag("link")
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 420)
                Toggle("Drive effect speed and beat chases", isOn: $draft.syncTempo)
                    .toggleStyle(.checkbox)
                Text(LinkTempoSource.unavailableReason)
                    .font(.caption)
                    .foregroundStyle(ConsoleTheme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(session.oscStatus)
                    .font(.caption)
                    .foregroundStyle(ConsoleTheme.secondary)
                Text(session.controlStatus)
                    .font(.caption)
                    .foregroundStyle(ConsoleTheme.secondary)

                Button("Apply triggers") { session.applySettings(draft) }
                    .buttonStyle(ConsoleChipStyle(selected: true))
            }
            .padding(20)
        }
        .background(ConsoleTheme.background)
        .onAppear {
            if !ready {
                draft = session.show.settings
                ready = true
            }
        }
    }

    private func addressField(_ title: String, text: Binding<String>, hint: String) -> some View {
        HStack {
            Text(title).frame(width: 120, alignment: .leading)
            TextField(hint, text: text)
                .textFieldStyle(.roundedBorder)
        }
    }
}
#endif
