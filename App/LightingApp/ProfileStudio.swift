import AppKit
import SwiftUI
import UniformTypeIdentifiers
import LightEngine

struct ProfileStudio: View {
    @EnvironmentObject private var session: ShowSession
    @State private var draft = FixtureTemplates.named("par-rgb") ?? FixtureTemplates.all[0]
    @State private var modeIndex = 0
    @State private var channelIndex = 0
    @State private var message = ""

    private var readOnly: Bool { ProfileCopy.isReadOnly(draft) }

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            library.frame(width: 220)
            Rectangle().fill(ConsoleTheme.line).frame(width: 1)
            editor
        }
        .background(ConsoleTheme.panel)
        .onDisappear { finishEditing() }
    }

    private var library: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text("In this show").font(.caption.weight(.bold))
                ForEach(session.show.fixtureTypes, id: \.id) { type in
                    profileRow(type, load: { loadShow(type) })
                }
                Text("Templates").font(.caption.weight(.bold)).padding(.top, 8)
                ForEach(FixtureTemplates.all, id: \.id) { type in
                    profileRow(type, load: { loadTemplate(type) })
                }
                Text("Your library").font(.caption.weight(.bold)).padding(.top, 8)
                if session.userProfiles.isEmpty {
                    Text("Built-in and imported profiles are read-only.").font(.caption2).foregroundStyle(ConsoleTheme.secondary)
                }
                ForEach(session.userProfiles, id: \.id) { profile in
                    Button(profile.name) { load(profile) }
                        .buttonStyle(ConsoleChipStyle(selected: draft.id == profile.id))
                }
                Text(GelLibrary.disclaimer).font(.caption2).foregroundStyle(ConsoleTheme.secondary).padding(.top, 8)
            }
            .padding(10)
        }
    }

    private var editor: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                if readOnly {
                    Button("Edit") { edit(draft) }
                        .buttonStyle(ConsoleChipStyle(selected: true))
                }
                if let source = draft.sourceName {
                    Text("Copied from \(source)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(ConsoleTheme.secondary)
                }
                VStack(alignment: .leading, spacing: 10) {
                TextField("Name", text: Binding(get: { draft.name }, set: { draft.name = $0; commit() }))
                TextField("Manufacturer", text: Binding(get: { draft.manufacturer ?? "" }, set: { draft.manufacturer = $0; commit() }))
                TextField("Model", text: Binding(get: { draft.model ?? "" }, set: { draft.model = $0; commit() }))
                if draft.modes.indices.contains(modeIndex) {
                    Picker("Mode", selection: $modeIndex) {
                        ForEach(draft.modes.indices, id: \.self) { index in
                            Text(draft.modes[index].name).tag(index)
                        }
                    }
                    channelList
                    if draft.modes[modeIndex].channels.indices.contains(channelIndex) {
                        channelEditor
                    }
                    geometryEditor
                }
                HStack {
                    Button("New channel") { addChannel() }
                    Button("Save to library") { commit(); message = "Saved \(draft.name)" }
                }
                .buttonStyle(ConsoleChipStyle(selected: false))
                }
                .disabled(readOnly)
                HStack {
                    Button("Add to show") {
                        session.addProfileToShow(draft)
                        message = "\(draft.name) is in the show"
                    }
                    Button("Export JSON") { session.exportProfile(draft, gdtf: false) }
                    Button("Export GDTF") { session.exportProfile(draft, gdtf: true) }
                }
                .buttonStyle(ConsoleChipStyle(selected: false))
                if !message.isEmpty {
                    Text(message).font(.caption).foregroundStyle(ConsoleTheme.secondary)
                }
            }
            .padding(12)
        }
    }

    private var channelList: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                ForEach(draft.modes[modeIndex].channels.indices, id: \.self) { index in
                    let channel = draft.modes[modeIndex].channels[index]
                    Button(channel.gap ? "gap" : channel.attribute) { channelIndex = index }
                        .buttonStyle(ConsoleChipStyle(selected: channelIndex == index))
                }
            }
        }
    }

    private var channelEditor: some View {
        let channel = draft.modes[modeIndex].channels[channelIndex]
        return VStack(alignment: .leading, spacing: 6) {
            TextField("Attribute", text: channelString(\.attribute))
            HStack {
                Picker("Bits", selection: channelEnum(\.resolution)) {
                    Text("8").tag(Resolution.bit8)
                    Text("16").tag(Resolution.bit16)
                }.frame(width: 120)
                Toggle("Snap", isOn: Binding(get: { !channel.fadeable }, set: { channelBool(\.fadeable).wrappedValue = !$0 }))
                Toggle("Invert", isOn: channelBool(\.invert))
                Text("Default")
                TextField("Default", value: channelDouble(\.defaultValue), format: .number).frame(width: 60)
                Text("Highlight")
                TextField("Highlight", value: optionalDouble(\.highlight), format: .number).frame(width: 60)
            }
            Text("DMX ranges").font(.caption.weight(.bold))
            ForEach(channel.capabilities.indices, id: \.self) { index in
                capabilityRow(index)
            }
            Button("Add range") {
                updateChannel { channel in
                    let from = channel.capabilities.last.map { $0.dmxTo + 1 } ?? 0
                    channel.capabilities.append(CapabilityRange(name: "Range", dmxFrom: from, dmxTo: min(255, from + 15), kind: "gobo"))
                }
            }
            .buttonStyle(ConsoleChipStyle(selected: false))
        }
    }

    private func capabilityRow(_ index: Int) -> some View {
        let range = draft.modes[modeIndex].channels[channelIndex].capabilities[index]
        return VStack(alignment: .leading, spacing: 4) {
            HStack {
                TextField("Name", text: capabilityString(index, \.name)).frame(width: 120)
                TextField("From", value: capabilityInt(index, \.dmxFrom), format: .number).frame(width: 50)
                TextField("To", value: capabilityInt(index, \.dmxTo), format: .number).frame(width: 50)
                Picker("Kind", selection: capabilityString(index, \.kind)) {
                    ForEach(["range", "gobo", "goboShake", "wheelSpin", "strobe", "color", "open"], id: \.self) { Text($0).tag($0) }
                }.frame(width: 130)
                Button("Remove") {
                    updateChannel { $0.capabilities.remove(at: index) }
                }.buttonStyle(ConsoleChipStyle(selected: false))
            }
            if range.kind == "gobo" || range.kind == "goboShake" {
                ScrollView(.horizontal) {
                    HStack {
                        ForEach(GoboLibrary.all) { gobo in
                            Button(gobo.name) {
                                updateCapability(index) { $0.goboID = gobo.id }
                            }
                            .buttonStyle(ConsoleChipStyle(selected: range.goboID == gobo.id))
                        }
                        Button("Import image") { importGobo(into: index) }
                            .buttonStyle(ConsoleChipStyle(selected: false))
                    }
                }
                GoboMark(id: range.goboID ?? "dot").frame(width: 36, height: 36)
            }
            if range.kind == "color" {
                HStack {
                    TextField("Hex", text: Binding(
                        get: { range.colorHex ?? "" },
                        set: { value in
                            let cleaned = value.replacingOccurrences(of: "#", with: "")
                            updateCapability(index) { $0.colorHex = cleaned.isEmpty ? nil : cleaned }
                        }
                    ))
                    .frame(width: 90)
                    ColorPicker("Color", selection: Binding(
                        get: { Color(hex: range.colorHex ?? "ffffff") },
                        set: { color in
                            updateCapability(index) { $0.colorHex = color.hexRGB }
                        }
                    ), supportsOpacity: false)
                }
                ScrollView(.horizontal) {
                    HStack {
                        ForEach(GelLibrary.all) { gel in
                            Button(gel.name) {
                                updateCapability(index) { $0.colorHex = gel.hex }
                            }
                            .buttonStyle(ConsoleChipStyle(selected: range.colorHex == gel.hex))
                        }
                    }
                }
                Text("Approximate gels. \(GelLibrary.disclaimer)")
                    .font(.caption2)
                    .foregroundStyle(ConsoleTheme.secondary)
            }
        }
    }

    private var geometryEditor: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Beams").font(.caption.weight(.bold))
            let layout = draft.modes[modeIndex].beams
            HStack {
                Stepper("Columns \(layout?.columns ?? 1)", value: columnsBinding, in: 1...40)
                Stepper("Rows \(layout?.rows ?? 1)", value: rowsBinding, in: 1...16)
                Button("Rebuild grid") { rebuildGrid() }
                    .buttonStyle(ConsoleChipStyle(selected: false))
            }
            Text("Drag a cell to match the real fixture. A 7-cell bar is 7 columns and 1 row.")
                .font(.caption2)
                .foregroundStyle(ConsoleTheme.secondary)
            beamPad
        }
    }

    private var beamPad: some View {
        GeometryReader { geo in
            ZStack {
                RoundedRectangle(cornerRadius: 8).fill(ConsoleTheme.raised)
                ForEach(draft.modes[modeIndex].beams?.cells ?? []) { cell in
                    Circle()
                        .fill(Color.white.opacity(0.85))
                        .frame(width: 16, height: 16)
                        .position(x: cell.x * geo.size.width, y: cell.y * geo.size.height)
                        .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                            moveBeam(cell.id, x: value.location.x / max(geo.size.width, 1), y: value.location.y / max(geo.size.height, 1))
                        })
                }
            }
        }
        .frame(height: 140)
    }

    private var columnsBinding: Binding<Int> {
        Binding(get: { draft.modes[modeIndex].beams?.columns ?? 1 }, set: { value in
            var layout = draft.modes[modeIndex].beams ?? BeamLayout.grid(columns: 1, rows: 1)
            layout.columns = value
            draft.modes[modeIndex].beams = layout
            commit()
        })
    }

    private var rowsBinding: Binding<Int> {
        Binding(get: { draft.modes[modeIndex].beams?.rows ?? 1 }, set: { value in
            var layout = draft.modes[modeIndex].beams ?? BeamLayout.grid(columns: 1, rows: 1)
            layout.rows = value
            draft.modes[modeIndex].beams = layout
            commit()
        })
    }

    private func rebuildGrid() {
        let columns = draft.modes[modeIndex].beams?.columns ?? 1
        let rows = draft.modes[modeIndex].beams?.rows ?? 1
        draft.modes[modeIndex].beams = BeamLayout.grid(columns: columns, rows: rows)
        if columns * rows > 1 {
            let existing = Set(draft.modes[modeIndex].channels.map(\.attribute))
            for cell in draft.modes[modeIndex].beams?.cells ?? [] {
                for name in [cell.dimmer, cell.red, cell.green, cell.blue].compactMap({ $0 }) where !existing.contains(name) {
                    let kind: AttributeKind = name.hasPrefix("dimmer") ? .intensity : .color
                    draft.modes[modeIndex].channels.append(ChannelDef(attribute: name, kind: kind, sourceName: name))
                }
            }
        }
        commit()
    }

    private func moveBeam(_ id: String, x: Double, y: Double) {
        guard var cells = draft.modes[modeIndex].beams?.cells,
              let index = cells.firstIndex(where: { $0.id == id }) else { return }
        cells[index].x = min(1, max(0, x))
        cells[index].y = min(1, max(0, y))
        draft.modes[modeIndex].beams?.cells = cells
        commit()
    }

    private func loadShow(_ type: FixtureType) {
        load(type)
    }

    private func loadTemplate(_ template: FixtureType) {
        if let showType = session.show.fixtureTypes.first(where: { $0.id == template.id }) {
            load(showType)
            return
        }
        load(template)
    }

    private func profileRow(_ type: FixtureType, load: @escaping () -> Void) -> some View {
        HStack(spacing: 6) {
            Button(type.name, action: load)
                .buttonStyle(ConsoleChipStyle(selected: draft.id == type.id))
            if ProfileCopy.isReadOnly(type) {
                Button("Edit") { edit(type) }
                    .buttonStyle(ConsoleChipStyle(selected: false))
            }
        }
    }

    private func load(_ type: FixtureType) {
        if type.id != draft.id { finishEditing() }
        draft = type
        modeIndex = 0
        channelIndex = 0
        message = ""
    }

    private func finishEditing() {
        session.considerProfileUpdate(of: draft)
    }

    private func edit(_ type: FixtureType) {
        guard ProfileCopy.isReadOnly(type) else {
            load(type)
            return
        }
        let created = session.makeCustomCopy(of: type)
        load(created)
    }

    private func commit() {
        guard !readOnly else {
            message = ProfileCopy.editPrompt
            return
        }
        session.saveProfile(draft)
    }

    private func addChannel() {
        draft.modes[modeIndex].channels.append(ChannelDef(attribute: "control", kind: .control, fadeable: false, sourceName: "Control"))
        channelIndex = draft.modes[modeIndex].channels.count - 1
        commit()
    }

    private func updateChannel(_ body: (inout ChannelDef) -> Void) {
        guard draft.modes[modeIndex].channels.indices.contains(channelIndex) else { return }
        body(&draft.modes[modeIndex].channels[channelIndex])
        commit()
    }

    private func updateCapability(_ index: Int, _ body: (inout CapabilityRange) -> Void) {
        updateChannel { channel in
            guard channel.capabilities.indices.contains(index) else { return }
            body(&channel.capabilities[index])
        }
    }

    private func channelString(_ key: WritableKeyPath<ChannelDef, String>) -> Binding<String> {
        Binding(get: { draft.modes[modeIndex].channels[channelIndex][keyPath: key] }, set: { value in
            updateChannel { $0[keyPath: key] = value }
        })
    }

    private func channelBool(_ key: WritableKeyPath<ChannelDef, Bool>) -> Binding<Bool> {
        Binding(get: { draft.modes[modeIndex].channels[channelIndex][keyPath: key] }, set: { value in
            updateChannel { $0[keyPath: key] = value }
        })
    }

    private func channelDouble(_ key: WritableKeyPath<ChannelDef, Double>) -> Binding<Double> {
        Binding(get: { draft.modes[modeIndex].channels[channelIndex][keyPath: key] }, set: { value in
            updateChannel { $0[keyPath: key] = min(1, max(0, value)) }
        })
    }

    private func optionalDouble(_ key: WritableKeyPath<ChannelDef, Double?>) -> Binding<Double> {
        Binding(get: { draft.modes[modeIndex].channels[channelIndex][keyPath: key] ?? 1 }, set: { value in
            updateChannel { $0[keyPath: key] = min(1, max(0, value)) }
        })
    }

    private func channelEnum<T>(_ key: WritableKeyPath<ChannelDef, T>) -> Binding<T> {
        Binding(get: { draft.modes[modeIndex].channels[channelIndex][keyPath: key] }, set: { value in
            updateChannel { $0[keyPath: key] = value }
        })
    }

    private func capabilityString(_ index: Int, _ key: WritableKeyPath<CapabilityRange, String>) -> Binding<String> {
        Binding(
            get: { draft.modes[modeIndex].channels[channelIndex].capabilities[index][keyPath: key] },
            set: { value in updateCapability(index) { $0[keyPath: key] = value } }
        )
    }

    private func capabilityInt(_ index: Int, _ key: WritableKeyPath<CapabilityRange, Int>) -> Binding<Int> {
        Binding(
            get: { draft.modes[modeIndex].channels[channelIndex].capabilities[index][keyPath: key] },
            set: { value in updateCapability(index) { $0[keyPath: key] = value } }
        )
    }

    private func importGobo(into index: Int) {
        let panel = NSOpenPanel()
        var types: [UTType] = [.png]
        if let svg = UTType(filenameExtension: "svg") { types.append(svg) }
        panel.allowedContentTypes = types
        guard panel.runModal() == .OK, let url = panel.url else { return }
        let id = session.storeGoboImage(url)
        updateCapability(index) { $0.goboID = id }
    }
}

struct GoboMark: View {
    var id: String

    var body: some View {
        Canvas { context, size in
            let rect = CGRect(origin: .zero, size: size).insetBy(dx: 2, dy: 2)
            context.fill(Path(ellipseIn: rect), with: .color(.black))
            var path = Path()
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            switch id.split(separator: ":").last.map(String.init) ?? id {
            case "ring", "rings":
                path.addEllipse(in: rect.insetBy(dx: size.width * 0.28, dy: size.height * 0.28))
            case "star", "stars":
                star(&path, center: center, radius: size.width * 0.32)
            case "cone", "cones", "triangle":
                path.move(to: CGPoint(x: center.x, y: rect.minY + 4))
                path.addLine(to: CGPoint(x: rect.maxX - 4, y: rect.maxY - 4))
                path.addLine(to: CGPoint(x: rect.minX + 4, y: rect.maxY - 4))
                path.closeSubpath()
            case "lines", "bars", "cross":
                path.move(to: CGPoint(x: rect.minX + 4, y: center.y))
                path.addLine(to: CGPoint(x: rect.maxX - 4, y: center.y))
                path.move(to: CGPoint(x: center.x, y: rect.minY + 4))
                path.addLine(to: CGPoint(x: center.x, y: rect.maxY - 4))
            case "foliage", "leaves":
                path.addEllipse(in: CGRect(x: center.x - 4, y: center.y - 10, width: 8, height: 16))
                path.addEllipse(in: CGRect(x: center.x - 12, y: center.y - 4, width: 10, height: 8))
            case "dots-3", "dots-5":
                for step in stride(from: -1, through: 1, by: 1) {
                    path.addEllipse(in: CGRect(x: center.x + CGFloat(step) * 8 - 2, y: center.y - 2, width: 4, height: 4))
                }
            case "breakup", "breakup-soft":
                path.addEllipse(in: CGRect(x: rect.minX + 6, y: rect.minY + 8, width: 8, height: 6))
                path.addEllipse(in: CGRect(x: center.x, y: center.y, width: 10, height: 7))
                path.addEllipse(in: CGRect(x: rect.maxX - 14, y: rect.minY + 6, width: 6, height: 9))
            default:
                path.addEllipse(in: CGRect(x: center.x - 4, y: center.y - 4, width: 8, height: 8))
            }
            context.fill(path, with: .color(.white))
            context.stroke(path, with: .color(.white), lineWidth: 1.5)
        }
        .background(Circle().fill(Color.black))
    }

    private func star(_ path: inout Path, center: CGPoint, radius: CGFloat) {
        for step in 0..<10 {
            let angle = CGFloat(step) * .pi / 5 - .pi / 2
            let length = step.isMultiple(of: 2) ? radius : radius * 0.45
            let point = CGPoint(x: center.x + cos(angle) * length, y: center.y + sin(angle) * length)
            if step == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        path.closeSubpath()
    }
}

struct CueEffectEditor: View {
    var effects: [CueEffect]
    var previewingID: String? = nil
    var onPreview: (CueEffect) -> Void = { _ in }
    var change: (((inout [CueEffect]) -> Void)) -> Void
    @State private var taps: [Date] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Effects").font(.caption.weight(.bold))
                Spacer()
                Button("Add") { mutate { $0.append(CueEffect(id: "fx-\(UUID().uuidString.prefix(6))", kind: .dimmerSine)) } }
                    .buttonStyle(ConsoleChipStyle(selected: false))
            }
            ForEach(effects) { effect in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Picker("Kind", selection: kind(effect.id)) {
                            ForEach(CueEffectKind.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                        }
                        Button("Remove") { mutate { $0.removeAll { $0.id == effect.id } } }
                            .buttonStyle(ConsoleChipStyle(selected: false))
                            .assignControl(HotkeyLearn(action: .effect, mode: .hold, effectID: effect.id))
                    }
                    HStack {
                        Text("Hz")
                        TextField("Hz", value: double(effect.id, \.speedHz), format: .number).frame(width: 50)
                        Text("BPM")
                        TextField("BPM", value: double(effect.id, \.bpm), format: .number).frame(width: 50)
                        Button("Tap") { tap(effect.id) }.buttonStyle(ConsoleChipStyle(selected: false))
                        Text("Size")
                        TextField("Size", value: double(effect.id, \.size), format: .number).frame(width: 50)
                        Text("Fan")
                        TextField("Fan", value: double(effect.id, \.fan), format: .number).frame(width: 50)
                    }
                    HStack {
                        Text("Wings")
                        TextField("Wings", value: int(effect.id, \.wings), format: .number).frame(width: 40)
                        Text("Blocks")
                        TextField("Blocks", value: int(effect.id, \.blocks), format: .number).frame(width: 40)
                        Text("Of")
                        TextField("Of", value: int(effect.id, \.grouping), format: .number).frame(width: 40)
                        Text("Direction")
                        TextField("Direction", value: int(effect.id, \.direction), format: .number).frame(width: 40)
                    }
                    if effect.kind.usesVenue {
                        HStack {
                            Text("Angle")
                            TextField("Angle", value: double(effect.id, \.angle), format: .number).frame(width: 48)
                            Text("Up")
                            TextField("Up", value: double(effect.id, \.elevation), format: .number).frame(width: 48)
                            Text("Width")
                            TextField("Width", value: double(effect.id, \.width), format: .number).frame(width: 48)
                            Picker("Onto", selection: target(effect.id)) {
                                Text("Auto").tag("auto")
                                Text("Dimmer").tag("dimmer")
                                Text("Color").tag("color")
                                Text("Position").tag("position")
                            }
                            .frame(width: 110)
                            Button(previewingID == effect.id ? "Previewing" : "Preview") { onPreview(effect) }
                                .buttonStyle(ConsoleChipStyle(selected: previewingID == effect.id))
                        }
                        Text("Angle 0 runs left to right. Up 90 runs from the floor to the truss. Drag the yellow dot and arrow in the plot or the 3D view. Preview sends the effect to the plot, the stage, and the visualizer output.")
                            .font(.caption2)
                            .foregroundStyle(ConsoleTheme.secondary)
                    }
                    TextField("Groups", text: groups(effect.id))
                        .textFieldStyle(.roundedBorder)
                    TextField("Beams", text: beams(effect.id))
                        .textFieldStyle(.roundedBorder)
                    Text("Leave beams empty for the whole fixture. Names like beam-1 limit a multi-cell effect.")
                        .font(.caption2)
                        .foregroundStyle(ConsoleTheme.secondary)
                }
                .padding(6)
                .background(RoundedRectangle(cornerRadius: 6).fill(Color.white.opacity(0.03)))
            }
        }
    }

    private func mutate(_ body: (inout [CueEffect]) -> Void) {
        change(body)
    }

    private func kind(_ id: String) -> Binding<CueEffectKind> {
        Binding(get: { effects.first { $0.id == id }?.kind ?? .dimmerSine }, set: { value in
            mutate { effects in
                guard let index = effects.firstIndex(where: { $0.id == id }) else { return }
                effects[index].kind = value
                if (value == .clockSweep || value == .spiralSweep) && effects[index].elevation == 0 {
                    effects[index].elevation = 90
                }
            }
        })
    }

    private func target(_ id: String) -> Binding<String> {
        Binding(
            get: { effects.first { $0.id == id }?.spatialTarget?.rawValue ?? "auto" },
            set: { value in
                mutate { effects in
                    guard let index = effects.firstIndex(where: { $0.id == id }) else { return }
                    effects[index].spatialTarget = value == "auto" ? nil : SpatialTarget(rawValue: value)
                }
            }
        )
    }

    private func double(_ id: String, _ key: WritableKeyPath<CueEffect, Double>) -> Binding<Double> {
        Binding(get: { effects.first { $0.id == id }?[keyPath: key] ?? 0 }, set: { value in
            mutate { effects in
                guard let index = effects.firstIndex(where: { $0.id == id }) else { return }
                effects[index][keyPath: key] = value
            }
        })
    }

    private func int(_ id: String, _ key: WritableKeyPath<CueEffect, Int>) -> Binding<Int> {
        Binding(get: { effects.first { $0.id == id }?[keyPath: key] ?? 1 }, set: { value in
            mutate { effects in
                guard let index = effects.firstIndex(where: { $0.id == id }) else { return }
                effects[index][keyPath: key] = value
            }
        })
    }

    private func groups(_ id: String) -> Binding<String> {
        Binding(
            get: { effects.first { $0.id == id }?.groupIDs.joined(separator: " ") ?? "" },
            set: { value in
                mutate { effects in
                    guard let index = effects.firstIndex(where: { $0.id == id }) else { return }
                    effects[index].groupIDs = value.split(separator: " ").map(String.init)
                }
            }
        )
    }

    private func beams(_ id: String) -> Binding<String> {
        Binding(
            get: { effects.first { $0.id == id }?.beamIDs.joined(separator: " ") ?? "" },
            set: { value in
                mutate { effects in
                    guard let index = effects.firstIndex(where: { $0.id == id }) else { return }
                    effects[index].beamIDs = value.split(separator: " ").map(String.init)
                }
            }
        )
    }

    private func tap(_ id: String) {
        let now = Date()
        taps.append(now)
        taps = taps.filter { now.timeIntervalSince($0) < 3 }
        guard taps.count >= 2 else { return }
        let gaps = zip(taps, taps.dropFirst()).map { $1.timeIntervalSince($0) }
        let average = gaps.reduce(0, +) / Double(gaps.count)
        guard average > 0.05 else { return }
        double(id, \.bpm).wrappedValue = min(300, max(20, 60 / average))
        double(id, \.speedHz).wrappedValue = 0
    }
}

private extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        let value = Int(cleaned, radix: 16) ?? 0xffffff
        self.init(
            red: Double((value >> 16) & 0xff) / 255,
            green: Double((value >> 8) & 0xff) / 255,
            blue: Double(value & 0xff) / 255
        )
    }

    var hexRGB: String {
        let converted = NSColor(self).usingColorSpace(.sRGB) ?? .white
        return String(
            format: "%02x%02x%02x",
            Int((converted.redComponent * 255).rounded()),
            Int((converted.greenComponent * 255).rounded()),
            Int((converted.blueComponent * 255).rounded())
        )
    }
}
