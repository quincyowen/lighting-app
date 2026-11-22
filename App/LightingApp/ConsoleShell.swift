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

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                plot
                presetTree
                    .frame(width: 280)
            }
            .frame(maxHeight: .infinity)
            bottom
                .frame(minHeight: 360)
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
                ZStack(alignment: .topLeading) {
                    plotBackground(in: geo.size)
                    ForEach(session.show.scene?.artwork ?? []) { mark in
                        plotMark(mark, in: geo.size)
                    }
                    ForEach(visibleFixtures, id: \.id) { fixture in
                        fixtureIcon(fixture, in: geo.size)
                    }
                    if let lasso {
                        Rectangle()
                            .stroke(ConsoleTheme.back, lineWidth: 1)
                            .background(ConsoleTheme.back.opacity(0.12))
                            .frame(width: lasso.width, height: lasso.height)
                            .position(x: lasso.midX, y: lasso.midY)
                    }
                }
                .contentShape(Rectangle())
                .gesture(plotDrag(in: geo.size))
            }
        }
        .background(Color(red: 0.10, green: 0.14, blue: 0.22))
    }

    private var visibleFixtures: [Fixture] {
        session.show.fixtures.filter { fixture in
            guard fixture.layerID != "storage" else { return false }
            if plotView == "house" { return fixture.layerID == "house" }
            return true
        }
    }

    private var storedFixtures: [Fixture] {
        session.show.fixtures.filter { $0.layerID == "storage" }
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
        let glow = look?.display ?? Color.white.opacity(0.25)
        let head = fixture.name.uppercased().hasPrefix("MH") || fixture.name.uppercased().hasPrefix("F")
        return VStack(spacing: 1) {
            ZStack {
                Circle()
                    .fill(glow)
                    .frame(width: head ? 30 : 22, height: head ? 30 : 16)
                    .blur(radius: 5)
                    .opacity(0.95)
                if head {
                    Circle()
                        .fill(Color(red: 0.75, green: 0.78, blue: 0.82))
                        .frame(width: 16, height: 16)
                        .overlay(Circle().fill(glow).padding(3))
                        .overlay(Circle().stroke(selected ? ConsoleTheme.back : Color.white, lineWidth: selected ? 2 : 1))
                } else {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(red: 0.82, green: 0.84, blue: 0.88))
                        .frame(width: fixture.name.uppercased().hasPrefix("P") ? 14 : 26, height: fixture.name.uppercased().hasPrefix("P") ? 14 : 8)
                        .overlay(RoundedRectangle(cornerRadius: 2).fill(glow).padding(1))
                        .overlay(RoundedRectangle(cornerRadius: 2).stroke(selected ? ConsoleTheme.back : Color.white, lineWidth: selected ? 2 : 1))
                }
            }
            Text(fixture.name)
                .font(.caption2.weight(.bold))
                .foregroundStyle(.white)
                .padding(.horizontal, 3)
                .background(selected ? ConsoleTheme.back.opacity(0.85) : Color.black.opacity(0.35))
                .clipShape(RoundedRectangle(cornerRadius: 2))
        }
        .position(point)
        .onTapGesture { session.toggleFixture(fixture.id, exclusive: false) }
    }

    private func plotMark(_ mark: PlotArtwork, in size: CGSize) -> some View {
        let center = plotPoint(mark.x, mark.y, nil, nil, in: size)
        let span = plotSpan(in: size)
        let width = max(2, abs(mark.width) * span.x)
        let height = max(2, abs(mark.height) * span.y)
        return Group {
            if mark.kind == "oval" {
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
                .padding(10)
            ScrollView {
                let folders = Dictionary(grouping: session.show.presets) { $0.folder ?? "Looks" }
                ForEach(folders.keys.sorted(), id: \.self) { folder in
                    DisclosureGroup(folder) {
                        ForEach(folders[folder] ?? [], id: \.id) { preset in
                            Button(preset.name) { session.applyPreset(preset.id) }
                                .buttonStyle(.plain)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.vertical, 2)
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                }
            }
        }
        .background(Color(red: 0.11, green: 0.13, blue: 0.18))
    }

    private var bottom: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Design") { session.mode = .design; showLists = false }
                    .buttonStyle(ConsoleChipStyle(selected: session.mode == .design && !showLists))
                Button("Live") { session.mode = .live; showLists = false }
                    .buttonStyle(ConsoleChipStyle(selected: session.mode == .live && !showLists))
                Button("Lists") { showLists = true }
                    .buttonStyle(ConsoleChipStyle(selected: showLists))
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
                if attributes.contains("dimmer") { fader("Dimmer", "dimmer") }
                if attributes.contains("red") || attributes.contains("green") || attributes.contains("blue") {
                    colorMix(attributes)
                } else if attributes.contains("color") {
                    fader("Color", "color")
                }
                if attributes.contains("gobo") { goboRow }
                if attributes.contains("pan") && attributes.contains("tilt") { positionPad }
                if attributes.contains("shutter") { shutterRow }
                if attributes.contains("zoom") { fader("Zoom", "zoom") }
                if attributes.contains("focus") { fader("Focus", "focus") }
                if attributes.contains("prism") { fader("Prism", "prism") }
                if attributes.contains("speed") || attributes.contains("pantiltspeed") { fader("Movement", attributes.contains("speed") ? "speed" : "pantiltspeed") }
            }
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

    private func fader(_ title: String, _ attribute: String) -> some View {
        VStack {
            Text(title).font(.caption.weight(.semibold))
            Slider(value: Binding(
                get: { session.level(attribute: attribute) },
                set: { session.setLevel(attribute: attribute, value: $0) }
            ), in: 0...1)
            .frame(width: 28, height: 140)
            .rotationEffect(.degrees(-90))
            .frame(width: 140, height: 28)
        }
        .frame(width: 70, height: 180)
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
                get: { session.level(attribute: attribute) },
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

    private var goboRow: some View {
        VStack(alignment: .leading) {
            Text("Gobo").font(.caption.weight(.semibold))
            HStack {
                ForEach(0..<6, id: \.self) { slot in
                    Button("\(slot + 1)") { session.setLevel(attribute: "gobo", value: Double(slot) / 5) }
                        .buttonStyle(ConsoleChipStyle(selected: false))
                }
            }
        }
    }

    private var liveBoard: some View {
        HStack(spacing: 0) {
            VStack {
                Text("Master").font(.caption2)
                Slider(value: Binding(
                    get: { session.snapshot?.grandMaster ?? 1 },
                    set: { session.setGrandMaster($0) }
                ), in: 0...1)
                .frame(width: 28, height: 160)
                .rotationEffect(.degrees(-90))
                .frame(width: 160, height: 28)
                Button("\(Int(bpm))") { bpm = session.tapTempo() }
                    .buttonStyle(.plain)
                    .font(.caption.weight(.bold))
                Text("bpm").font(.caption2).foregroundStyle(ConsoleTheme.secondary)
            }
            .frame(width: 78)
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Picker("Page", selection: Binding(
                        get: { session.currentPage?.id ?? session.show.pages.first?.id ?? 0 },
                        set: { session.setPage($0) }
                    )) {
                        ForEach(session.show.pages, id: \.id) { page in
                            Text(page.name).tag(page.id)
                        }
                    }
                    .frame(width: 260)
                    Text("Exact Lightkey sizes")
                        .font(.caption2)
                        .foregroundStyle(ConsoleTheme.secondary)
                    Spacer()
                }
                ScrollView([.horizontal, .vertical]) {
                    liveCanvas
                        .frame(width: liveCanvasSize.width, height: liveCanvasSize.height, alignment: .topLeading)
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
        let current = session.currentPage?.frames ?? []
        let pinned = session.show.pages.flatMap(\.frames).filter(\.pinned)
        var seen: Set<String> = []
        return (pinned + current).filter { seen.insert($0.id).inserted }
            .sorted { ($0.kind == "frame" ? 0 : 1) < ($1.kind == "frame" ? 0 : 1) }
    }

    private var liveCanvas: some View {
        let frames = shownFrames
        let originX = frames.map(\.x).min() ?? 0
        let originY = frames.map(\.y).min() ?? 0
        return ZStack(alignment: .topLeading) {
            ForEach(frames) { frame in
                liveItem(frame, originX: originX, originY: originY)
            }
        }
    }

    private func liveItem(_ frame: LiveFrame, originX: Double, originY: Double) -> some View {
        let width = max(8, frame.width)
        let height = max(8, frame.height)
        return Group {
            if frame.kind == "frame" {
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.white.opacity(0.22), lineWidth: 1)
                    .background(Color.white.opacity(0.03))
                    .overlay(alignment: .topLeading) {
                        Text(frame.title).font(.caption.weight(.semibold)).padding(.horizontal, 8).padding(.top, 4)
                    }
                    .allowsHitTesting(false)
            } else if frame.kind == "label" {
                Text(frame.title)
                    .font(.caption2)
                    .foregroundStyle(ConsoleTheme.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            } else {
                liveButton(frame)
            }
        }
        .frame(width: width, height: height)
        .position(x: frame.x - originX + width / 2 + 8, y: frame.y - originY + height / 2 + 8)
        .contextMenu {
            if frame.kind == "frame" {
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
            Text("Pinned frames stay up on every page. Group masters scale a group's intensity without covering a Design override. Move in black pre-positions a cue list while the fixtures are dark.")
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
            ForEach(session.show.groups.prefix(6), id: \.id) { group in
                HStack {
                    Text(group.name).frame(width: 140, alignment: .leading)
                    Slider(value: Binding(
                        get: { group.master },
                        set: { value in
                            session.edit { show in
                                guard let index = show.groups.firstIndex(where: { $0.id == group.id }) else { return }
                                show.groups[index].master = value
                            }
                        }
                    ), in: 0...1)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private func liveButton(_ frame: LiveFrame) -> some View {
        let active = session.snapshot?.playbacks.first { $0.id == frame.playbackID }?.active == true
        let letter = session.show.hotkeys.first { $0.playbackID == frame.playbackID }?.chord.key
        return Button {
            guard frame.kind != "flash", let id = frame.playbackID else { return }
            session.press(id, down: true)
        } label: {
            HStack {
                Text(frame.title).font(.caption.weight(.bold)).lineLimit(2)
                Spacer(minLength: 0)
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
            guard frame.kind == "flash", heldFlash != frame.id, let id = frame.playbackID else { return }
            heldFlash = frame.id
            session.press(id, down: true)
        }.onEnded { _ in
            guard frame.kind == "flash", let id = frame.playbackID else { return }
            heldFlash = nil
            session.press(id, down: false)
        })
        .assignControl(HotkeyLearn(action: frame.kind == "flash" ? .flash : .toggle, mode: frame.kind == "flash" ? .hold : .toggle, playbackID: frame.playbackID, replace: true))
        .foregroundStyle(.white)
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
