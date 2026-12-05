import AppKit
import SwiftUI
import UniformTypeIdentifiers
import LightEngine

enum DesignSection: String, CaseIterable, Identifiable {
    case patch = "Patch"
    case groups = "Groups"
    case presets = "Presets"
    case profiles = "Profiles"
    case plot = "Plot"
    case grid = "Grid"
    case desk = "Desk"
    case output = "Output"
    case triggers = "Triggers"
    var id: String { rawValue }
}

struct DesignView: View {
    @EnvironmentObject private var session: ShowSession
    @State private var section = DesignSection.patch

    var body: some View {
        HStack(spacing: 0) {
            library
                .frame(width: 292)
            Rectangle().fill(ConsoleTheme.line).frame(width: 1)
            VStack(spacing: 0) {
                Group {
                    if section == .output {
                        OutputPane()
                    } else if section == .triggers {
                        TriggersPane()
                    } else if section == .profiles {
                        ProfileStudio()
                    } else if section == .plot {
                        PlotStudio()
                    } else if section == .grid {
                        VenueGrid()
                    } else if section == .desk {
                        DeskPane()
                    } else {
                        StageCanvas()
                    }
                }
                .frame(maxHeight: .infinity)
                Rectangle().fill(ConsoleTheme.line).frame(height: 1)
                CueEditor()
                    .frame(height: 268)
            }
            Rectangle().fill(ConsoleTheme.line).frame(width: 1)
            PropertiesPane()
                .frame(width: 292)
        }
        .disabled(session.locked)
        .overlay(alignment: .top) {
            if session.locked {
                Text("Locked — running only")
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.black.opacity(0.78)))
                    .foregroundStyle(.white)
                    .padding(.top, 10)
            }
        }
    }

    private var library: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    ForEach([DesignSection.patch, .groups, .presets]) { item in
                        Button(item.rawValue) { section = item }
                            .buttonStyle(ConsoleChipStyle(selected: section == item))
                    }
                }
                HStack(spacing: 6) {
                    ForEach([DesignSection.profiles, .plot, .grid, .desk]) { item in
                        Button(item.rawValue) { section = item }
                            .buttonStyle(ConsoleChipStyle(selected: section == item))
                    }
                }
                HStack(spacing: 6) {
                    ForEach([DesignSection.output, .triggers]) { item in
                        Button(item.rawValue) { section = item }
                            .buttonStyle(ConsoleChipStyle(selected: section == item))
                    }
                }
            }
            .padding(10)
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    switch section {
                    case .patch: PatchList()
                    case .groups: GroupList()
                    case .presets: PresetList()
                    case .profiles:
                        Text("Fixture types, beam layout, gobos, and gels are in the center.")
                            .font(.callout)
                            .foregroundStyle(ConsoleTheme.secondary)
                            .padding(.horizontal, 8)
                    case .plot:
                        Text("Top and front plot, the instrument schedule, and the 3D stage read the live patch.")
                            .font(.callout)
                            .foregroundStyle(ConsoleTheme.secondary)
                            .padding(.horizontal, 8)
                    case .grid:
                        Text("Click a square to drop the selection. Fixtures with no position can fill the grid in patch order.")
                            .font(.callout)
                            .foregroundStyle(ConsoleTheme.secondary)
                            .padding(.horizontal, 8)
                    case .desk:
                        Text("Highlight, solo, identify, blind, freeze, and the tracking sheet.")
                            .font(.callout)
                            .foregroundStyle(ConsoleTheme.secondary)
                            .padding(.horizontal, 8)
                    case .output:
                        Text("Art-Net, sACN, and the Storm10 port map are in the center. Loopback is the default and does not transmit.")
                            .font(.callout)
                            .foregroundStyle(ConsoleTheme.secondary)
                            .padding(.horizontal, 8)
                    case .triggers:
                        Text("MIDI learn, OSC addresses, and the tempo source are in the center.")
                            .font(.callout)
                            .foregroundStyle(ConsoleTheme.secondary)
                            .padding(.horizontal, 8)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.bottom, 12)
            }
            .background(ConsoleTheme.panel)
        }
        .background(ConsoleTheme.panel)
    }
}

struct ConsoleChipStyle: ButtonStyle {
    var selected: Bool
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .foregroundStyle(selected ? Color.black : ConsoleTheme.text)
            .background(Capsule().fill(selected ? ConsoleTheme.go : ConsoleTheme.raised))
    }
}

struct PatchList: View {
    @EnvironmentObject private var session: ShowSession
    @State private var adding = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Button("Add fixture") {
                    session.ensureStockLibrary()
                    adding = true
                }
                    .accessibilityIdentifier(AX.addFixture)
                Button("Delete") { session.deleteSelectedFixtures() }
                    .disabled(session.selectedFixtureIDs.isEmpty)
            }
            .buttonStyle(ConsoleChipStyle(selected: false))
            HStack {
                Button("Select all") {
                    session.selectedFixtureIDs = Set(session.show.fixtures.map(\.id))
                }
                .disabled(session.show.fixtures.isEmpty)
                Button("Select none") { session.selectedFixtureIDs = [] }
                    .disabled(session.selectedFixtureIDs.isEmpty)
            }
            .buttonStyle(ConsoleChipStyle(selected: false))
            HStack {
                Button("Import fixture JSON") { importFile(table: false) }
                Button("Import CSV") { importFile(table: true) }
            }
            .buttonStyle(ConsoleChipStyle(selected: false))
            if session.show.fixtures.isEmpty {
                Text("New shows include a dimmer, an RGB par, an RGBW par, and a moving head. Add a fixture to patch one. Import JSON or CSV for anything else.")
                    .font(.callout)
                    .foregroundStyle(ConsoleTheme.secondary)
            }
            ForEach(session.show.fixtures, id: \.id) { fixture in
                fixtureRow(fixture)
            }
        }
        .sheet(isPresented: $adding) { AddFixtureSheet() }
    }

    private func fixtureRow(_ fixture: Fixture) -> some View {
        let selected = session.selectedFixtureIDs.contains(fixture.id)
        let look = session.looks[fixture.id]
        let typeName = session.show.fixtureTypes.first { $0.id == fixture.typeID }?.name ?? fixture.typeID
        return Button {
            session.toggleFixture(fixture.id, exclusive: true)
        } label: {
            HStack(spacing: 8) {
                Circle()
                    .fill(look?.display ?? Color.gray.opacity(0.3))
                    .frame(width: 16, height: 16)
                    .overlay(Circle().stroke(session.outlineColor(look?.outline), lineWidth: 2))
                VStack(alignment: .leading, spacing: 2) {
                    Text(fixture.name).foregroundStyle(ConsoleTheme.text)
                    Text("U\(fixture.universe) · \(fixture.address) · \(typeName)\(fixture.sharedAddress ? " · shared" : "")")
                        .font(.caption)
                        .foregroundStyle(ConsoleTheme.secondary)
                }
                Spacer()
            }
            .padding(8)
            .background(RoundedRectangle(cornerRadius: 8).fill(selected ? ConsoleTheme.raised : Color.white.opacity(0.03)))
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(fixture.sharedAddress ? "Stop sharing this address" : "Share this address") {
                session.updateFixture(fixture.id) { $0.sharedAddress.toggle() }
            }
        }
    }

    private func importFile(table: Bool) {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = table ? [.plainText, .commaSeparatedText, .tabSeparatedText, .data] : [.json]
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url, let data = try? Data(contentsOf: url) else { return }
        session.importPersonalities(data: data, table: table)
    }
}

struct AddFixtureSheet: View {
    @EnvironmentObject private var session: ShowSession
    @Environment(\.dismiss) private var dismiss
    @State private var typeID = ""
    @State private var modeID = ""
    @State private var name = ""
    @State private var count = 1
    @State private var universe = 1
    @State private var address = 1

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Patch fixtures").font(.title3.weight(.semibold))
            Picker("Type", selection: $typeID) {
                ForEach(session.show.fixtureTypes, id: \.id) { type in
                    Text(type.name).tag(type.id)
                }
            }
            Picker("Mode", selection: $modeID) {
                ForEach(modes, id: \.id) { mode in
                    Text(mode.name).tag(mode.id)
                }
            }
            TextField("Name", text: $name)
                .help("Use # for the number, e.g. \"Wash # L\"; otherwise the number goes on the end")
            Stepper("Count \(count)", value: $count, in: 1...48)
            Stepper("Universe \(universe)", value: $universe, in: 1...64)
            Stepper("Address \(address)", value: $address, in: 1...512)
            HStack {
                Button("Cancel") { dismiss() }
                Spacer()
                Button("Patch") {
                    session.addFixtures(typeID: typeID, modeID: modeID, name: name, count: count, universe: universe, address: address)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        .frame(width: 380)
        .onAppear {
            typeID = session.show.fixtureTypes.first?.id ?? ""
            modeID = modes.first?.id ?? ""
            name = session.show.fixtureTypes.first?.name ?? "Fixture"
            if let last = session.show.fixtures.last {
                universe = last.universe
                address = last.address
            }
        }
        .onChange(of: typeID) { _, _ in
            modeID = modes.first?.id ?? ""
        }
    }

    private var modes: [FixtureMode] {
        session.show.fixtureTypes.first { $0.id == typeID }?.modes ?? []
    }
}

struct GroupList: View {
    @EnvironmentObject private var session: ShowSession

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button("New group from selection") { session.addGroup() }
                .buttonStyle(ConsoleChipStyle(selected: false))
            if session.show.groups.isEmpty {
                Text("Groups let one cue value land on every fixture in the set.")
                    .font(.callout)
                    .foregroundStyle(ConsoleTheme.secondary)
            }
            ForEach(session.show.groups, id: \.id) { group in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Circle().fill(Color(hex: group.color)).frame(width: 10, height: 10)
                        TextField("Name", text: nameBinding(group.id))
                        Button("Select") { session.selectGroup(group.id) }
                            .assignControl(HotkeyLearn(action: .selectGroup, groupID: group.id))
                        Button("Delete") { session.deleteGroup(group.id) }
                    }
                    .buttonStyle(ConsoleChipStyle(selected: false))
                    TextField("Color", text: colorBinding(group.id))
                        .textFieldStyle(.roundedBorder)
                    Text("\(group.fixtureIDs.count) fixtures, order kept")
                        .font(.caption)
                        .foregroundStyle(ConsoleTheme.secondary)
                    Stepper("Grid \(group.grid?.columns ?? group.fixtureIDs.count) wide", value: columnsBinding(group.id), in: 1...64)
                    HStack {
                        Button("Dimmer full") { session.adjustGroup(group.id, attribute: "dimmer", change: .absolute(1)) }
                        Button("Dimmer +10%") { session.adjustGroup(group.id, attribute: "dimmer", change: .relative(0.1)) }
                        Button("Fan 0 to 1") { session.adjustGroup(group.id, attribute: "dimmer", change: .fan(from: 0, to: 1)) }
                    }
                    .buttonStyle(ConsoleChipStyle(selected: false))
                    if session.show.groups.count > 1 {
                        Text("Inside this group").font(.caption2).foregroundStyle(ConsoleTheme.secondary)
                        ForEach(session.show.groups.filter { $0.id != group.id }, id: \.id) { other in
                            Toggle(other.name, isOn: childBinding(group.id, other.id))
                                .toggleStyle(.checkbox)
                        }
                    }
                    ForEach(group.fixtureIDs, id: \.self) { fixtureID in
                        HStack {
                            Text(session.show.fixtures.first { $0.id == fixtureID }?.name ?? fixtureID)
                                .font(.caption)
                            Spacer()
                            Button("Up") { session.moveGroupMember(group.id, fixtureID, by: -1) }
                            Button("Down") { session.moveGroupMember(group.id, fixtureID, by: 1) }
                        }
                        .buttonStyle(ConsoleChipStyle(selected: false))
                    }
                    ForEach(session.show.fixtures, id: \.id) { fixture in
                        Toggle(fixture.name, isOn: memberBinding(group.id, fixture.id))
                            .toggleStyle(.checkbox)
                    }
                }
                .padding(8)
                .background(RoundedRectangle(cornerRadius: 8).fill(Color.white.opacity(0.03)))
            }
        }
    }

    private func nameBinding(_ id: String) -> Binding<String> {
        Binding(
            get: { session.show.groups.first { $0.id == id }?.name ?? "" },
            set: { value in
                session.edit { show in
                    guard let index = show.groups.firstIndex(where: { $0.id == id }) else { return }
                    show.groups[index].name = value
                }
            }
        )
    }

    private func colorBinding(_ id: String) -> Binding<String> {
        Binding(
            get: { session.show.groups.first { $0.id == id }?.color ?? "" },
            set: { value in
                session.edit { show in
                    guard let index = show.groups.firstIndex(where: { $0.id == id }) else { return }
                    show.groups[index].color = value
                }
            }
        )
    }

    private func columnsBinding(_ id: String) -> Binding<Int> {
        Binding(
            get: {
                let group = session.show.groups.first { $0.id == id }
                return max(1, group?.grid?.columns ?? group?.fixtureIDs.count ?? 1)
            },
            set: { value in
                session.edit { show in
                    guard let index = show.groups.firstIndex(where: { $0.id == id }) else { return }
                    let count = show.groups[index].fixtureIDs.count
                    let columns = max(1, value)
                    show.groups[index].grid = GroupGrid(columns: columns, rows: max(1, Int((Double(count) / Double(columns)).rounded(.up))))
                }
            }
        )
    }

    private func childBinding(_ groupID: String, _ childID: String) -> Binding<Bool> {
        Binding(
            get: { session.show.groups.first { $0.id == groupID }?.childGroupIDs.contains(childID) ?? false },
            set: { on in
                session.edit { show in
                    guard let index = show.groups.firstIndex(where: { $0.id == groupID }) else { return }
                    if on {
                        if !show.groups[index].childGroupIDs.contains(childID) {
                            show.groups[index].childGroupIDs.append(childID)
                        }
                    } else {
                        show.groups[index].childGroupIDs.removeAll { $0 == childID }
                    }
                }
            }
        )
    }

    private func memberBinding(_ groupID: String, _ fixtureID: String) -> Binding<Bool> {
        Binding(
            get: { session.show.groups.first { $0.id == groupID }?.fixtureIDs.contains(fixtureID) ?? false },
            set: { on in
                session.edit { show in
                    guard let index = show.groups.firstIndex(where: { $0.id == groupID }) else { return }
                    if on {
                        if !show.groups[index].fixtureIDs.contains(fixtureID) {
                            show.groups[index].fixtureIDs.append(fixtureID)
                        }
                    } else {
                        show.groups[index].fixtureIDs.removeAll { $0 == fixtureID }
                    }
                }
            }
        )
    }
}

struct PresetList: View {
    @EnvironmentObject private var session: ShowSession

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button("Store preset from selection") { session.storePreset() }
                .buttonStyle(ConsoleChipStyle(selected: false))
            Text("A preset is a named block of values. Cues can reference it, and fixture values in the cue win.")
                .font(.callout)
                .foregroundStyle(ConsoleTheme.secondary)
            ForEach(session.show.presets, id: \.id) { preset in
                HStack {
                    VStack(alignment: .leading) {
                        Text(preset.name)
                        Text(preset.id).font(.caption).foregroundStyle(ConsoleTheme.secondary)
                    }
                    Spacer()
                    Button("Apply") { session.applyPreset(preset.id) }
                    Button("Delete") { session.deletePreset(preset.id) }
                }
                .buttonStyle(ConsoleChipStyle(selected: false))
                .assignControl(HotkeyLearn(action: .preset, presetID: preset.id))
                .padding(8)
                .background(RoundedRectangle(cornerRadius: 8).fill(Color.white.opacity(0.03)))
                CueEffectEditor(effects: preset.effects) { body in
                    session.edit { show in
                        guard let index = show.presets.firstIndex(where: { $0.id == preset.id }) else { return }
                        body(&show.presets[index].effects)
                    }
                }
            }
        }
    }
}

struct PropertiesPane: View {
    @EnvironmentObject private var session: ShowSession
    @State private var color = Color.white
    @AppStorage("valueDisplay") private var valueDisplay = "percent"
    @State private var dimmer = 0.0
    @State private var pan = 0.5
    @State private var tilt = 0.5
    @State private var beam = 0.0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Properties")
                    .font(.headline)
                if session.selectedFixtureIDs.isEmpty {
                    Text("Select a fixture on the stage or in the patch. Select all grabs the whole patch.")
                        .foregroundStyle(ConsoleTheme.secondary)
                    Button("Select all") {
                        session.selectedFixtureIDs = Set(session.show.fixtures.map(\.id))
                    }
                    .buttonStyle(ConsoleChipStyle(selected: false))
                    .disabled(session.show.fixtures.isEmpty)
                } else {
                    Text(selectionTitle)
                        .font(.subheadline.weight(.semibold))
                    Text(addressLine)
                        .font(.caption)
                        .foregroundStyle(ConsoleTheme.secondary)
                    if profile.hasDimmer {
                        labeled("Dimmer", dimmer)
                        Slider(value: Binding(
                            get: { dimmer },
                            set: { newValue in
                                dimmer = newValue
                                session.setLevel(attribute: profile.dimmerName, value: newValue)
                            }
                        ), in: 0...1)
                    }
                    if profile.hasRGB {
                        Text("Color").font(.subheadline.weight(.semibold))
                        ColorPicker("Mix", selection: Binding(
                            get: { color },
                            set: { newColor in
                                color = newColor
                                let rgb = rgbComponents(newColor)
                                session.setLevel(attribute: "red", value: rgb.0)
                                session.setLevel(attribute: "green", value: rgb.1)
                                session.setLevel(attribute: "blue", value: rgb.2)
                            }
                        ), supportsOpacity: false)
                    }
                    if profile.hasPanTilt {
                        Text("Pan / tilt").font(.subheadline.weight(.semibold))
                        panTiltPad
                    }
                    if let beamName = profile.beamName {
                        labeled("Beam · \(beamName)", beam)
                        Slider(value: Binding(
                            get: { beam },
                            set: { newValue in
                                beam = newValue
                                session.setLevel(attribute: beamName, value: newValue)
                            }
                        ), in: 0...1)
                    }
                    if !profile.extras.isEmpty {
                        Text("More").font(.subheadline.weight(.semibold))
                        ForEach(profile.extras, id: \.self) { attribute in
                            ExtraSlider(attribute: attribute)
                        }
                    }
                    Toggle("Never move in black", isOn: neverMoveBinding)
                        .toggleStyle(.checkbox)
                    if let cueID = session.selectedCueID {
                        Toggle("Blackout while moving into this cue", isOn: blackoutBinding(cueID))
                            .toggleStyle(.checkbox)
                    }
                    HStack {
                        Button("Record cue") { session.recordProgrammer(named: "", fade: 2) }
                            .disabled(!session.programmerOn)
                            .accessibilityIdentifier("record-cue")
                        Button("Store to cue") { session.storeIntoSelectedCue() }
                        Button("Update") { session.applyProgrammer(.update) }
                            .disabled(!session.programmerOn || session.selectedCueID == nil)
                        Button("Merge") { session.applyProgrammer(.merge) }
                            .disabled(!session.programmerOn || session.selectedCueID == nil)
                        Button("Clear") { session.clearProgrammer() }
                            .disabled(!session.programmerOn)
                    }
                    .buttonStyle(ConsoleChipStyle(selected: true))
                    if session.programmerOn {
                        Text("Programmer is live and overrides playbacks.")
                            .font(.caption)
                            .foregroundStyle(ConsoleTheme.secondary)
                    }
                }
            }
            .padding(14)
        }
        .background(ConsoleTheme.panel)
        .onAppear(perform: pull)
        .onChange(of: session.selectedFixtureIDs) { _, _ in pull() }
    }

    private var panTiltPad: some View {
        GeometryReader { geo in
            ZStack {
                RoundedRectangle(cornerRadius: 10).fill(ConsoleTheme.raised)
                Circle()
                    .fill(Color.white)
                    .frame(width: 16, height: 16)
                    .position(x: pan * geo.size.width, y: (1 - tilt) * geo.size.height)
                Text("Tilt")
                    .font(.caption2)
                    .foregroundStyle(ConsoleTheme.secondary)
                    .position(x: 24, y: 12)
            }
            .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                pan = min(1, max(0, value.location.x / max(geo.size.width, 1)))
                tilt = min(1, max(0, 1 - value.location.y / max(geo.size.height, 1)))
                session.setLevel(attribute: "pan", value: pan)
                session.setLevel(attribute: "tilt", value: tilt)
            })
        }
        .frame(height: 160)
    }

    private var selectionTitle: String {
        let names = session.show.fixtures.filter { session.selectedFixtureIDs.contains($0.id) }.map(\.name)
        return names.prefix(3).joined(separator: ", ")
    }

    private var addressLine: String {
        session.show.fixtures
            .filter { session.selectedFixtureIDs.contains($0.id) }
            .map { "U\($0.universe).\($0.address)" }
            .joined(separator: "  ")
    }

    private var profile: SelectionProfile {
        SelectionProfile(show: session.show, ids: session.selectedFixtureIDs)
    }

    private var neverMoveBinding: Binding<Bool> {
        Binding(
            get: {
                let chosen = session.show.fixtures.filter { session.selectedFixtureIDs.contains($0.id) }
                return !chosen.isEmpty && chosen.allSatisfy(\.neverMoveInBlack)
            },
            set: { value in
                for id in session.selectedFixtureIDs {
                    session.updateFixture(id) { $0.neverMoveInBlack = value }
                }
            }
        )
    }

    private func blackoutBinding(_ cueID: String) -> Binding<Bool> {
        Binding(
            get: {
                guard let cue = session.show.cues.first(where: { $0.id == cueID }) else { return false }
                return session.selectedFixtureIDs.allSatisfy { cue.blackoutWhileMoving.contains($0) }
            },
            set: { _ in
                for id in session.selectedFixtureIDs {
                    session.toggleBlackoutWhileMoving(fixture: id, cue: cueID)
                }
            }
        )
    }

    private func labeled(_ title: String, _ value: Double) -> some View {
        HStack {
            Text(title).font(.subheadline.weight(.semibold))
            Spacer()
            Text(DMXDisplay.text(value, mode: valueDisplay))
                .font(.caption.monospacedDigit())
                .foregroundStyle(ConsoleTheme.secondary)
                .onTapGesture { valueDisplay = ["percent": "dmx", "dmx": "hex"][valueDisplay] ?? "percent" }
                .help("Click to switch between %, 0-255 and hex")
        }
    }

    private func pull() {
        guard let fixture = session.show.fixtures.first(where: { session.selectedFixtureIDs.contains($0.id) }) else { return }
        let profile = self.profile
        if profile.hasDimmer {
            dimmer = session.displayedLevel(fixture: fixture.id, attribute: profile.dimmerName)
        }
        if profile.hasRGB {
            let red = session.displayedLevel(fixture: fixture.id, attribute: "red")
            let green = session.displayedLevel(fixture: fixture.id, attribute: "green")
            let blue = session.displayedLevel(fixture: fixture.id, attribute: "blue")
            color = Color(red: red, green: green, blue: blue)
        }
        if profile.hasPanTilt {
            pan = session.displayedLevel(fixture: fixture.id, attribute: "pan")
            tilt = session.displayedLevel(fixture: fixture.id, attribute: "tilt")
        }
        if let beamName = profile.beamName {
            beam = session.displayedLevel(fixture: fixture.id, attribute: beamName)
        }
    }

    private func rgbComponents(_ color: Color) -> (Double, Double, Double) {
        let resolved = NSColor(color).usingColorSpace(.sRGB) ?? NSColor(color)
        return (Double(resolved.redComponent), Double(resolved.greenComponent), Double(resolved.blueComponent))
    }
}

struct SelectionProfile {
    var hasDimmer = false
    var dimmerName = "dimmer"
    var hasRGB = false
    var hasPanTilt = false
    var beamName: String?
    var extras: [String] = []

    init(show: Show, ids: Set<String>) {
        var extra: [String] = []
        for fixture in show.fixtures where ids.contains(fixture.id) {
            let channels = FixtureMath.channels(of: fixture, in: show).filter { !$0.gap }
            if let dimmer = channels.first(where: { $0.kind == .intensity }) {
                hasDimmer = true
                dimmerName = dimmer.attribute
            }
            let names = Set(channels.map { $0.attribute.lowercased() })
            if names.contains("red"), names.contains("green"), names.contains("blue") { hasRGB = true }
            if names.contains("pan"), names.contains("tilt") { hasPanTilt = true }
            if beamName == nil, let beam = channels.first(where: { $0.kind == .beam }) {
                beamName = beam.attribute
            }
            for channel in channels {
                let key = channel.attribute.lowercased()
                let reserved = key == "dimmer" || key == "red" || key == "green" || key == "blue" || key == "pan" || key == "tilt" || key == beamName?.lowercased()
                if !reserved && !extra.contains(channel.attribute) { extra.append(channel.attribute) }
            }
        }
        extras = extra
    }
}

struct ExtraSlider: View {
    @EnvironmentObject private var session: ShowSession
    var attribute: String
    @State private var value = 0.0

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(attribute).font(.caption)
            Slider(value: Binding(
                get: { value },
                set: { newValue in
                    value = newValue
                    session.setLevel(attribute: attribute, value: newValue)
                }
            ), in: 0...1)
        }
        .onAppear {
            if let fixture = session.show.fixtures.first(where: { session.selectedFixtureIDs.contains($0.id) }) {
                value = session.displayedLevel(fixture: fixture.id, attribute: attribute)
            }
        }
    }
}

struct CueEditor: View {
    @EnvironmentObject private var session: ShowSession
    @State private var recordName = ""
    @State private var recordFade = 2.0

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            playbackColumn.frame(width: 200)
            Rectangle().fill(ConsoleTheme.line).frame(width: 1)
            cueColumn.frame(width: 180)
            Rectangle().fill(ConsoleTheme.line).frame(width: 1)
            detail.frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(ConsoleTheme.panel)
    }

    private var playbackColumn: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Cue lists").font(.caption.weight(.bold))
                Spacer()
                Button("New") { session.addCueList() }.buttonStyle(ConsoleChipStyle(selected: false))
            }
            ScrollView {
                VStack(spacing: 4) {
                    ForEach(session.show.playbacks, id: \.id) { playback in
                        Button {
                            session.selectedPlaybackID = playback.id
                            session.selectedCueID = playback.cueIDs.first
                        } label: {
                            HStack {
                                Circle().fill(ConsoleTheme.playback(playback.id, order: session.playbackOrder)).frame(width: 8, height: 8)
                                VStack(alignment: .leading) {
                                    Text(playback.name).lineLimit(1)
                                    Text("Priority \(playback.priority)").font(.caption2).foregroundStyle(ConsoleTheme.secondary)
                                }
                                Spacer()
                            }
                            .padding(6)
                            .background(RoundedRectangle(cornerRadius: 6).fill(session.selectedPlaybackID == playback.id ? ConsoleTheme.raised : Color.clear))
                        }
                        .buttonStyle(.plain)
                        .assignControl(HotkeyLearn(action: .go, playbackID: playback.id))
                    }
                }
            }
        }
        .padding(8)
    }

    private var cueColumn: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Cues").font(.caption.weight(.bold))
                Spacer()
                Button("Add") { session.addCue() }.buttonStyle(ConsoleChipStyle(selected: false))
            }
            ScrollView {
                VStack(spacing: 4) {
                    if let playback = session.selectedPlayback {
                        ForEach(Array(playback.cueIDs.enumerated()), id: \.element) { offset, cueID in
                            let cue = session.show.cues.first { $0.id == cueID }
                            Button {
                                session.selectedCueID = cueID
                            } label: {
                                HStack {
                                    Text("\(offset + 1)")
                                        .font(.caption.monospacedDigit())
                                        .foregroundStyle(ConsoleTheme.secondary)
                                    Text(cue?.name ?? cueID).lineLimit(1)
                                    Spacer()
                                    if cue?.links.isEmpty == false {
                                        Image(systemName: "link")
                                            .font(.caption2)
                                            .foregroundStyle(ConsoleTheme.secondary)
                                    }
                                    if cue?.effects.isEmpty == false {
                                        Image(systemName: "waveform")
                                            .font(.caption2)
                                            .foregroundStyle(ConsoleTheme.secondary)
                                    }
                                }
                                .padding(6)
                                .background(RoundedRectangle(cornerRadius: 6).fill(session.selectedCueID == cueID ? ConsoleTheme.raised : Color.clear))
                            }
                            .buttonStyle(.plain)
                            .assignControl(HotkeyLearn(action: .cue, playbackID: playback.id, cueID: cueID))
                        }
                    }
                }
            }
        }
        .padding(8)
    }

    @ViewBuilder
    private var detail: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                recordBar
                if let playback = session.selectedPlayback {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        TextField("List name", text: playbackName(playback.id))
                        Button("Delete list") { session.deleteSelectedPlayback() }
                            .buttonStyle(ConsoleChipStyle(selected: false))
                    }
                    HStack {
                        Stepper("Priority \(playback.priority)", value: playbackInt(playback.id, \.priority), in: 0...999_999)
                        Toggle("Tracking", isOn: playbackBool(playback.id, \.tracking)).toggleStyle(.checkbox)
                        Toggle("Move in black", isOn: playbackBool(playback.id, \.moveInBlack)).toggleStyle(.checkbox)
                    }
                    HStack {
                        Picker("Button", selection: playbackEnum(playback.id, \.button)) {
                            ForEach(ButtonMode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                        }
                        .frame(width: 160)
                        Picker("Fader", selection: playbackEnum(playback.id, \.faderMode)) {
                            ForEach(FaderMode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                        }
                        .frame(width: 160)
                        Toggle("Dimmer HTP", isOn: playbackBool(playback.id, \.dimmerHTP)).toggleStyle(.checkbox)
                    }
                    HStack {
                        Toggle("Wrap", isOn: playbackBool(playback.id, \.wrapAround)).toggleStyle(.checkbox)
                        Toggle("Up on launch", isOn: playbackBool(playback.id, \.activateAtStartup)).toggleStyle(.checkbox)
                        TextField("Exclusive group", text: exclusiveGroup(playback.id))
                            .frame(maxWidth: 180)
                    }
                    LinkEditor(links: playback.links) { links in
                        session.updatePlayback(playback.id) { $0.links = links }
                    }
                    if let cue = session.show.cues.first(where: { $0.id == session.selectedCueID }) {
                        Divider().overlay(ConsoleTheme.line)
                        cueForm(cue)
                    }
                }
                .padding(8)
                } else {
                    Text("Record a look to make the first cue list, or use New above.")
                        .foregroundStyle(ConsoleTheme.secondary)
                        .padding(8)
                }
            }
            .padding(8)
        }
    }

    private var recordBar: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Record").font(.caption.weight(.bold))
            HStack {
                TextField("Cue name", text: $recordName, prompt: Text(nextCueName))
                    .textFieldStyle(.roundedBorder)
                    .accessibilityIdentifier("record-cue-name")
                Stepper(value: $recordFade, in: 0...60, step: 0.5) {
                    Text("Fade \(String(format: "%.1f", recordFade)) s")
                        .frame(width: 88, alignment: .leading)
                }
            }
            HStack {
                Button("Record cue") {
                    session.recordProgrammer(named: recordName, fade: recordFade)
                    recordName = ""
                }
                .disabled(session.locked || !session.programmerOn)
                .accessibilityIdentifier("record-cue")
                Button("Update") { session.applyProgrammer(.update) }
                    .disabled(session.locked || !session.programmerOn || session.selectedCueID == nil)
                Button("Merge") { session.applyProgrammer(.merge) }
                    .disabled(session.locked || !session.programmerOn || session.selectedCueID == nil)
                Button("Clear programmer") { session.clearProgrammer() }
                    .disabled(!session.programmerOn)
            }
            .buttonStyle(ConsoleChipStyle(selected: false))
            Text(session.programmerOn
                 ? "Record makes a new cue from the programmer, names it, and clears the programmer so Go can fade it in."
                 : "Select fixtures, set a level or a color, then name the cue and record it.")
                .font(.caption2)
                .foregroundStyle(ConsoleTheme.secondary)
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
    }

    private var nextCueName: String {
        "Cue \(session.show.cues.count + 1)"
    }

    private func cueForm(_ cue: Cue) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                TextField("Cue name", text: cueName(cue.id))
                Button("Delete cue") { session.deleteSelectedCue() }
                    .buttonStyle(ConsoleChipStyle(selected: false))
            }
            HStack {
                timingField("Fade in", cue.id, \.fadeIn)
                timingField("Fade out", cue.id, \.fadeOut)
                timingField("Delay", cue.id, \.delay)
                timingField("Snap", cue.id, \.snapDelay)
            }
            HStack {
                Toggle("Full rig", isOn: cueBool(cue.id, \.fullRig)).toggleStyle(.checkbox)
                Toggle("Cue only", isOn: cueBool(cue.id, \.cueOnly)).toggleStyle(.checkbox)
                Toggle("Don't pre-position", isOn: cueBool(cue.id, \.dontPrePosition)).toggleStyle(.checkbox)
            }
            if cue.fullRig {
                Picker("Scope", selection: fullRigGroup(cue.id)) {
                    Text("Whole patch").tag("")
                    ForEach(session.show.groups, id: \.id) { group in
                        Text(group.name).tag(group.id)
                    }
                }
                .frame(maxWidth: 280)
            }
            Text("Blackout while moving")
                .font(.caption.weight(.semibold))
                .foregroundStyle(ConsoleTheme.secondary)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 6)], alignment: .leading, spacing: 4) {
                ForEach(session.show.fixtures, id: \.id) { fixture in
                    Toggle(fixture.name, isOn: movingBlackout(cue.id, fixture.id))
                        .toggleStyle(.checkbox)
                }
            }
            Button("MIDI learn GO for this list") {
                session.learn(action: .go, playback: session.selectedPlaybackID)
            }
            .buttonStyle(ConsoleChipStyle(selected: false))
            LinkEditor(links: cue.links, ownerCueID: cue.id) { links in
                session.updateCue(cue.id) { $0.links = links }
            }
            CueEffectEditor(effects: cue.effects, previewingID: session.previewingEffectID, onPreview: { session.toggleSpatialPreview($0) }) { body in
                session.updateCue(cue.id) { body(&$0.effects) }
            }
        }
    }

    private func timingField(_ title: String, _ id: String, _ key: WritableKeyPath<Cue, Double>) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.caption2).foregroundStyle(ConsoleTheme.secondary)
            TextField(title, value: cueDouble(id, key), format: TimeEntryStyle())
                .textFieldStyle(.roundedBorder)
                .frame(width: 72)
        }
    }

    private func playbackName(_ id: String) -> Binding<String> {
        Binding(
            get: { session.show.playbacks.first { $0.id == id }?.name ?? "" },
            set: { value in session.updatePlayback(id) { $0.name = value } }
        )
    }

    private func exclusiveGroup(_ id: String) -> Binding<String> {
        Binding(
            get: { session.show.playbacks.first { $0.id == id }?.exclusiveGroup ?? "" },
            set: { value in session.updatePlayback(id) { $0.exclusiveGroup = value.isEmpty ? nil : value } }
        )
    }

    private func playbackInt(_ id: String, _ key: WritableKeyPath<Playback, Int>) -> Binding<Int> {
        Binding(
            get: { session.show.playbacks.first { $0.id == id }?[keyPath: key] ?? 0 },
            set: { value in session.updatePlayback(id) { $0[keyPath: key] = value } }
        )
    }

    private func playbackBool(_ id: String, _ key: WritableKeyPath<Playback, Bool>) -> Binding<Bool> {
        Binding(
            get: { session.show.playbacks.first { $0.id == id }?[keyPath: key] ?? false },
            set: { value in session.updatePlayback(id) { $0[keyPath: key] = value } }
        )
    }

    private func playbackEnum<T>(_ id: String, _ key: WritableKeyPath<Playback, T>) -> Binding<T> where T: Equatable {
        Binding(
            get: { session.show.playbacks.first { $0.id == id }![keyPath: key] },
            set: { value in session.updatePlayback(id) { $0[keyPath: key] = value } }
        )
    }

    private func cueName(_ id: String) -> Binding<String> {
        Binding(
            get: { session.show.cues.first { $0.id == id }?.name ?? "" },
            set: { value in session.updateCue(id) { $0.name = value } }
        )
    }

    private func cueDouble(_ id: String, _ key: WritableKeyPath<Cue, Double>) -> Binding<Double> {
        Binding(
            get: { session.show.cues.first { $0.id == id }?[keyPath: key] ?? 0 },
            set: { value in session.updateCue(id) { $0[keyPath: key] = value } }
        )
    }

    private func cueBool(_ id: String, _ key: WritableKeyPath<Cue, Bool>) -> Binding<Bool> {
        Binding(
            get: { session.show.cues.first { $0.id == id }?[keyPath: key] ?? false },
            set: { value in session.updateCue(id) { $0[keyPath: key] = value } }
        )
    }

    private func fullRigGroup(_ id: String) -> Binding<String> {
        Binding(
            get: { session.show.cues.first { $0.id == id }?.fullRigGroup ?? "" },
            set: { value in session.updateCue(id) { $0.fullRigGroup = value.isEmpty ? nil : value } }
        )
    }

    private func movingBlackout(_ cueID: String, _ fixtureID: String) -> Binding<Bool> {
        Binding(
            get: { session.show.cues.first { $0.id == cueID }?.blackoutWhileMoving.contains(fixtureID) ?? false },
            set: { _ in session.toggleBlackoutWhileMoving(fixture: fixtureID, cue: cueID) }
        )
    }
}

struct OutputPane: View {
    @EnvironmentObject private var session: ShowSession
    @State private var draft = ShowSettings()
    @State private var ready = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Output")
                    .font(.title2.weight(.semibold))
                Text("Loopback keeps DMX on this Mac. Art-Net and sACN unicast use the target IP. An ENTTEC Storm10 has ten ports: port 1 is Art-Net universe 0 when the offset is -1, and sACN universe 1.")
                Text("The 2002 show was saved for ENTTEC ESP Net, and the file does not contain an IP address. Before this console can drive the Storm, open the Storm's web page and switch that port from ESP Net to Art-Net or sACN. ESP Net itself is not spoken here yet.")
                    .foregroundStyle(ConsoleTheme.go)
                    .foregroundStyle(ConsoleTheme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Picker("Protocol", selection: $draft.outputProtocol) {
                    Text("Loopback").tag(OutputProtocol.loopback)
                    Text("Art-Net").tag(OutputProtocol.artnet)
                    Text("sACN").tag(OutputProtocol.sacn)
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 420)
                HStack {
                    Text("Target IP")
                    TextField("127.0.0.1", text: $draft.outputHost)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 180)
                        .disabled(draft.outputProtocol == .loopback)
                    if draft.outputProtocol == .sacn {
                        Toggle("Multicast", isOn: $draft.sacnMulticast).toggleStyle(.checkbox)
                    }
                }
                if draft.outputProtocol != .loopback && draft.outputHost != "127.0.0.1" && draft.outputHost != "localhost" && !(draft.outputProtocol == .sacn && draft.sacnMulticast) {
                    Text("Apply will send DMX to \(draft.outputHost).")
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(ConsoleTheme.blackout)
                }
                HStack {
                    Stepper("Art-Net offset \(draft.artNetUniverseOffset)", value: $draft.artNetUniverseOffset, in: -1...100)
                    Stepper("sACN priority \(draft.sacnPriority)", value: $draft.sacnPriority, in: 0...200)
                }
                HStack {
                    Text("Source name")
                    TextField("LightEngine", text: $draft.sacnSourceName)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 200)
                    Stepper("OSC \(draft.oscPort)", value: $draft.oscPort, in: 1...65535)
                }
                HStack {
                    Stepper(String(format: "MIB delay %.1fs", draft.mibDelay), value: $draft.mibDelay, in: 0...30, step: 0.5)
                    Stepper(String(format: "MIB fade %.1fs", draft.mibFade), value: $draft.mibFade, in: 0...30, step: 0.5)
                    Stepper(String(format: "Dark below %.0f%%", draft.mibThreshold * 100), value: $draft.mibThreshold, in: 0...0.2, step: 0.01)
                }
                Stepper("Refresh \(Int(draft.refreshHz)) Hz", value: $draft.refreshHz, in: 1...44, step: 1)
                HStack {
                    Text("Admin code")
                    SecureField("Code", text: $draft.adminCode)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 140)
                }
                Text("Visualizer")
                    .font(.headline)
                Text("Sends the same DMX to BlenderDMX without moving the Storm10 ports. Art-Net universe 0 is show universe 1. sACN uses the show universe number. Start BlenderDMX and turn its input on before sending.")
                    .font(.callout)
                    .foregroundStyle(ConsoleTheme.secondary)
                HStack {
                    Button("Send to visualizer") {
                        draft.visualizer = .artnet
                        draft.visualizerHost = "127.0.0.1"
                    }
                    Picker("Link", selection: $draft.visualizer) {
                        Text("Off").tag(VisualizerLink.none)
                        Text("Art-Net").tag(VisualizerLink.artnet)
                        Text("sACN").tag(VisualizerLink.sacn)
                    }
                    .frame(width: 220)
                    TextField("127.0.0.1", text: $draft.visualizerHost)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 140)
                        .disabled(draft.visualizer == .none)
                }
                .buttonStyle(ConsoleChipStyle(selected: false))
                Text("Storm10 ports")
                    .font(.headline)
                if universes.isEmpty {
                    Text("Patch a fixture to map its universe to a port.")
                        .foregroundStyle(ConsoleTheme.secondary)
                }
                ForEach(universes, id: \.self) { universe in
                    Stepper("Show universe \(universe) → port \(port(for: universe))", value: portBinding(universe), in: 1...10)
                }
                Button("Apply output") { session.applySettings(draft) }
                    .buttonStyle(ConsoleChipStyle(selected: true))
                Text(session.status)
                    .font(.caption)
                    .foregroundStyle(ConsoleTheme.secondary)
                Text("MIDI")
                    .font(.headline)
                Text("Learn a note from a cue list, or from Live. ProPresenter and Ableton both send note on/off.")
                    .font(.callout)
                    .foregroundStyle(ConsoleTheme.secondary)
                if session.show.midi.isEmpty {
                    Text("No notes learned yet.")
                        .foregroundStyle(ConsoleTheme.secondary)
                }
                ForEach(Array(session.show.midi.enumerated()), id: \.offset) { index, binding in
                    HStack {
                        Text("Ch \(binding.channel) · note \(binding.note) · \(binding.action.rawValue)")
                        Text(binding.playbackID ?? binding.cueName ?? "")
                            .foregroundStyle(ConsoleTheme.secondary)
                        Spacer()
                        Button("Remove") { session.deleteMIDI(at: IndexSet(integer: index)) }
                            .buttonStyle(ConsoleChipStyle(selected: false))
                    }
                }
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

    private var universes: [Int] {
        Array(Set(session.show.fixtures.map(\.universe))).sorted()
    }

    private func port(for universe: Int) -> Int {
        draft.storm10.first { $0.universe == universe }?.port ?? min(10, max(1, universe))
    }

    private func portBinding(_ universe: Int) -> Binding<Int> {
        Binding(
            get: { port(for: universe) },
            set: { newValue in
                draft.storm10.removeAll { $0.universe == universe }
                draft.storm10.append(StormPortMap(universe: universe, port: newValue))
                draft.storm10.sort { $0.universe < $1.universe }
            }
        )
    }
}

struct LinkEditor: View {
    @EnvironmentObject private var session: ShowSession
    var links: [LinkedAction]
    var ownerCueID: String? = nil
    var onChange: ([LinkedAction]) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Label("Links", systemImage: "link")
                    .font(.caption.weight(.bold))
                Spacer()
                Button("Add") { onChange(links + [fresh()]) }
                    .buttonStyle(ConsoleChipStyle(selected: false))
            }
            Text("Runs with this cue or playback. The target does not run them back.")
                .font(.caption2)
                .foregroundStyle(ConsoleTheme.secondary)
            ForEach(links) { link in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Picker("When", selection: binding(link.id, \.when)) {
                            Text("On").tag(LinkWhen.activate)
                            Text("Off").tag(LinkWhen.release)
                        }
                        .frame(width: 90)
                        Picker("Do", selection: binding(link.id, \.verb)) {
                            ForEach(LinkVerb.allCases, id: \.self) { verb in
                                Text(verb.rawValue).tag(verb)
                            }
                        }
                        .frame(width: 120)
                        Picker("Playback", selection: playbackBinding(link.id)) {
                            Text("Choose").tag("")
                            ForEach(session.show.playbacks, id: \.id) { playback in
                                Text(playback.name).tag(playback.id)
                            }
                        }
                        Button("Remove") { onChange(links.filter { $0.id != link.id }) }
                            .buttonStyle(ConsoleChipStyle(selected: false))
                        if let ownerCueID {
                            Text("Macro")
                                .font(.caption2)
                                .assignControl(HotkeyLearn(action: .macro, cueID: ownerCueID))
                        }
                    }
                    HStack {
                        if let playbackID = link.playbackID, !playbackID.isEmpty {
                            Picker("Cue", selection: cueBinding(link.id, playbackID)) {
                                Text("Whole playback").tag("")
                                ForEach(cues(on: playbackID), id: \.id) { cue in
                                    Text(cue.name).tag(cue.id)
                                }
                            }
                            .frame(maxWidth: 220)
                        }
                        if link.verb == .goto && link.cueID == nil {
                            Stepper("Cue \(link.cueNumber ?? 1)", value: cueNumberBinding(link.id), in: 1...64)
                        }
                        if link.verb == .fader {
                            Text("Level")
                                .font(.caption2)
                                .foregroundStyle(ConsoleTheme.secondary)
                            TextField("Level", value: levelBinding(link.id), format: .number)
                                .textFieldStyle(.roundedBorder)
                                .frame(width: 64)
                        }
                        Text("Delay")
                            .font(.caption2)
                            .foregroundStyle(ConsoleTheme.secondary)
                        TextField("Delay", value: binding(link.id, \.delay), format: .number)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 64)
                        Text("s")
                            .font(.caption2)
                            .foregroundStyle(ConsoleTheme.secondary)
                    }
                }
                .padding(6)
                .background(RoundedRectangle(cornerRadius: 6).fill(Color.white.opacity(0.03)))
            }
        }
    }

    private func fresh() -> LinkedAction {
        let playbackID = session.selectedPlaybackID ?? session.show.playbacks.first?.id
        return LinkedAction(id: "link-\(UUID().uuidString.prefix(8))", playbackID: playbackID, verb: .activate)
    }

    private func cues(on playbackID: String) -> [Cue] {
        let ids = session.show.playbacks.first { $0.id == playbackID }?.cueIDs ?? []
        return ids.compactMap { id in session.show.cues.first { $0.id == id } }
    }

    private func binding<T>(_ id: String, _ key: WritableKeyPath<LinkedAction, T>) -> Binding<T> where T: Equatable {
        Binding(
            get: { links.first { $0.id == id }![keyPath: key] },
            set: { value in
                onChange(links.map { link in
                    guard link.id == id else { return link }
                    var copy = link
                    copy[keyPath: key] = value
                    return copy
                })
            }
        )
    }

    private func playbackBinding(_ id: String) -> Binding<String> {
        Binding(
            get: { links.first { $0.id == id }?.playbackID ?? "" },
            set: { value in
                onChange(links.map { link in
                    guard link.id == id else { return link }
                    var copy = link
                    copy.playbackID = value.isEmpty ? nil : value
                    if let cueID = copy.cueID, session.show.playbacks.first(where: { $0.id == value })?.cueIDs.contains(cueID) != true {
                        copy.cueID = nil
                    }
                    return copy
                })
            }
        )
    }

    private func cueBinding(_ id: String, _ playbackID: String) -> Binding<String> {
        Binding(
            get: { links.first { $0.id == id }?.cueID ?? "" },
            set: { value in
                onChange(links.map { link in
                    guard link.id == id else { return link }
                    var copy = link
                    copy.playbackID = playbackID
                    copy.cueID = value.isEmpty ? nil : value
                    return copy
                })
            }
        )
    }

    private func cueNumberBinding(_ id: String) -> Binding<Int> {
        Binding(
            get: { links.first { $0.id == id }?.cueNumber ?? 1 },
            set: { value in
                onChange(links.map { link in
                    guard link.id == id else { return link }
                    var copy = link
                    copy.cueNumber = value
                    return copy
                })
            }
        )
    }

    private func levelBinding(_ id: String) -> Binding<Double> {
        Binding(
            get: { links.first { $0.id == id }?.level ?? 1 },
            set: { value in
                onChange(links.map { link in
                    guard link.id == id else { return link }
                    var copy = link
                    copy.level = min(1, max(0, value))
                    return copy
                })
            }
        )
    }
}

private extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        let value = Int(cleaned, radix: 16) ?? 0x66aaee
        self.init(
            red: Double((value >> 16) & 0xff) / 255,
            green: Double((value >> 8) & 0xff) / 255,
            blue: Double(value & 0xff) / 255
        )
    }
}
