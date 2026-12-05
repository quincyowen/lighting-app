import SwiftUI
import LightEngine
#if canImport(AppKit)
import AppKit
import UniformTypeIdentifiers
#endif

/// Lightkey-style patch window: one tab per universe, a grid of addresses, and edits for the selected fixture.
struct FixtureManagerView: View {
    @EnvironmentObject private var session: ShowSession
    @State private var universe = 1
    @State private var search = ""
    @State private var typeID = "dimmer"
    @State private var modeID = "1ch"
    @State private var count = 1
    @State private var addName = ""
    @State private var selectedID: String?
    @State private var nameDraft = ""
    @State private var numberDraft = ""
    @State private var addressDraft = ""

    private let columns = 32
    private let cellSize: CGFloat = 18
    private let gap: CGFloat = 1

    var body: some View {
        VStack(spacing: 8) {
            tabs
            addBar
            grid
            if let fixture = selectedFixture {
                editor(fixture)
            }
            footer
        }
        .padding(.top, 8)
        .frame(minWidth: 860, minHeight: 620)
        .onAppear { syncType() }
        .onChange(of: typeID) { _, _ in syncMode() }
        .onChange(of: selectedID) { _, _ in pullDrafts() }
    }

    private var tabs: some View {
        let usage = PatchReport.usage(session.show)
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(FixtureManager.universes(in: session.show), id: \.self) { uni in
                    let used = usage[uni] ?? 0
                    Button(FixtureManager.tabTitle(universe: uni, used: used)) {
                        universe = uni
                    }
                    .buttonStyle(.bordered)
                    .tint(universe == uni ? .accentColor : .secondary)
                }
            }
            .padding(.horizontal)
        }
    }

    private var addBar: some View {
        HStack(spacing: 8) {
            Picker("Type", selection: $typeID) {
                ForEach(typeChoices, id: \.id) { type in
                    Text(type.name).tag(type.id)
                }
            }
            .frame(width: 220)
            Picker("Mode", selection: $modeID) {
                ForEach(modes(of: typeID), id: \.id) { mode in
                    Text(mode.name).tag(mode.id)
                }
            }
            .frame(width: 140)
            Stepper("Qty \(count)", value: $count, in: 1...200)
                .frame(width: 120)
            TextField("Name", text: $addName)
                .textFieldStyle(.roundedBorder)
                .frame(width: 120)
            Button("Add") { addFixtures() }
                .keyboardShortcut(.defaultAction)
            Spacer()
            TextField("Search: name, type:aura, u:2, @101", text: $search)
                .textFieldStyle(.roundedBorder)
                .frame(width: 240)
        }
        .padding(.horizontal)
    }

    private var grid: some View {
        let pitch = cellSize + gap
        let width = CGFloat(columns) * pitch - gap
        let height = CGFloat(16) * pitch - gap
        return ScrollView([.horizontal, .vertical]) {
            ZStack(alignment: .topLeading) {
                ForEach(gridCells) { cell in
                    cellView(cell, pitch: pitch)
                }
            }
            .frame(width: width, height: height, alignment: .topLeading)
            .coordinateSpace(name: "patchGrid")
            .padding(4)
        }
    }

    private func cellView(_ cell: FixtureManager.Cell, pitch: CGFloat) -> some View {
        let index = cell.address - 1
        let column = CGFloat(index % columns)
        let row = CGFloat(index / columns)
        let fixture = cell.starts.first.flatMap { id in session.show.fixtures.first { $0.id == id } }
        let number = fixture.flatMap { item in
            session.show.fixtures.firstIndex(where: { $0.id == item.id }).map { FixtureManager.shownNumber(item, index: $0) }
        }
        return RoundedRectangle(cornerRadius: 2)
            .fill(cellColor(cell))
            .overlay(
                Text(number.map(String.init) ?? "\(cell.address)")
                    .font(.system(size: 8))
                    .foregroundStyle(cell.fixtureIDs.isEmpty ? Color.secondary : Color.primary)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 2)
                    .stroke(selectedID != nil && cell.fixtureIDs.contains(selectedID!) ? Color.accentColor : Color.clear, lineWidth: 1.5)
            )
            .frame(width: cellSize, height: cellSize)
            .position(x: column * pitch + cellSize / 2, y: row * pitch + cellSize / 2)
            .help(helpText(cell))
            .onTapGesture {
                selectedID = cell.fixtureIDs.first ?? cell.starts.first
            }
            .modifier(PatchDrag(enabled: !cell.fixtureIDs.isEmpty, gesture: drag(cell)))
    }

    private func drag(_ cell: FixtureManager.Cell) -> some Gesture<DragGesture.Value> {
        DragGesture(minimumDistance: 4, coordinateSpace: .named("patchGrid"))
            .onEnded { value in
                guard let id = cell.starts.first ?? cell.fixtureIDs.first else { return }
                guard let address = FixtureManager.address(
                    atX: Double(value.location.x),
                    y: Double(value.location.y),
                    columns: columns,
                    originX: 0,
                    originY: 0,
                    cellWidth: Double(cellSize),
                    cellHeight: Double(cellSize),
                    gapX: Double(gap),
                    gapY: Double(gap)
                ) else { return }
                session.replaceShow { try FixtureManager.readdress(id, universe: universe, address: address, in: $0) }
                selectedID = id
            }
    }

    private func editor(_ fixture: Fixture) -> some View {
        let type = session.show.fixtureTypes.first { $0.id == fixture.typeID }
        return HStack(spacing: 8) {
            Text("Edit")
                .font(.caption.weight(.semibold))
            TextField("Name", text: $nameDraft)
                .textFieldStyle(.roundedBorder)
                .frame(width: 160)
                .onSubmit { commitName(fixture) }
            TextField("Number", text: $numberDraft)
                .textFieldStyle(.roundedBorder)
                .frame(width: 70)
                .onSubmit { commitNumber(fixture) }
            if let type {
                Picker("Mode", selection: modeBinding(fixture)) {
                    ForEach(type.modes, id: \.id) { mode in
                        Text(mode.name).tag(mode.id)
                    }
                }
                .frame(width: 160)
            }
            Text("U")
            TextField("Universe", value: universeBinding(fixture), format: .number)
                .textFieldStyle(.roundedBorder)
                .frame(width: 60)
            Text("@")
            TextField("Address", text: $addressDraft)
                .textFieldStyle(.roundedBorder)
                .frame(width: 70)
                .onSubmit { commitAddress(fixture) }
            Spacer()
        }
        .padding(.horizontal)
    }

    private var footer: some View {
        let conflicts = gridCells.filter(\.conflict).count
        return HStack {
            Text("\(fixtureCount(for: universe)) fixtures in universe \(universe), \(usedChannels) of 512 channels used")
                .font(.caption)
            if conflicts > 0 {
                Text("\(conflicts) conflicting \(conflicts == 1 ? "address" : "addresses")")
                    .font(.caption)
                    .foregroundStyle(Color.red)
            }
            if !search.isEmpty {
                Text("\(matches.count) match\(matches.count == 1 ? "" : "es")")
                    .font(.caption)
                    .foregroundStyle(Color.accentColor)
            }
            Spacer()
            Button("Export CSV…") { exportCSV() }
        }
        .padding(.horizontal)
        .padding(.bottom, 8)
    }

    private var matches: Set<String> {
        search.isEmpty ? [] : Set(PatchReport.matching(session.show, query: search))
    }

    private var usedChannels: Int {
        PatchReport.usage(session.show)[universe] ?? 0
    }

    private var gridCells: [FixtureManager.Cell] {
        FixtureManager.cells(session.show, universe: universe)
    }

    private var selectedFixture: Fixture? {
        guard let selectedID else { return nil }
        return session.show.fixtures.first { $0.id == selectedID }
    }

    private var typeChoices: [FixtureType] {
        var seen = Set<String>()
        var types: [FixtureType] = []
        for type in session.show.fixtureTypes + OperatorPatch.library() {
            if seen.insert(type.id).inserted { types.append(type) }
        }
        return types.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    private func modes(of typeID: String) -> [FixtureMode] {
        typeChoices.first { $0.id == typeID }?.modes ?? []
    }

    private func cellColor(_ cell: FixtureManager.Cell) -> Color {
        guard let id = cell.fixtureIDs.first else { return Color.primary.opacity(0.04) }
        if cell.conflict { return Color.red.opacity(0.45) }
        if !search.isEmpty { return matches.contains(id) ? Color.accentColor.opacity(0.55) : Color.accentColor.opacity(0.08) }
        return Color.accentColor.opacity(cell.starts.isEmpty ? 0.22 : 0.45)
    }

    private func helpText(_ cell: FixtureManager.Cell) -> String {
        guard let id = cell.fixtureIDs.first, let fixture = session.show.fixtures.first(where: { $0.id == id }) else {
            return "\(cell.address)"
        }
        let dip = PatchMath.dipSwitches(address: fixture.address)
        let switches = dip.enumerated().compactMap { index, isOn in isOn ? "\(index + 1)" : nil }.joined(separator: ", ")
        let clash = cell.conflict ? "  Conflict" : ""
        return "\(fixture.name)  U\(fixture.universe).\(fixture.address)  DIP: \(switches)\(clash)"
    }

    private func fixtureCount(for universe: Int) -> Int {
        session.show.fixtures.filter { $0.universe == universe }.count
    }

    private func addFixtures() {
        let type = typeID
        let mode = modeID
        let name = addName
        let copies = count
        let target = universe
        session.replaceShow { show in
            try FixtureManager.add(typeID: type, modeID: mode, name: name, count: copies, universe: target, to: show)
        }
    }

    private func commitName(_ fixture: Fixture) {
        let draft = nameDraft
        session.replaceShow { try FixtureManager.setName(fixture.id, name: draft, in: $0) }
    }

    private func commitNumber(_ fixture: Fixture) {
        guard let number = Int(numberDraft.trimmingCharacters(in: .whitespaces)) else {
            session.alertText = "Fixture number must be from 1 to 9999"
            return
        }
        session.replaceShow { try FixtureManager.setNumber(fixture.id, number: number, in: $0) }
    }

    private func commitAddress(_ fixture: Fixture) {
        guard let address = Int(addressDraft.trimmingCharacters(in: .whitespaces)) else {
            session.alertText = "Address must be from 1 to 512"
            return
        }
        session.replaceShow { try FixtureManager.readdress(fixture.id, universe: fixture.universe, address: address, in: $0) }
    }

    private func modeBinding(_ fixture: Fixture) -> Binding<String> {
        Binding(
            get: { session.show.fixtures.first { $0.id == fixture.id }?.modeID ?? fixture.modeID },
            set: { mode in
                session.replaceShow { try FixtureManager.setMode(fixture.id, modeID: mode, in: $0) }
            }
        )
    }

    private func universeBinding(_ fixture: Fixture) -> Binding<Int> {
        Binding(
            get: { session.show.fixtures.first { $0.id == fixture.id }?.universe ?? fixture.universe },
            set: { universe in
                let address = session.show.fixtures.first { $0.id == fixture.id }?.address ?? fixture.address
                session.replaceShow { try FixtureManager.readdress(fixture.id, universe: universe, address: address, in: $0) }
            }
        )
    }

    private func pullDrafts() {
        guard let fixture = selectedFixture else { return }
        nameDraft = fixture.name
        let index = session.show.fixtures.firstIndex(where: { $0.id == fixture.id }) ?? 0
        numberDraft = String(FixtureManager.shownNumber(fixture, index: index))
        addressDraft = String(fixture.address)
    }

    private func syncType() {
        if typeChoices.contains(where: { $0.id == typeID }) {
            syncMode()
        } else if let first = typeChoices.first {
            typeID = first.id
            modeID = first.modes.first?.id ?? modeID
        }
    }

    private func syncMode() {
        let list = modes(of: typeID)
        if !list.contains(where: { $0.id == modeID }) {
            modeID = list.first?.id ?? modeID
        }
    }

    private func exportCSV() {
        #if canImport(AppKit)
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.commaSeparatedText]
        panel.nameFieldStringValue = (session.show.name + " patch").replacingOccurrences(of: "/", with: "-").replacingOccurrences(of: ":", with: "-") + ".csv"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try PatchReport.csv(session.show).write(to: url, atomically: true, encoding: .utf8)
        } catch {
            NSSound.beep()
        }
        #endif
    }
}

/// Applies a drag only to occupied addresses so empty cells still scroll.
private struct PatchDrag: ViewModifier {
    var enabled: Bool
    var gesture: AnyGesture<DragGesture.Value>

    init<G: Gesture>(enabled: Bool, gesture: G) where G.Value == DragGesture.Value {
        self.enabled = enabled
        self.gesture = AnyGesture(gesture)
    }

    func body(content: Content) -> some View {
        if enabled {
            content.highPriorityGesture(gesture)
        } else {
            content
        }
    }
}

struct FixtureManagerView_Previews: PreviewProvider {
    static var previews: some View {
        FixtureManagerView()
    }
}
