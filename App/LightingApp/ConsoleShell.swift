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

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                plot
                presetTree
                    .frame(width: 280)
            }
            .frame(maxHeight: .infinity)
            bottom
                .frame(minHeight: 280, maxHeight: 420)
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
                Text("\(visibleFixtures.count) fixtures")
                    .font(.caption)
                    .foregroundStyle(ConsoleTheme.secondary)
            }
            .padding(10)
            GeometryReader { geo in
                ZStack(alignment: .topLeading) {
                    plotBackground(in: geo.size)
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
        let point = plotPoint(fixture, in: size)
        let selected = session.selectedFixtureIDs.contains(fixture.id)
        let look = session.looks[fixture.id]
        return VStack(spacing: 2) {
            Circle()
                .fill(look?.display ?? Color.white.opacity(0.2))
                .frame(width: 18, height: 18)
                .overlay(Circle().stroke(selected ? ConsoleTheme.back : Color.white.opacity(0.4), lineWidth: selected ? 3 : 1))
            Text(fixture.name)
                .font(.caption2.weight(.bold))
                .foregroundStyle(.white)
        }
        .position(point)
        .onTapGesture { session.toggleFixture(fixture.id, exclusive: false) }
    }

    private func plotPoint(_ fixture: Fixture, in size: CGSize) -> CGPoint {
        let points = visibleFixtures.compactMap { fixture -> (Double, Double)? in
            if let x = fixture.xMM, let y = fixture.yMM { return (x, y) }
            if let x = fixture.stageX, let y = fixture.stageY { return (x, y) }
            return nil
        }
        let xs = points.map(\.0)
        let ys = points.map(\.1)
        let minX = xs.min() ?? 0
        let maxX = xs.max() ?? 1
        let minY = ys.min() ?? 0
        let maxY = ys.max() ?? 1
        let spanX = max(1, maxX - minX)
        let spanY = max(1, maxY - minY)
        let rawX = fixture.xMM ?? fixture.stageX ?? 0.5
        let rawY = fixture.yMM ?? fixture.stageY ?? 0.5
        let nx = points.isEmpty ? rawX : (rawX - minX) / spanX
        let ny = points.isEmpty ? rawY : (rawY - minY) / spanY
        let pad: CGFloat = 36
        return CGPoint(
            x: pad + nx * (size.width - pad * 2),
            y: pad + (1 - ny) * (size.height - pad * 2)
        )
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
                let hits = visibleFixtures.filter { rect.contains(plotPoint($0, in: size)) }.map(\.id)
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
            }
            .frame(width: 70)
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Picker("Page", selection: Binding(
                        get: { session.currentPage?.id ?? session.show.pages.first?.id ?? 0 },
                        set: { session.setPage($0) }
                    )) {
                        ForEach(session.show.pages, id: \.id) { page in
                            Text(page.name).tag(page.id)
                        }
                    }
                    .frame(width: 240)
                    Button("\(Int(bpm)) bpm") { bpm = session.tapTempo() }
                        .buttonStyle(ConsoleChipStyle(selected: false))
                    Spacer()
                }
                GeometryReader { geo in
                    let page = session.currentPage
                    let frames = (page?.frames ?? []).sorted { ($0.kind == "frame" ? 0 : 1) < ($1.kind == "frame" ? 0 : 1) }
                    ZStack(alignment: .topLeading) {
                        ForEach(frames) { frame in
                            liveItem(frame, in: geo.size, frames: frames)
                        }
                    }
                }
            }
            .padding(8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.07, green: 0.09, blue: 0.13))
    }

    private func liveItem(_ frame: LiveFrame, in size: CGSize, frames: [LiveFrame]) -> some View {
        let scale = boardScale(frames, in: size)
        let origin = boardOrigin(frames)
        let x = (frame.x - origin.0) * scale
        let y = (frame.y - origin.1) * scale
        let width = max(24, frame.width * scale)
        let height = max(18, frame.height * scale)
        let body = Group {
            if frame.kind == "frame" {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.white.opacity(0.18), lineWidth: 1)
                    .overlay(alignment: .topLeading) {
                        Text(frame.title).font(.caption.weight(.semibold)).padding(4)
                    }
                    .allowsHitTesting(false)
            } else {
                liveButton(frame)
            }
        }
        .frame(width: width, height: height)
        .position(x: x + width / 2, y: y + height / 2)
        if editingBoard && frame.kind != "frame" {
            return AnyView(body.gesture(dragFrame(frame, scale: scale)))
        }
        return AnyView(body)
    }

    private func liveButton(_ frame: LiveFrame) -> some View {
        let active = session.snapshot?.playbacks.first { $0.id == frame.playbackID }?.active == true
        let letter = session.show.hotkeys.first { $0.playbackID == frame.playbackID }?.chord.key
        return Button {
            if let id = frame.playbackID { session.press(id, down: true) }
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
        .assignControl(HotkeyLearn(action: .toggle, mode: .toggle, playbackID: frame.playbackID, replace: true))
        .foregroundStyle(.white)
    }

    private func dragFrame(_ frame: LiveFrame, scale: Double) -> some Gesture {
        DragGesture().onEnded { value in
            guard let page = session.currentPage else { return }
            session.edit { show in
                guard let pageIndex = show.pages.firstIndex(where: { $0.id == page.id }),
                      let index = show.pages[pageIndex].frames.firstIndex(where: { $0.id == frame.id }) else { return }
                show.pages[pageIndex].frames[index].x += value.translation.width / scale
                show.pages[pageIndex].frames[index].y += value.translation.height / scale
            }
        }
    }

    private func boardOrigin(_ frames: [LiveFrame]) -> (Double, Double) {
        let minX = frames.map(\.x).min() ?? 0
        let minY = frames.map(\.y).min() ?? 0
        return (minX, minY)
    }

    private func boardScale(_ frames: [LiveFrame], in size: CGSize) -> Double {
        let maxX = frames.map { $0.x + $0.width }.max() ?? 1
        let maxY = frames.map { $0.y + $0.height }.max() ?? 1
        let origin = boardOrigin(frames)
        let spanX = max(1, maxX - origin.0)
        let spanY = max(1, maxY - origin.1)
        return min((size.width - 8) / spanX, (size.height - 8) / spanY)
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
