import AppKit
import SwiftUI
import LightEngine

/// The single console window: stage plot, preset folders, and the Design or Live panel.
struct ConsoleShell: View {
    @EnvironmentObject private var session: ShowSession
    @State private var plotView = "stage"
    @State private var editingBoard = false
    @State private var showLists = false
    @State private var bpm = 120.0
    @State private var lasso: CGRect?
    @State private var heldFlash: String?
    @State private var selectedFrameID: String?
    @State private var showPages = false
    @State private var showingFixtureManager = false
    @State private var showingEffectPad = false
    @State private var commandLine = ""
    @State private var draggingID: String?
    @State private var dragDelta: CGSize = .zero
    @State private var plotFixtureDrag: String?
    @State private var plotFixtureDelta: CGSize = .zero
    @State private var plotSize = CGSize(width: 400, height: 240)
    private let storageStripHeight: CGFloat = 78
    @State private var dragPreview: LiveFrame?
    @State private var dragOrigin: LiveFrame?
    @State private var dragResizing = false
    @State private var presetQuery = ""
    @State private var presetSelectionOnly = false
    @State private var designProperty = "dimmer"

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                plot
                presetTree
                    .frame(width: 280)
            }
            .frame(maxHeight: .infinity)
            
            // Editing bar for preset
            if let editingPresetID = session.editingPresetID,
               let preset = session.show.presets.first(where: { $0.id == editingPresetID }) {
                HStack {
                    Text("Editing: \(preset.name)")
                        .font(.headline)
                        .padding(.leading, 10)
                    
                    Spacer()
                    
                    Button("Update") {
                        session.updateEditedPreset()
                    }
                    .keyboardShortcut(.return)
                    .buttonStyle(ConsoleChipStyle(selected: false))
                    
                    Button("Cancel") {
                        session.cancelEditPreset()
                    }
                    .keyboardShortcut(.cancelAction)
                    .buttonStyle(ConsoleChipStyle(selected: false))
                    
                    Spacer()
                }
                .padding(8)
                .background(ConsoleTheme.panel)
            }
            
            modeBar
            bottom
                .frame(minHeight: 360)
        }
        .focusable()
        .onKeyPress(phases: [.down, .repeat]) { press in
            guard session.mode == .design else { return .ignored }
            let arrow: String? = switch press.key {
            case .leftArrow: "left"
            case .rightArrow: "right"
            case .upArrow: "up"
            case .downArrow: "down"
            default: nil
            }
            if let arrow {
                guard designProperty == "position", !session.selectedFixtureIDs.isEmpty else { return .ignored }
                let d = PositionNudge.direction(key: arrow)
                session.nudgePosition(dx: d[0], dy: d[1], fine: press.modifiers.contains(.shift))
                return .handled
            }
            guard press.phase == .down else { return .ignored }
            switch press.characters.lowercased() {
            case "d": designProperty = "dimmer"
            case "c": designProperty = "color"
            case "g": designProperty = "gobo"
            case "p": designProperty = "position"
            case "s": designProperty = "shutter"
            case "z": designProperty = "zoom"
            case "f": designProperty = "focus"
            case "m": designProperty = "prism"
            default: return .ignored
            }
            return .handled
        }
    }

    private var plot: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(plotView == "house" ? "House" : "Stage")
                    .font(.headline)
                Picker("Plot", selection: $plotView) {
                    Text("Stage").tag("stage")
                    Text("House").tag("house")
                }
                .pickerStyle(.segmented)
                .frame(width: 180)
                Spacer()
                Text(plotCaption)
                    .font(.caption)
                    .foregroundStyle(ConsoleTheme.secondary)
            }
            .padding(10)
            GeometryReader { geo in
                let stripHeight = storageStripHeight
                let plotArea = CGSize(width: geo.size.width, height: max(1, geo.size.height - stripHeight))
                VStack(spacing: 0) {
                    ZStack(alignment: .topLeading) {
                        plotBackground(in: plotArea)
                        ForEach(session.show.scene?.artwork ?? []) { mark in
                            plotMark(mark, in: plotArea)
                        }
                        ForEach(visibleFixtures, id: \.id) { fixture in
                            plotBeam(fixture, in: plotArea)
                        }
                        ForEach(visibleFixtures, id: \.id) { fixture in
                            fixtureIcon(fixture, in: plotArea)
                        }
                        ForEach(visibleFixtures, id: \.id) { fixture in
                            plotLabel(fixture, in: plotArea)
                        }
                        if let lasso {
                            Rectangle()
                                .stroke(ConsoleTheme.back, lineWidth: 1)
                                .background(ConsoleTheme.back.opacity(0.12))
                                .frame(width: lasso.width, height: lasso.height)
                                .position(x: lasso.midX, y: lasso.midY)
                        }
                    }
                    .frame(width: plotArea.width, height: plotArea.height)
                    .contentShape(Rectangle())
                    .gesture(plotDrag(in: plotArea))
                    storageStrip(stripHeight: stripHeight)
                }
                .coordinateSpace(name: "stagePlot")
                .onAppear { plotSize = plotArea }
                .onChange(of: plotArea) { _, size in plotSize = size }
            }
        }
        .background(Color(red: 0.10, green: 0.14, blue: 0.22))
        .onAppear {
            if LaunchFlags.editLive { editingBoard = true }
        }
    }

    private var visibleFixtures: [Fixture] {
        session.show.fixtures.filter { fixture in
            guard !fixture.isParked else { return false }
            if plotView == "house" { return fixture.layerID == "house" }
            return true
        }
    }

    private var storedFixtures: [Fixture] {
        let items = session.show.fixtures.enumerated().filter { $0.element.isParked }.map { pair in
            StorageStrip.Item(id: pair.element.id, number: FixtureManager.shownNumber(pair.element, index: pair.offset))
        }
        let order = StorageStrip.unplaced(items, placed: [])
        let byID = Dictionary(uniqueKeysWithValues: session.show.fixtures.map { ($0.id, $0) })
        return order.compactMap { byID[$0.id] }
    }

    private var plotCaption: String {
        let stored = storedFixtures.count
        if stored == 0 { return "\(visibleFixtures.count) on the plot" }
        return "\(visibleFixtures.count) on the plot, \(stored) in storage"
    }

    private func plotBackground(in size: CGSize) -> some View {
        ZStack {
            Color(red: 0.12, green: 0.16, blue: 0.26)
            if plotView == "stage" {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(red: 0.18, green: 0.22, blue: 0.32))
                    .frame(width: size.width * 0.72, height: size.height * 0.28)
                    .position(x: size.width * 0.5, y: size.height * 0.72)
                Text("Audience")
                    .font(.caption)
                    .foregroundStyle(Color.white.opacity(0.35))
                    .position(x: size.width * 0.5, y: size.height * 0.9)
            }
        }
    }

    private func fixtureIcon(_ fixture: Fixture, in size: CGSize) -> some View {
        let point = plotPoint(fixture.xMM, fixture.yMM, fixture.stageX, fixture.stageY, in: size)
        let selected = session.selectedFixtureIDs.contains(fixture.id)
        let look = session.looks[fixture.id]
        let glow = (look?.dimmer ?? 0) > 0.04 ? (look?.display ?? Color.white.opacity(0.25)) : Color.white.opacity(0.18)
        let kind = plotKind(fixture)
        return ZStack {
            iconGlow(kind, glow: glow)
            fixtureGlyph(kind, glow: glow, selected: selected)
        }
        .position(point)
        .offset(plotFixtureDrag == fixture.id ? plotFixtureDelta : .zero)
        .onTapGesture { session.toggleFixture(fixture.id, exclusive: false) }
        .highPriorityGesture(plotFixtureDragGesture(fixture, in: size))
    }

    /// A beam only when the fixture is actually up. Dark fixtures draw nothing. The cone is the lamp color, fading out.
    @ViewBuilder private func plotBeam(_ fixture: Fixture, in size: CGSize) -> some View {
        let look = session.looks[fixture.id]
        let dimmer = look?.dimmer ?? 0
        if let look, dimmer > 0.04 {
            let point = plotPoint(fixture.xMM, fixture.yMM, fixture.stageX, fixture.stageY, in: size)
            let sum = look.red + look.green + look.blue
            let color = sum < 0.08
                ? Color(red: 1, green: 0.93, blue: 0.8)
                : Color(red: look.red, green: look.green, blue: look.blue)
            let pan = (look.pan - 0.5)
            BeamCone()
                .fill(LinearGradient(colors: [color.opacity(0.42 * dimmer), color.opacity(0)], startPoint: .top, endPoint: .bottom))
                .frame(width: 14 + 40 * dimmer, height: 36 + 80 * dimmer)
                .offset(x: pan * 46, y: 18 + 36 * dimmer)
                .position(point)
                .allowsHitTesting(false)
        }
    }

    private func plotLabel(_ fixture: Fixture, in size: CGSize) -> some View {
        let point = plotPoint(fixture.xMM, fixture.yMM, fixture.stageX, fixture.stageY, in: size)
        let nudge = labelNudge(for: fixture, in: size)
        let selected = session.selectedFixtureIDs.contains(fixture.id)
        return Text(fixture.name)
            .font(.system(size: 9, weight: .bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 2)
            .padding(.vertical, 1)
            .background(selected ? ConsoleTheme.back.opacity(0.92) : Color.black.opacity(0.72))
            .clipShape(RoundedRectangle(cornerRadius: 2))
            .position(x: point.x + nudge.width, y: point.y + nudge.height)
            .allowsHitTesting(false)
    }

    private func plotKind(_ fixture: Fixture) -> String {
        let typeName = (session.show.fixtureTypes.first { $0.id == fixture.typeID }?.name ?? fixture.name).lowercased()
        let channels = session.show.fixtureTypes.first { $0.id == fixture.typeID }?.modes.first { $0.id == fixture.modeID }?.channels.count ?? 0
        let short = fixture.name.uppercased()
        if typeName.contains("fog") || short.hasPrefix("F") { return "fog" }
        if typeName.contains("pendant") || short.hasPrefix("P") { return "pendant" }
        if typeName.contains("bulb") || channels <= 1 { return "bulb" }
        if typeName.contains("bar") || typeName.contains("strip") || channels >= 24 { return "bar" }
        if typeName.contains("beam") || typeName.contains("wash") || typeName.contains("moving") || short.hasPrefix("MH") { return "head" }
        return "head"
    }

    private func labelNudge(for fixture: Fixture, in size: CGSize) -> CGSize {
        let points = visibleFixtures.map { item in
            let point = plotPoint(item.xMM, item.yMM, item.stageX, item.stageY, in: size)
            return (id: item.id, x: Double(point.x), y: Double(point.y))
        }
        let offset = LiveBoardMath.labelOffsets(points)[fixture.id] ?? (0, 14)
        return CGSize(width: offset.0, height: offset.1)
    }

    @ViewBuilder private func iconGlow(_ kind: String, glow: Color) -> some View {
        if kind == "bar" {
            Capsule().fill(glow).frame(width: 36, height: 14).blur(radius: 4)
        } else {
            Circle().fill(glow).frame(width: 26, height: 26).blur(radius: 4)
        }
    }

    @ViewBuilder private func fixtureGlyph(_ kind: String, glow: Color, selected: Bool) -> some View {
        let stroke = selected ? ConsoleTheme.back : Color.white
        switch kind {
        case "bar":
            RoundedRectangle(cornerRadius: 2).fill(Color(white: 0.85)).frame(width: 34, height: 8)
                .overlay(RoundedRectangle(cornerRadius: 2).fill(glow).padding(1))
                .overlay(RoundedRectangle(cornerRadius: 2).stroke(stroke, lineWidth: selected ? 2 : 1))
        case "bulb":
            RoundedRectangle(cornerRadius: 2).stroke(stroke, lineWidth: 1.5).frame(width: 12, height: 12)
                .background(RoundedRectangle(cornerRadius: 2).fill(glow.opacity(0.8)))
        case "fog":
            Circle().stroke(stroke, lineWidth: 1).frame(width: 16, height: 16)
                .overlay(Circle().fill(glow).padding(3))
        case "pendant":
            Circle().stroke(stroke, lineWidth: selected ? 2 : 1.5).frame(width: 16, height: 16)
                .overlay(Circle().fill(Color.white).frame(width: 5, height: 5))
                .background(Circle().fill(glow.opacity(0.7)))
        default:
            Circle().fill(Color(white: 0.82)).frame(width: 16, height: 16)
                .overlay(Circle().fill(glow).padding(3))
                .overlay(Circle().stroke(stroke, lineWidth: selected ? 2 : 1))
                .overlay(Rectangle().fill(stroke).frame(width: 1.5, height: 8).offset(y: -6))
        }
    }

    private func plotMark(_ mark: PlotArtwork, in size: CGSize) -> some View {
        let center = plotPoint(mark.x, mark.y, nil, nil, in: size)
        let span = plotSpan(in: size)
        let width = max(2, abs(mark.width) * span.x)
        let height = max(2, abs(mark.height) * span.y)
        return Group {
            if mark.kind == "image" {
                PlotArtworkFigure(name: mark.title ?? "")
            } else if mark.kind == "oval" {
                Ellipse().stroke(Color.white.opacity(0.35), lineWidth: 1)
            } else if mark.kind == "line" {
                Capsule().fill(Color.white.opacity(0.28))
            } else if mark.kind == "text" {
                Text(mark.title ?? "").font(.caption2).foregroundStyle(Color.white.opacity(0.7))
            } else {
                Rectangle().stroke(Color.white.opacity(0.28), lineWidth: 1)
            }
        }
        .frame(width: width, height: height)
        .position(center)
        .allowsHitTesting(false)
    }

    private func plotPoint(_ xMM: Double?, _ yMM: Double?, _ stageX: Double?, _ stageY: Double?, in size: CGSize) -> CGPoint {
        let bounds = plotBounds()
        let rawX = xMM ?? stageX ?? bounds.minX
        let rawY = yMM ?? stageY ?? bounds.minY
        let nx = (rawX - bounds.minX) / bounds.spanX
        let ny = (rawY - bounds.minY) / bounds.spanY
        let pad: CGFloat = 28
        return CGPoint(
            x: pad + nx * (size.width - pad * 2),
            y: pad + (1 - ny) * (size.height - pad * 2)
        )
    }

    private func plotSpan(in size: CGSize) -> (x: Double, y: Double) {
        let bounds = plotBounds()
        let pad = 56.0
        return ((size.width - pad) / bounds.spanX, (size.height - pad) / bounds.spanY)
    }

    private func plotBounds() -> (minX: Double, minY: Double, spanX: Double, spanY: Double) {
        var points: [(Double, Double)] = visibleFixtures.compactMap { fixture in
            if let x = fixture.xMM, let y = fixture.yMM { return (x, y) }
            if let x = fixture.stageX, let y = fixture.stageY { return (x, y) }
            return nil
        }
        for mark in session.show.scene?.artwork ?? [] {
            points.append((mark.x, mark.y))
        }
        let minX = points.map(\.0).min() ?? 0
        let maxX = points.map(\.0).max() ?? 1
        let minY = points.map(\.1).min() ?? 0
        let maxY = points.map(\.1).max() ?? 1
        return (minX, minY, max(1, maxX - minX), max(1, maxY - minY))
    }

    private func storageStrip(stripHeight: CGFloat) -> some View {
        HStack(spacing: 8) {
            Text("Storage")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.white.opacity(0.7))
                .frame(width: 56, alignment: .leading)
            if storedFixtures.isEmpty {
                Text("Drag a fixture here. It stays patched and leaves the plot.")
                    .font(.caption)
                    .foregroundStyle(Color.white.opacity(0.45))
                Spacer()
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(storedFixtures, id: \.id) { fixture in
                            storageChip(fixture)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.horizontal, 10)
        .frame(height: stripHeight)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.black.opacity(0.35))
        .overlay(alignment: .top) { Rectangle().fill(Color.white.opacity(0.12)).frame(height: 1) }
    }

    private func storageChip(_ fixture: Fixture) -> some View {
        let number = fixtureNumber(fixture)
        let selected = session.selectedFixtureIDs.contains(fixture.id)
        return VStack(spacing: 2) {
            Text("\(number)")
                .font(.caption2.weight(.bold))
            Text(fixture.name)
                .font(.system(size: 9, weight: .semibold))
                .lineLimit(1)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 6)
        .frame(width: 64, height: 52)
        .background(selected ? ConsoleTheme.back.opacity(0.85) : Color.white.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 6))
        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.white.opacity(selected ? 0.9 : 0.25), lineWidth: 1))
        .offset(plotFixtureDrag == fixture.id ? plotFixtureDelta : .zero)
        .onTapGesture { session.toggleFixture(fixture.id, exclusive: true) }
        .highPriorityGesture(plotFixtureDragGesture(fixture, in: .zero))
        .help("\(fixture.name)  \(fixture.universe).\(fixture.address)")
    }

    private func fixtureNumber(_ fixture: Fixture) -> Int {
        let index = session.show.fixtures.firstIndex(where: { $0.id == fixture.id }) ?? 0
        return FixtureManager.shownNumber(fixture, index: index)
    }

    private func plotFixtureDragGesture(_ fixture: Fixture, in size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 6, coordinateSpace: .named("stagePlot"))
            .onChanged { value in
                plotFixtureDrag = fixture.id
                plotFixtureDelta = value.translation
            }
            .onEnded { value in
                let area = size.width > 1 ? size : plotSize
                let point: CGPoint
                if size.width > 1 {
                    let origin = plotPoint(fixture.xMM, fixture.yMM, fixture.stageX, fixture.stageY, in: area)
                    point = CGPoint(x: origin.x + value.translation.width, y: origin.y + value.translation.height)
                } else {
                    point = value.location
                }
                commitPlotDrop(fixture.id, at: point, plotSize: area)
                plotFixtureDrag = nil
                plotFixtureDelta = .zero
            }
    }

    private func commitPlotDrop(_ id: String, at point: CGPoint, plotSize: CGSize) {
        let columnHeight = Double(plotSize.height + storageStripHeight)
        if StorageStrip.inStrip(y: Double(point.y), columnHeight: columnHeight, stripHeight: Double(storageStripHeight)) {
            session.parkFixtures([id])
            return
        }
        guard let fraction = StorageStrip.plotFraction(
            x: Double(point.x), y: Double(point.y),
            plotWidth: Double(plotSize.width), plotHeight: Double(plotSize.height)
        ) else { return }
        let bounds = plotBounds()
        let data = StorageStrip.dataPoint(
            fractionX: fraction.x, fractionY: fraction.y,
            minX: bounds.minX, minY: bounds.minY, spanX: bounds.spanX, spanY: bounds.spanY
        )
        session.dropFixture(id, x: data.x, y: data.y)
    }

    private func plotDrag(in size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 4)
            .onChanged { value in
                let origin = CGPoint(x: min(value.startLocation.x, value.location.x), y: min(value.startLocation.y, value.location.y))
                lasso = CGRect(origin: origin, size: CGSize(width: abs(value.location.x - value.startLocation.x), height: abs(value.location.y - value.startLocation.y)))
            }
            .onEnded { value in
                let origin = CGPoint(x: min(value.startLocation.x, value.location.x), y: min(value.startLocation.y, value.location.y))
                let rect = CGRect(origin: origin, size: CGSize(width: abs(value.location.x - value.startLocation.x), height: abs(value.location.y - value.startLocation.y)))
                let hits = visibleFixtures.filter { rect.contains(plotPoint($0.xMM, $0.yMM, $0.stageX, $0.stageY, in: size)) }.map(\.id)
                if !hits.isEmpty { session.selectedFixtureIDs = Set(hits) }
                lasso = nil
            }
    }

    private var presetTree: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Presets")
                .font(.headline)
                .padding(.horizontal, 10)
                .padding(.top, 10)
            TextField("Search", text: $presetQuery)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal, 10)
            Toggle("Selected fixtures", isOn: $presetSelectionOnly)
                .font(.caption)
                .padding(.horizontal, 10)
                .disabled(session.selectedFixtureIDs.isEmpty)
            ScrollView {
                PresetFolderList(folders: presetFolders, depth: 0)
                SequencePaletteSection()
                libraryDrags
            }
        }
        .background(Color(red: 0.16, green: 0.20, blue: 0.28))
    }

    private var filteredPresets: [Preset] {
        session.show.presets.filter { preset in
            let query = presetQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if !query.isEmpty {
                let haystack = "\(preset.folder ?? "") \(preset.name)".lowercased()
                if !haystack.contains(query) { return false }
            }
            if presetSelectionOnly && !session.selectedFixtureIDs.isEmpty {
                let touches = preset.fixtureValues.keys.contains { session.selectedFixtureIDs.contains($0) }
                if !touches { return false }
            }
            return true
        }
    }

    private var presetFolders: [PresetFolder] {
        var root = PresetFolder(name: "", presets: [], children: [])
        for preset in filteredPresets.sorted(by: { $0.name < $1.name }) {
            let parts = (preset.folder ?? "Looks").components(separatedBy: " / ").filter { !$0.isEmpty }
            insert(preset, parts: parts, into: &root)
        }
        return root.children.sorted { $0.name < $1.name }
    }

    private var libraryDrags: some View {
        VStack(alignment: .leading, spacing: 2) {
            if !session.show.cues.isEmpty || !session.show.playbacks.isEmpty {
                Text("Cues and playbacks")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(ConsoleTheme.secondary)
                    .padding(.top, 10)
                Text("Drag one onto the live page to make a button.")
                    .font(.caption2)
                    .foregroundStyle(ConsoleTheme.secondary)
            }
            ForEach(session.show.cues, id: \.id) { cue in
                libraryRow(cue.name, token: LiveLayout.Drop.cue(cue.id).token)
            }
            ForEach(session.show.playbacks, id: \.id) { playback in
                libraryRow(playback.name, token: LiveLayout.Drop.playback(playback.id).token)
            }
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 8)
    }

    private func libraryRow(_ title: String, token: String) -> some View {
        Text(title)
            .font(.caption)
            .lineLimit(1)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 3)
            .contentShape(Rectangle())
            .onDrag { NSItemProvider(object: token as NSString) }
    }

    private func insert(_ preset: Preset, parts: [String], into folder: inout PresetFolder) {
        guard let head = parts.first else {
            folder.presets.append(preset)
            return
        }
        if let index = folder.children.firstIndex(where: { $0.name == head }) {
            insert(preset, parts: Array(parts.dropFirst()), into: &folder.children[index])
        } else {
            var child = PresetFolder(name: head, presets: [], children: [])
            insert(preset, parts: Array(parts.dropFirst()), into: &child)
            folder.children.append(child)
        }
    }

    private var modeBar: some View {
        HStack {
            Spacer()
            HStack(spacing: 0) {
                modeTab("Design", selected: session.mode == .design && !showLists) { session.mode = .design; showLists = false }
                modeTab("Live", selected: session.mode == .live && !showLists) { session.mode = .live; showLists = false }
                modeTab("Lists", selected: showLists) { showLists = true }
                Button("Fixtures") {
                    showingFixtureManager = true
                }
                .buttonStyle(.bordered)
                .padding(.horizontal, 8)
                Button("Effect Pad") {
                    showingEffectPad = true
                }
                .buttonStyle(.bordered)
                .padding(.trailing, 8)
                TextField("1 thru 4 at 50", text: $commandLine)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 150)
                    .help("Command line: select fixtures by number, \"at\" sets intensity")
                    .onSubmit {
                        if session.runCommandLine(commandLine) { commandLine = "" } else { NSSound.beep() }
                    }
                    .padding(.trailing, 8)
            }
            .padding(3)
            .background(Color.white.opacity(0.08))
            .clipShape(Capsule())
            Spacer()
        }
        .padding(.vertical, 6)
        .background(Color(red: 0.07, green: 0.09, blue: 0.13))
        .sheet(isPresented: $showingEffectPad) {
            VStack(spacing: 0) {
                EffectPadPanel().environmentObject(session).frame(minWidth: 640, minHeight: 360)
                HStack { Spacer(); Button("Done") { showingEffectPad = false }.keyboardShortcut(.defaultAction) }.padding()
            }
        }
    }

    private func modeTab(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .buttonStyle(.plain)
            .font(.callout.weight(.semibold))
            .padding(.horizontal, 16)
            .padding(.vertical, 5)
            .background(selected ? Color.white : Color.clear)
            .foregroundStyle(selected ? Color.black : Color.white.opacity(0.8))
            .clipShape(Capsule())
    }

    private var bottom: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                if session.mode == .live && !showLists {
                    Button(editingBoard ? "Done" : "Edit") { editingBoard.toggle() }
                        .buttonStyle(ConsoleChipStyle(selected: editingBoard))
                }
            }
            .padding(8)
            .background(ConsoleTheme.panel)
            if showLists {
                LiveView()
            } else if session.mode == .design {
                designPanel
            } else {
                liveBoard
            }
        }
    }

    private var designPanel: some View {
        let attributes = selectedAttributes
        return ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: 16) {
                if attributes.isEmpty {
                    Text("Select fixtures on the plot. The controls follow what those fixtures can do.")
                        .foregroundStyle(ConsoleTheme.secondary)
                        .padding()
                }
                if attributes.contains("dimmer") { VStack(alignment: .leading, spacing: 4) { attributeFader("Dimmer", "dimmer"); FanButton(attribute: "dimmer") } }
                // New color handling logic
                let colorSlots = wheelSlots(named: "Color")
                if attributes.contains(where: { ["red", "green", "blue", "cyan", "magenta", "yellow"].contains($0) }) {
                    colorRing(attributes)
                } else if !colorSlots.isEmpty {
                    VStack(alignment: .leading) {
                        HStack {
                            colorDot(["color"])
                            Text("Color wheel").font(.caption.weight(.semibold))
                        }
                        wheel(slots: colorSlots, attribute: "color")
                    }
                } else if attributes.contains("color") {
                    attributeFader("Color wheel", "color")
                }
                if attributes.contains("gobo") { goboRow }
                if attributes.contains("pan") && attributes.contains("tilt") { positionPad }
                if attributes.contains("shutter") { shutterRow }
                if attributes.contains("zoom") { VStack(alignment: .leading, spacing: 4) { attributeFader("Zoom", "zoom"); FanButton(attribute: "zoom") } }
                if attributes.contains("focus") { VStack(alignment: .leading, spacing: 4) { attributeFader("Focus", "focus"); FanButton(attribute: "focus") } }
                if attributes.contains("prism") { attributeFader("Prism", "prism") }
                if attributes.contains("speed") || attributes.contains("pantiltspeed") { attributeFader("Movement", attributes.contains("speed") ? "speed" : "pantiltspeed") }
            }
            .padding(12)
            Button("Save preset from Design") { session.storePreset() }
                .buttonStyle(ConsoleChipStyle(selected: false))
                .padding(12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.08, green: 0.10, blue: 0.14))
    }

    private var selectedAttributes: Set<String> {
        var found: Set<String> = []
        for fixture in session.show.fixtures where session.selectedFixtureIDs.contains(fixture.id) {
            for channel in FixtureMath.channels(of: fixture, in: session.show) where !channel.gap {
                found.insert(channel.attribute)
            }
        }
        return found
    }

    private func attributeFader(_ title: String, _ attribute: String) -> some View {
        HStack(alignment: .top, spacing: 4) {
            propertyDot(attribute)
            ConsoleFader(title: title, value: Binding(
                get: { session.overrideLevel(attribute) ?? 0 },
                set: { session.setLevel(attribute: attribute, value: $0) }
            ), resetValue: 0, height: 180)
            .contextMenu {
                Button("Absolute") {
                    session.applyModes[attribute] = .absolute
                }
                Button("Relative") {
                    session.applyModes[attribute] = .relative
                }
            }
        }
    }

    private func propertyDot(_ attribute: String) -> some View {
        let selected = session.selectedFixtureIDs.count
        let defined = session.definedCount(attribute)
        let color: Color = defined == 0 ? Color.white.opacity(0.2) : (defined == selected ? ConsoleTheme.back : Color.gray)
        return Button {
            session.clearAttribute(attribute)
        } label: {
            Circle().fill(color).frame(width: 10, height: 10)
        }
        .buttonStyle(.plain)
        .help(defined == 0 ? "Not overridden" : "Clear this override")
    }

    private func colorDot(_ keys: [String]) -> some View {
        let selected = session.selectedFixtureIDs.count
        let defined = keys.map { session.definedCount($0) }.max() ?? 0
        let color: Color = defined == 0 ? Color.white.opacity(0.2) : (defined == selected ? ConsoleTheme.back : Color.gray)
        return Button {
            for key in keys {
                session.clearAttribute(key)
            }
        } label: {
            Circle().fill(color).frame(width: 10, height: 10)
        }
        .buttonStyle(.plain)
        .help(defined == 0 ? "Not overridden" : "Clear this override")
    }

    private func colorRing(_ attributes: Set<String>) -> some View {
        let mixKeys = ["red", "green", "blue", "cyan", "magenta", "yellow"].filter { attributes.contains($0) }
        let hsb = ColorMath.hsb(levels: mixKeys.reduce(into: [String: Double]()) { result, key in
            if let level = session.overrideLevel(key) {
                result[key] = level
            }
        }) ?? ColorMath.HSB(hue: 0, saturation: 0, brightness: 1)
        
        func applyColor(_ hsb: ColorMath.HSB, _ attributes: Set<String>) {
            let levels = ColorMath.levels(for: hsb, attributes: attributes)
            for (key, value) in levels {
                session.setLevel(attribute: key, value: value)
            }
        }
        
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                colorDot(mixKeys)
                let kind = ColorMath.controlKind(attributes: attributes, hasColorWheel: false)
                Text(kind == .cmy ? "Color (CMY)" : "Color").font(.caption.weight(.semibold))
            }
            ColorRing(hue: hsb.hue, saturation: hsb.saturation, brightness: hsb.brightness) { hue, saturation in
                let newHsb = ColorMath.HSB(hue: hue, saturation: saturation, brightness: hsb.brightness)
                applyColor(newHsb, attributes)
            }
            .frame(width: 150, height: 150)
            
            // Saturation and Brightness sliders
            HStack {
                Text("Saturation").font(.caption2)
                Slider(value: Binding(
                    get: { hsb.saturation },
                    set: { newValue in
                        let newHsb = ColorMath.HSB(hue: hsb.hue, saturation: newValue, brightness: hsb.brightness)
                        applyColor(newHsb, attributes)
                    }
                ), in: 0...1)
            }
            
            HStack {
                Text("Brightness").font(.caption2)
                Slider(value: Binding(
                    get: { hsb.brightness },
                    set: { newValue in
                        let newHsb = ColorMath.HSB(hue: hsb.hue, saturation: hsb.saturation, brightness: newValue)
                        applyColor(newHsb, attributes)
                    }
                ), in: 0...1)
            }
            
            // White sliders
            if attributes.contains("white") { thin("White", "white") }
            if attributes.contains("amber") { thin("Amber", "amber") }
            if attributes.contains("lime") { thin("Lime", "lime") }
            if attributes.contains("uv") { thin("UV", "uv") }
            if attributes.contains("warmwhite") { thin("Warm", "warmwhite") }
            if attributes.contains("coolwhite") { thin("Cool", "coolwhite") }
            
            // Favorites with new applyColor implementation
            HStack(spacing: 4) {
                ForEach(session.show.settings.colorFavorites, id: \.self) { hex in
                    Button {
                        let bytes = hexColor(hex)
                        let hsb = ColorMath.hsb(red: bytes.0, green: bytes.1, blue: bytes.2)
                        applyColor(hsb, attributes)
                    } label: {
                        Circle().fill(Color(hex: hex)).frame(width: 16, height: 16)
                    }
                    .buttonStyle(.plain)
                }
            }
            
            // Save color button with new implementation
            Button("Save color") {
                let rgb = ColorMath.rgb(from: hsb)
                let red = Int(rgb.red * 255)
                let green = Int(rgb.green * 255)
                let blue = Int(rgb.blue * 255)
                session.rememberColor(String(format: "%02x%02x%02x", red, green, blue))
            }
            .font(.caption2)
            
            Button("Fan dimmer across the selection") { session.fan("dimmer") }
                .font(.caption2)
        }
    }

    private func colorMix(_ attributes: Set<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Color").font(.caption.weight(.semibold))
            HStack(spacing: 6) {
                ForEach([("W", 1.0, 1.0, 1.0), ("R", 1.0, 0.1, 0.1), ("A", 1.0, 0.55, 0.1), ("Y", 1.0, 0.9, 0.2), ("G", 0.1, 0.8, 0.3), ("B", 0.2, 0.4, 1.0)], id: \.0) { swatch in
                    Button(swatch.0) {
                        if attributes.contains("red") { session.setLevel(attribute: "red", value: swatch.1) }
                        if attributes.contains("green") { session.setLevel(attribute: "green", value: swatch.2) }
                        if attributes.contains("blue") { session.setLevel(attribute: "blue", value: swatch.3) }
                        if attributes.contains("white") { session.setLevel(attribute: "white", value: swatch.0 == "W" ? 1 : 0) }
                    }
                    .buttonStyle(.plain)
                    .padding(6)
                    .background(Color(red: swatch.1, green: swatch.2, blue: swatch.3))
                    .foregroundStyle(swatch.0 == "Y" || swatch.0 == "W" ? Color.black : Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                }
            }
            if attributes.contains("red") { thin("Red", "red") }
            if attributes.contains("green") { thin("Green", "green") }
            if attributes.contains("blue") { thin("Blue", "blue") }
            if attributes.contains("white") { thin("White", "white") }
        }
    }

    private func thin(_ title: String, _ attribute: String) -> some View {
        HStack {
            Text(title).font(.caption2).frame(width: 44, alignment: .leading)
            Slider(value: Binding(
                get: { session.overrideLevel(attribute) ?? 0 },
                set: { session.setLevel(attribute: attribute, value: $0) }
            ), in: 0...1)
        }
        .frame(width: 220)
    }

    private var positionPad: some View {
        VStack {
            Text("Position").font(.caption.weight(.semibold))
            Circle()
                .stroke(Color.white.opacity(0.4), lineWidth: 1)
                .frame(width: 140, height: 140)
                .overlay {
                    Circle()
                        .fill(ConsoleTheme.back)
                        .frame(width: 14, height: 14)
                        .offset(
                            x: (session.level(attribute: "pan") - 0.5) * 110,
                            y: (0.5 - session.level(attribute: "tilt")) * 110
                        )
                }
                .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                    let pan = min(1, max(0, value.location.x / 140))
                    let tilt = min(1, max(0, 1 - value.location.y / 140))
                    session.setLevel(attribute: "pan", value: pan)
                    session.setLevel(attribute: "tilt", value: tilt)
                })
        }
    }

    private var shutterRow: some View {
        VStack(alignment: .leading) {
            Text("Shutter / Strobe").font(.caption.weight(.semibold))
            HStack {
                shutter("Open", 1)
                shutter("Closed", 0)
                shutter("Strobe", 0.55)
                shutter("Pulse", 0.8)
            }
        }
    }

    private func shutter(_ title: String, _ value: Double) -> some View {
        Button(title) { session.setLevel(attribute: "shutter", value: value) }
            .buttonStyle(ConsoleChipStyle(selected: false))
    }

    private var goboSlots: [WheelSlot] {
        wheelSlots(named: "Gobo")
    }

    private func wheelSlots(named name: String) -> [WheelSlot] {
        var slots: [WheelSlot] = []
        for fixture in session.show.fixtures where session.selectedFixtureIDs.contains(fixture.id) {
            guard let type = session.show.fixtureTypes.first(where: { $0.id == fixture.typeID }),
                  let wheel = type.wheels.first(where: { $0.name == name }) else { continue }
            for slot in wheel.slots where !slots.contains(where: { $0.name == slot.name }) {
                slots.append(slot)
            }
        }
        return slots
    }

    private var goboRow: some View {
        let slots = goboSlots
        return VStack(alignment: .leading) {
            Text("Gobo").font(.caption.weight(.semibold))
            if slots.isEmpty {
                Text("This profile has no gobo wheel.")
                    .font(.caption2)
                    .foregroundStyle(ConsoleTheme.secondary)
            } else {
                wheel(slots: slots, attribute: "gobo")
            }
        }
    }

    private func wheel(slots: [WheelSlot], attribute: String) -> some View {
        let count = max(slots.count, 1)
        return ZStack {
            Circle().stroke(Color.white.opacity(0.35), lineWidth: 1).frame(width: 120, height: 120)
            ForEach(Array(slots.enumerated()), id: \.offset) { index, slot in
                let angle = Double(index) / Double(count) * 2 * Double.pi - Double.pi / 2
                let selected = abs((session.overrideLevel(attribute) ?? 0) * Double(count - 1) - Double(index)) < 0.5
                Button(slot.name) { session.setLevel(attribute: attribute, value: count == 1 ? 0 : Double(index) / Double(count - 1)) }
                    .buttonStyle(.plain)
                    .font(.system(size: 8, weight: .bold))
                    .lineLimit(1)
                    .frame(width: 28, height: 16)
                    .background(RoundedRectangle(cornerRadius: 3).fill(slotFill(slot, selected: selected)))
                    .foregroundStyle(selected ? Color.black : Color.white)
                    .offset(x: CGFloat(cos(angle) * 48), y: CGFloat(sin(angle) * 48))
            }
        }
        .frame(width: 140, height: 140)
    }

    private func slotFill(_ slot: WheelSlot, selected: Bool) -> Color {
        if let hex = slot.color { return Color(hex: hex) }
        return selected ? Color.white : Color.white.opacity(0.16)
    }

    private var liveBoard: some View {
        HStack(spacing: 0) {
            VStack(spacing: 8) {
                ConsoleFader(
                    title: "Master",
                    value: Binding(
                        get: { session.snapshot?.grandMaster ?? 1 },
                        set: { session.setGrandMaster($0) }
                    ),
                    resetValue: 1,
                    height: 300
                )
                Button("\(Int(bpm)) bpm") { bpm = session.tapTempo() }
                    .buttonStyle(.plain)
                    .font(.caption.weight(.bold))
            }
            .frame(width: 92)
            .padding(.vertical, 8)
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(session.show.pages, id: \.id) { page in
                                Button(page.name) { session.setPage(page.id) }
                                    .buttonStyle(ConsoleChipStyle(selected: session.currentPage?.id == page.id))
                            }
                        }
                    }
                    if editingBoard {
                        Button("Button") { session.addLiveControl(name: "Button", kind: "button", presetID: nil, x: 24, y: 24) }
                        Button("Fader") { session.addLiveControl(name: "Fader", kind: "fader", presetID: nil, x: 200, y: 24) }
                        Button("Frame") { addEmptyFrame() }
                        Button("Label") { addLabel() }
                        Button("Duplicate") { if let id = selectedFrameID { session.duplicateLiveFrame(id) } }
                        Button("Delete") { if let id = selectedFrameID { session.deleteLiveFrame(id); selectedFrameID = nil } }
                        Button("House / Haze / Blackout") { session.ensureLiveBoard() }
                        Button("Pages") { showPages = true }
                    }
                    Spacer()
                }
                .sheet(isPresented: $showPages) { pageManager }
                .sheet(isPresented: $showingFixtureManager) {
                    FixtureManagerView().environmentObject(session).frame(minWidth: 820, minHeight: 520)
                }
                HStack(spacing: 0) {
                    ScrollView([.horizontal, .vertical]) {
                        liveCanvas
                            .frame(width: liveCanvasSize.width, height: liveCanvasSize.height, alignment: .topLeading)
                    }
                    if editingBoard {
                        liveInspector
                            .frame(width: 240)
                    }
                }
                DisclosureGroup("Advanced") {
                    advancedLive
                }
                .font(.caption)
                .padding(.trailing, 8)
            }
            .padding(8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.07, green: 0.09, blue: 0.13))
        .onAppear {
            if session.show.pages.allSatisfy({ $0.frames.isEmpty }) {
                session.ensureLiveBoard()
            }
        }
    }

    private var liveCanvasSize: CGSize {
        let frames = shownFrames
        let maxX = frames.map { $0.x + $0.width }.max() ?? 400
        let maxY = frames.map { $0.y + $0.height }.max() ?? 300
        let minX = frames.map(\.x).min() ?? 0
        let minY = frames.map(\.y).min() ?? 0
        return CGSize(width: max(400, maxX - minX + 24), height: max(240, maxY - minY + 24))
    }

    private var shownFrames: [LiveFrame] {
        guard let pageID = session.currentPage?.id else { return [] }
        return LiveLayout.visible(on: pageID, pages: session.show.pages)
    }

    private var liveCanvas: some View {
        let frames = shownFrames
        let originX = frames.map(\.x).min() ?? 0
        let originY = frames.map(\.y).min() ?? 0
        return ZStack(alignment: .topLeading) {
            if editingBoard {
                Canvas { context, size in
                    var x = 0.0
                    while x < size.width {
                        var path = Path()
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: size.height))
                        context.stroke(path, with: .color(.white.opacity(0.05)), lineWidth: 1)
                        x += LiveBoardMath.grid
                    }
                    var y = 0.0
                    while y < size.height {
                        var path = Path()
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: size.width, y: y))
                        context.stroke(path, with: .color(.white.opacity(0.05)), lineWidth: 1)
                        y += LiveBoardMath.grid
                    }
                }
            }
            if let preview = dragPreview {
                let x = preview.x - originX + 8
                let y = preview.y - originY + 8
                Path { path in
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x, y: 2000))
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: 2000, y: y))
                }
                .stroke(Color.yellow.opacity(0.7), lineWidth: 1)
                .allowsHitTesting(false)
            }
            ForEach(frames) { frame in
                liveItem(frame, originX: originX, originY: originY)
            }
            if editingBoard {
                Color.clear
                    .frame(width: liveCanvasSize.width, height: liveCanvasSize.height)
                    .contentShape(Rectangle())
                    .gesture(editCanvasGesture(originX: originX, originY: originY, frames: frames))
            }
        }
        .onDrop(of: [.plainText], isTargeted: nil) { providers, location in
            let point = boardPoint(location, originX: originX, originY: originY)
            return dropLibrary(providers, at: point, onto: nil)
        }
    }

    private func boardPoint(_ location: CGPoint, originX: Double, originY: Double) -> CGPoint {
        CGPoint(x: Double(location.x) - 8 + originX, y: Double(location.y) - 8 + originY)
    }

    private func editCanvasGesture(originX: Double, originY: Double, frames: [LiveFrame]) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                if dragOrigin == nil {
                    let start = boardPoint(value.startLocation, originX: originX, originY: originY)
                    switch LiveLayout.hit(x: start.x, y: start.y, controls: frames, editing: true) {
                    case .resize(let id):
                        dragResizing = true
                        selectedFrameID = id
                        dragOrigin = frames.first { $0.id == id }
                    case .body(let id):
                        dragResizing = false
                        selectedFrameID = id
                        dragOrigin = frames.first { $0.id == id }
                    case .miss:
                        return
                    }
                }
                guard let origin = dragOrigin else { return }
                if dragResizing {
                    dragPreview = LiveLayout.resized(
                        origin,
                        width: origin.width + value.translation.width,
                        height: origin.height + value.translation.height
                    )
                } else {
                    dragPreview = LiveLayout.moved(
                        origin,
                        x: origin.x + value.translation.width,
                        y: origin.y + value.translation.height,
                        among: frames
                    )
                }
            }
            .onEnded { _ in
                if let preview = dragPreview {
                    if dragResizing {
                        session.resizeLiveFrame(preview.id, width: preview.width, height: preview.height)
                    } else {
                        session.moveLiveFrame(preview.id, x: preview.x, y: preview.y)
                    }
                }
                dragPreview = nil
                dragOrigin = nil
                dragResizing = false
            }
    }

    private func liveItem(_ source: LiveFrame, originX: Double, originY: Double) -> some View {
        let frame = dragPreview?.id == source.id ? dragPreview! : source
        let width = max(8, frame.width)
        let height = max(8, frame.height)
        let selected = selectedFrameID == frame.id
        return Group {
            if frame.kind == "frame" {
                ZStack(alignment: .topTrailing) {
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(selected && editingBoard ? Color.yellow.opacity(0.8) : Color.white.opacity(0.22), lineWidth: selected && editingBoard ? 2 : 1)
                        .background(Color.white.opacity(0.03))
                        .overlay(alignment: .topLeading) {
                            Text(frame.title).font(.caption.weight(.semibold)).padding(.horizontal, 8).padding(.top, 4)
                        }
                        .allowsHitTesting(false)
                    if !editingBoard {
                        HStack(spacing: 2) {
                            Button("‹") { step(frame, -1) }
                            Button("›") { step(frame, 1) }
                            Button("✕") { session.deactivateFrame(frame.title) }
                                .help("Deactivate all cues in this frame")
                        }
                        .buttonStyle(.plain)
                        .font(.caption.weight(.bold))
                        .padding(4)
                    }
                }
            } else if frame.kind == "label" {
                Text(frame.title)
                    .font(.caption2)
                    .foregroundStyle(ConsoleTheme.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            } else if frame.kind == "fader" {
                liveFader(frame)
            } else if frame.kind == "groupMaster" {
                liveGroupMaster(frame)
            } else if frame.kind == "blackout" {
                liveBlackout(frame)
            } else {
                liveButton(frame)
            }
        }
        .frame(width: width, height: height)
        .overlay(alignment: .bottomTrailing) {
            if editingBoard && selected && frame.kind != "label" {
                RoundedRectangle(cornerRadius: 2)
                    .fill(ConsoleTheme.back)
                    .frame(width: 14, height: 14)
                    .allowsHitTesting(false)
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(selected && editingBoard && frame.kind != "frame" ? Color.yellow.opacity(0.9) : Color.clear, lineWidth: 2)
        )
        .position(x: frame.x - originX + width / 2 + 8, y: frame.y - originY + height / 2 + 8)
        .allowsHitTesting(!editingBoard)
        .contextMenu {
            if frame.kind == "frame" {
                Button("Deactivate all cues in this frame") { session.deactivateFrame(frame.title) }
                Button(frame.pinned ? "Unpin from other pages" : "Pin on every page") {
                    session.edit { show in
                        for pageIndex in show.pages.indices {
                            for index in show.pages[pageIndex].frames.indices where show.pages[pageIndex].frames[index].id == frame.id {
                                show.pages[pageIndex].frames[index].pinned.toggle()
                            }
                        }
                    }
                }
            }
        }
    }

    private var advancedLive: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Pinned frames stay up on every page. Group master faders on the board scale a group's intensity without covering a Design override. Move in black pre-positions a cue list while the fixtures are dark.")
                .foregroundStyle(ConsoleTheme.secondary)
            if let playback = session.selectedPlayback {
                Toggle("Move in black for \(playback.name)", isOn: Binding(
                    get: { playback.moveInBlack },
                    set: { value in
                        session.edit { show in
                            guard let index = show.playbacks.firstIndex(where: { $0.id == playback.id }) else { return }
                            show.playbacks[index].moveInBlack = value
                        }
                    }
                ))
            }
            ScrollView(.horizontal) {
                HStack(alignment: .top, spacing: 12) {
                    if let frame = shownFrames.first(where: { $0.id == selectedFrameID && $0.kind == "frame" }) {
                        ConsoleFader(title: frame.title, value: Binding(
                            get: { frame.level },
                            set: { session.setFrameLevel(frame.id, $0, commit: false) }
                        ), resetValue: 1, height: 220) { session.setFrameLevel(frame.id, $0, commit: true) }
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }

    private func liveFader(_ frame: LiveFrame) -> some View {
        BoardFader(
            title: frame.title,
            value: Binding(
                get: { session.show.playbacks.first { $0.id == frame.playbackID }?.fader ?? 0 },
                set: { if let id = frame.playbackID { session.setBoardFader(id, $0) } }
            ),
            tint: Color(hex: frame.color)
        )
        .onDrop(of: [.plainText], isTargeted: nil) { providers in
            dropLibrary(providers, at: .zero, onto: frame.id)
        }
    }

    private func liveGroupMaster(_ frame: LiveFrame) -> some View {
        let groupID = frame.groupID ?? ""
        return BoardFader(
            title: frame.title,
            value: Binding(
                get: { session.show.groups.first { $0.id == groupID }?.master ?? frame.level },
                set: { session.setGroupMaster(groupID, $0, commit: false) }
            ),
            tint: Color(hex: frame.color),
            onCommit: { session.setGroupMaster(groupID, $0, commit: true) }
        )
    }

    private func liveBlackout(_ frame: LiveFrame) -> some View {
        let on = session.snapshot?.blackout ?? false
        return Button {
            let action = LiveLayout.pointer(kind: "button", down: true, editing: editingBoard)
            guard action.fire else { return }
            session.toggleBlackout()
        } label: {
            Text(on ? "BLACKOUT\nON" : frame.title)
                .font(.caption.weight(.heavy))
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(RoundedRectangle(cornerRadius: 8).fill(Color(hex: frame.color).opacity(on ? 1 : 0.8)))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(on ? Color.white : Color.clear, lineWidth: 2))
        }
        .buttonStyle(.plain)
        .foregroundStyle(.white)
    }

    private func liveButton(_ frame: LiveFrame) -> some View {
        let active = session.snapshot?.playbacks.first { $0.id == frame.playbackID }?.active == true
        let letter = session.show.hotkeys.first { $0.playbackID == frame.playbackID }?.chord.key
        return Button {
            let action = LiveLayout.pointer(kind: frame.kind, down: true, editing: editingBoard)
            guard action.fire, let id = frame.playbackID else { return }
            session.press(id, down: action.down)
        } label: {
            HStack {
                Text(frame.title).font(.caption.weight(.bold)).lineLimit(2)
                Spacer(minLength: 0)
                Circle()
                    .fill(frame.level < 0.99 ? Color.white : Color.white.opacity(0.35))
                    .frame(width: 8, height: 8)
                    .overlay(Circle().stroke(Color.black.opacity(0.4), lineWidth: 1))
                    .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                        let next = min(1, max(0, frame.level - value.translation.height / 80))
                        session.setFrameLevel(frame.id, next, commit: false)
                    }.onEnded { value in
                        let next = min(1, max(0, frame.level - value.translation.height / 80))
                        session.setFrameLevel(frame.id, next, commit: true)
                    })
                if let letter, !letter.isEmpty {
                    Text(letter.uppercased())
                        .font(.caption2.weight(.bold))
                        .padding(3)
                        .background(Color.black.opacity(0.25))
                        .clipShape(RoundedRectangle(cornerRadius: 3))
                }
            }
            .padding(6)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(hex: frame.color).opacity(active ? 1 : 0.85))
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(active ? Color.white : Color.clear, lineWidth: 2))
            .clipShape(RoundedRectangle(cornerRadius: 6))
        }
        .buttonStyle(.plain)
        .simultaneousGesture(DragGesture(minimumDistance: 0).onChanged { _ in
            let action = LiveLayout.pointer(kind: frame.kind, down: true, editing: editingBoard)
            guard action.fire, action.down, frame.kind == "flash", heldFlash != frame.id, let id = frame.playbackID else { return }
            heldFlash = frame.id
            session.press(id, down: true)
        }.onEnded { _ in
            let action = LiveLayout.pointer(kind: frame.kind, down: false, editing: editingBoard)
            guard action.fire, frame.kind == "flash", let id = frame.playbackID else { return }
            heldFlash = nil
            session.press(id, down: false)
        })
        .assignControl(HotkeyLearn(action: frame.kind == "flash" ? .flash : .toggle, mode: frame.kind == "flash" ? .hold : .toggle, playbackID: frame.playbackID, replace: true))
        .foregroundStyle(.white)
        .allowsHitTesting(!editingBoard)
    }

    private func addLabel() {
        guard let pageID = session.currentPage?.id else { return }
        session.edit { show in
            guard let page = show.pages.firstIndex(where: { $0.id == pageID }) else { return }
            let id = FixtureMath.uniqueID("label", taken: Set(show.pages.flatMap(\.frames).map(\.id)))
            show.pages[page].frames.append(LiveFrame(id: id, title: "Label", kind: "label", x: 24, y: 24, width: 160, height: 24))
        }
    }

    private func shrinkWrap(_ frame: LiveFrame) {
        let children = shownFrames.filter { $0.section == frame.title && $0.kind != "frame" }
        guard let minX = children.map(\.x).min(), let minY = children.map(\.y).min(),
              let maxX = children.map({ $0.x + $0.width }).max(),
              let maxY = children.map({ $0.y + $0.height }).max() else { return }
        session.updateLiveFrame(frame.id) { item, _ in
            item.x = minX - 8
            item.y = minY - 22
            item.width = maxX - minX + 16
            item.height = maxY - minY + 30
        }
    }

    private func step(_ frame: LiveFrame, _ direction: Int) {
        session.stepFrame(frame.title, forward: direction > 0)
    }

    private func addEmptyFrame() {
        guard let pageID = session.currentPage?.id else { return }
        session.edit { show in
            guard let page = show.pages.firstIndex(where: { $0.id == pageID }) else { return }
            let id = FixtureMath.uniqueID("frame", taken: Set(show.pages.flatMap(\.frames).map(\.id)))
            let size = LiveLayout.defaultSize(kind: "frame")
            show.pages[page].frames.append(LiveFrame(
                id: id, title: "Frame", kind: "frame", x: 16, y: 16, width: size.width, height: size.height, color: "1c2744", section: "Frame"
            ))
        }
    }

    private func inspectorTitle(_ kind: String?) -> String {
        switch kind {
        case "frame": return "Frame"
        case "fader", "groupMaster": return "Fader"
        case "label": return "Label"
        case "blackout": return "Blackout"
        case nil: return "Live"
        default: return "Button"
        }
    }

    private var liveInspector: some View {
        let frame = shownFrames.first { $0.id == selectedFrameID }
        return VStack(alignment: .leading, spacing: 8) {
            Text(inspectorTitle(frame?.kind)).font(.headline)
            if let frame {
                TextField("Name", text: Binding(
                    get: { frame.title },
                    set: { title in
                        session.updateLiveFrame(frame.id) { item, show in
                            let previous = item.title
                            item.title = title
                            if item.kind == "frame" {
                                item.section = title
                                for page in show.pages.indices {
                                    for index in show.pages[page].frames.indices where show.pages[page].frames[index].section == previous {
                                        show.pages[page].frames[index].section = title
                                    }
                                }
                            }
                            if let playbackID = item.playbackID, let index = show.playbacks.firstIndex(where: { $0.id == playbackID }) {
                                show.playbacks[index].name = title
                                if let cueID = show.playbacks[index].cueIDs.first, let cue = show.cues.firstIndex(where: { $0.id == cueID }) {
                                    show.cues[cue].name = title
                                }
                            }
                        }
                    }
                ))
                Stepper("Priority \(frame.priority)", value: Binding(
                    get: { frame.priority },
                    set: { value in session.updateLiveFrame(frame.id) { item, _ in item.priority = value } }
                ), in: 1...20)
                Toggle("Always active", isOn: Binding(
                    get: { frame.alwaysOneActive },
                    set: { value in session.updateLiveFrame(frame.id) { item, _ in item.alwaysOneActive = value } }
                ))
                if frame.kind == "button" || frame.kind == "flash" || frame.kind == "fader" {
                    Picker("Behavior", selection: Binding(
                        get: { frame.kind },
                        set: { kind in
                            session.updateLiveFrame(frame.id) { item, show in
                                item.kind = kind
                                if kind == "fader" {
                                    let floor = LiveLayout.minimumSize(kind: "fader")
                                    item.width = max(item.width, floor.width)
                                    item.height = max(item.height, floor.height)
                                }
                                if let playbackID = item.playbackID, let index = show.playbacks.firstIndex(where: { $0.id == playbackID }) {
                                    show.playbacks[index].button = LiveLayout.behavior(kind: kind)
                                }
                            }
                        }
                    )) {
                        Text("Toggle").tag("button")
                        Text("Flash").tag("flash")
                        Text("Fader").tag("fader")
                    }
                }
                Toggle("Pin on every page", isOn: Binding(
                    get: { frame.pinned },
                    set: { value in session.updateLiveFrame(frame.id) { item, _ in item.pinned = value } }
                ))
                Text(frame.section.map { "In \($0). Touching buttons in this frame are exclusive." } ?? "Outside a frame.")
                    .font(.caption)
                    .foregroundStyle(ConsoleTheme.secondary)
                if frame.kind == "frame" {
                    Button("Shrink wrap") { shrinkWrap(frame) }
                    Button("Step next") { step(frame, 1) }
                    Button("Deactivate all in frame") { session.deactivateFrame(frame.title) }
                }
                HStack(spacing: 6) {
                    ForEach(LiveLayout.palette, id: \.self) { hex in
                        Button {
                            session.updateLiveFrame(frame.id) { item, _ in
                                item.color = LiveLayout.recolored(item, color: hex).color
                            }
                        } label: {
                            Circle()
                                .fill(Color(hex: hex))
                                .frame(width: 16, height: 16)
                                .overlay(Circle().stroke(Color.white, lineWidth: frame.color == hex ? 2 : 0))
                        }
                        .buttonStyle(.plain)
                    }
                }
                TextField("Color", text: Binding(
                    get: { frame.color },
                    set: { value in
                        session.updateLiveFrame(frame.id) { item, _ in
                            item.color = LiveLayout.recolored(item, color: value).color
                        }
                    }
                ))
                if let playbackID = frame.playbackID,
                   let cueID = session.show.playbacks.first(where: { $0.id == playbackID })?.cueIDs.first,
                   let cue = session.show.cues.first(where: { $0.id == cueID }) {
                    Text("Fade in \(String(format: "%.1f", cue.fadeIn))s  out \(String(format: "%.1f", cue.fadeOut))s")
                        .font(.caption)
                    Stepper("Fade", value: Binding(
                        get: { cue.fadeIn },
                        set: { value in
                            session.edit { show in
                                guard let index = show.cues.firstIndex(where: { $0.id == cueID }) else { return }
                                show.cues[index].fadeIn = value
                                show.cues[index].fadeOut = value
                            }
                        }
                    ), in: 0...20, step: 0.1)
                    if let preset = cue.presets.first, let name = session.show.presets.first(where: { $0.id == preset })?.name {
                        Text("Preset \(name)").font(.caption)
                    }
                }
            } else {
                Text("Select a button, fader, or frame. Drag a preset, cue, or playback from the list onto the page to make a button.")
                    .font(.caption)
                    .foregroundStyle(ConsoleTheme.secondary)
            }
            Spacer()
        }
        .padding(10)
        .background(ConsoleTheme.panel)
    }

    private var pageManager: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Live pages").font(.title3.weight(.semibold))
            ForEach(session.show.pages, id: \.id) { page in
                HStack {
                    TextField("Name", text: Binding(
                        get: { page.name },
                        set: { session.renamePage(page.id, name: $0) }
                    ))
                    Stepper("Priority \(page.priority)", value: Binding(
                        get: { page.priority },
                        set: { session.setPagePriority(page.id, $0) }
                    ), in: 1...20)
                    Button("Up") { session.movePage(page.id, up: true) }
                    Button("Down") { session.movePage(page.id, up: false) }
                    Button("Delete") { session.deletePage(page.id) }
                }
            }
            Toggle("Forget cues when leaving a page", isOn: Binding(
                get: { session.show.settings.clearCuesOnPageChange },
                set: { value in session.edit { $0.settings.clearCuesOnPageChange = value } }
            ))
            Toggle("Lightkey Live Triggers on MIDI channel 16 (when no binding matches)", isOn: Binding(
                get: { session.show.settings.liveTriggerScheme },
                set: { value in session.edit { $0.settings.liveTriggerScheme = value } }
            ))
            Button("Add page") { session.addPage(named: "New page") }
            Button("Done") { showPages = false }
        }
        .padding(20)
        .frame(minWidth: 560)
    }

    private func dropLibrary(_ providers: [NSItemProvider], at point: CGPoint, onto frameID: String?) -> Bool {
        guard let provider = providers.first else { return false }
        provider.loadObject(ofClass: NSString.self) { object, _ in
            guard let text = object as? String, let drop = LiveLayout.parseDrop(text) else { return }
            DispatchQueue.main.async {
                if let frameID {
                    session.assignLiveDrop(drop, to: frameID)
                    return
                }
                let frames = session.currentPage.map { LiveLayout.visible(on: $0.id, pages: session.show.pages) } ?? []
                if case .body(let id) = LiveLayout.hit(x: point.x, y: point.y, controls: frames, editing: true),
                   let target = frames.first(where: { $0.id == id }),
                   target.kind == "fader" || target.kind == "button" || target.kind == "flash" {
                    session.assignLiveDrop(drop, to: id)
                } else {
                    session.addLiveDrop(drop, x: point.x, y: point.y)
                }
            }
        }
        return true
    }

}

struct PresetFolder {
    var name: String
    var presets: [Preset]
    var children: [PresetFolder]
}

private struct PresetFolderList: View {
    @EnvironmentObject private var session: ShowSession
    var folders: [PresetFolder]
    var depth: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(folders, id: \.name) { folder in
                DisclosureGroup(folder.name) {
                    PresetFolderList(folders: folder.children.sorted { $0.name < $1.name }, depth: depth + 1)
                    ForEach(folder.presets, id: \.id) { preset in
                        HStack(spacing: 6) {
                            Circle()
                                .fill(presetSwatch(preset))
                                .frame(width: 10, height: 10)
                                .overlay(Circle().stroke(session.paletteIsActive(preset.id) ? Color.white : Color.clear, lineWidth: 1))
                            Text(preset.name)
                                .font(.caption)
                                .lineLimit(1)
                            Spacer(minLength: 0)
                        }
                        .padding(.vertical, 2)
                        .contentShape(Rectangle())
                        .onTapGesture { session.applyPreset(preset.id) }
                        .onDrag { NSItemProvider(object: "preset:\(preset.id)" as NSString) }
                        .contextMenu {
                            Button("Edit") {
                                session.beginEditPreset(preset.id)
                            }
                            Button("Update from programmer") {
                                session.writeProgrammer(toPreset: preset.id, mode: .update)
                            }
                            Button("Merge programmer") {
                                session.writeProgrammer(toPreset: preset.id, mode: .merge)
                            }
                        }
                    }
                }
                .padding(.leading, CGFloat(depth) * 8)
            }
        }
        .padding(.horizontal, 8)
    }
}

private func presetSwatch(_ preset: Preset) -> Color {
    for values in preset.fixtureValues.values {
        let red = values["red"]?.value ?? values["color"]?.value
        let green = values["green"]?.value ?? 0
        let blue = values["blue"]?.value ?? 0
        if red != nil || values["green"] != nil || values["blue"] != nil {
            return Color(red: red ?? 0, green: green, blue: blue)
        }
        if let dimmer = values["dimmer"]?.value {
            return Color(white: dimmer)
        }
    }
    return Color.white.opacity(0.35)
}

private func hexColor(_ hex: String) -> (Double, Double, Double) {
    var value: UInt64 = 0
    Scanner(string: hex).scanHexInt64(&value)
    return (Double((value >> 16) & 0xff) / 255, Double((value >> 8) & 0xff) / 255, Double(value & 0xff) / 255)
}

private struct BeamCone: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

private struct PlotArtworkFigure: View {
    var name: String

    var body: some View {
        let lower = name.lowercased()
        Group {
            if lower.contains("audience") {
                AudienceRow()
            } else if lower.contains("mic") {
                Capsule().fill(Color.white.opacity(0.55)).frame(width: 4, height: 28)
            } else {
                PersonSilhouette()
            }
        }
    }
}

private struct PersonSilhouette: View {
    var body: some View {
        VStack(spacing: 0) {
            Circle().fill(Color.white.opacity(0.55)).frame(width: 10, height: 10)
            Capsule().fill(Color.white.opacity(0.45)).frame(width: 16, height: 22)
        }
    }
}

private struct AudienceRow: View {
    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<8, id: \.self) { _ in
                PersonSilhouette().frame(width: 12)
            }
        }
        .opacity(0.7)
    }
}

private struct ColorRing: View {
    var hue: Double
    var saturation: Double
    var brightness: Double
    var onChange: (Double, Double) -> Void

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            ZStack {
                Circle()
                    .fill(AngularGradient(colors: [.red, .yellow, .green, .cyan, .blue, .purple, .red], center: .center))
                Circle()
                    .fill(RadialGradient(colors: [.white, .white.opacity(0.0)], center: .center, startRadius: 0, endRadius: side / 2))
                    .padding(8)
                Circle()
                    .fill(Color(hue: hue, saturation: saturation, brightness: max(brightness, 0.2)))
                    .frame(width: 18, height: 18)
                    .position(knob(in: side))
            }
            .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                let center = CGPoint(x: side / 2, y: side / 2)
                let dx = value.location.x - center.x
                let dy = value.location.y - center.y
                var hue = atan2(dy, dx) / (2 * .pi)
                if hue < 0 { hue += 1 }
                let saturation = min(1, max(0, hypot(dx, dy) / (side / 2)))
                onChange(hue, saturation)
            })
        }
    }

    private func knob(in side: CGFloat) -> CGPoint {
        let angle = hue * 2 * .pi
        let radius = saturation * Double(side) / 2
        return CGPoint(x: Double(side) / 2 + cos(angle) * radius, y: Double(side) / 2 + sin(angle) * radius)
    }
}

private extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        let red = Double((value >> 16) & 0xff) / 255
        let green = Double((value >> 8) & 0xff) / 255
        let blue = Double(value & 0xff) / 255
        self.init(red: red, green: green, blue: blue)
    }
}
