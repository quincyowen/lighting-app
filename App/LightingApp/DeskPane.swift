import SwiftUI
import LightEngine

struct DeskPane: View {
    @EnvironmentObject private var session: ShowSession
    @State private var filter = ""

    private let attributes = ["pan", "tilt", "red", "green", "blue", "color", "gobo", "shutter", "prism", "focus", "zoom", "iris", "frost", "speed", "dimmer"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Button("Highlight") { session.perform { $0.highlight(session.selectedFixtureIDs, on: true) } }
                    Button("Solo") { session.perform { $0.solo(session.selectedFixtureIDs, on: true) } }
                    Button("Identify") {
                        session.perform { engine in
                            for id in session.selectedFixtureIDs { engine.identify(id, on: true) }
                        }
                    }
                    Button("Blind") { session.perform { $0.setBlind(true) } }
                    Button("Freeze") { session.perform { $0.setFreeze(true) } }
                    Button("Release") {
                        session.perform { engine in
                            engine.highlight(session.selectedFixtureIDs, on: false)
                            engine.solo([], on: false)
                            for id in session.selectedFixtureIDs { engine.identify(id, on: false) }
                            engine.setBlind(false)
                            engine.setFreeze(false)
                        }
                    }
                }
                .buttonStyle(ConsoleChipStyle(selected: false))
                HStack {
                    Button("Copy") { session.copyProgrammer() }
                    Button("Paste") { session.pasteProgrammer() }
                    Button("Clear") { session.perform { $0.clearProgrammer(fixtures: session.selectedFixtureIDs) } }
                    Button("Store") { session.storeSelectedCue(.store) }
                    Button("Update") { session.storeSelectedCue(.update) }
                    Button("Merge") { session.storeSelectedCue(.merge) }
                    Button("Tap") { session.perform { _ = $0.tapTempo() } }
                }
                .buttonStyle(ConsoleChipStyle(selected: false))
                TextField("Select by name", text: $filter)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit { select(name: filter) }
                HStack {
                    Button("By name") { select(name: filter) }
                    Button("By type") {
                        let type = session.show.fixtures.first { session.selectedFixtureIDs.contains($0.id) }?.typeID
                        guard let type else { return }
                        session.selectedFixtureIDs = Set(ConsoleParity.matching(session.show.fixtures, typeID: type))
                    }
                }
                .buttonStyle(ConsoleChipStyle(selected: false))
                Text("Programmer").font(.caption.weight(.bold))
                ForEach(attributes, id: \.self) { attribute in
                    HStack {
                        Text(attribute).frame(width: 70, alignment: .leading)
                        Slider(value: attributeBinding(attribute), in: 0...1)
                    }
                }
                Text("RDM writes need confirmation, and a running show needs a second confirmation. USB RDM comes later. Discovery packets are ArtTod requests for the Storm 10.")
                    .font(.caption2)
                    .foregroundStyle(ConsoleTheme.secondary)
                Text("Tracking").font(.caption.weight(.bold))
                let rows = ConsoleParity.tracking(cues: session.show.cues).prefix(12)
                ForEach(Array(rows.enumerated()), id: \.offset) { _, cell in
                    Text("\(cell.cueID) \(cell.fixture).\(cell.attribute) \(cell.tracked ? "tracked" : "stored") \(String(format: "%.2f", cell.value))")
                        .font(.caption2)
                        .foregroundStyle(ConsoleTheme.secondary)
                }
            }
            .padding(12)
        }
    }

    private func select(name: String) {
        session.selectedFixtureIDs = Set(ConsoleParity.matching(session.show.fixtures, name: name))
    }

    private func attributeBinding(_ attribute: String) -> Binding<Double> {
        Binding(
            get: {
                guard let id = session.selectedFixtureIDs.first else { return 0 }
                return session.level(fixture: id, attribute: attribute) ?? 0
            },
            set: { value in
                session.perform { engine in
                    for id in session.selectedFixtureIDs {
                        try? engine.setProgrammer(fixture: id, attribute: attribute, value: value)
                    }
                }
            }
        )
    }
}
