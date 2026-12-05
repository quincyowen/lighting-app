import SwiftUI
import LightEngine

struct LiveView: View {
    @EnvironmentObject private var session: ShowSession
    @State private var cueName = ""
    @State private var held: Set<String> = []

    var body: some View {
        HStack(spacing: 0) {
            VStack(spacing: 0) {
                pageBar
                ScrollView {
                    if session.pagePlaybacks.isEmpty {
                        Text("This page has no playbacks yet. Unlock and add a cue list.")
                            .foregroundStyle(ConsoleTheme.secondary)
                            .padding(24)
                    } else {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 168), spacing: 12)], spacing: 12) {
                            ForEach(session.pagePlaybacks, id: \.id) { playback in
                                playbackButton(playback)
                            }
                        }
                        .padding(16)
                    }
                }
                transport
                faders
            }
            VStack(spacing: 0) {
                stack
                Rectangle().fill(ConsoleTheme.line).frame(height: 1)
                StageCanvas(interactive: false)
                    .frame(height: 260)
            }
            .frame(width: 360)
            .background(ConsoleTheme.panel)
        }
        .overlay(alignment: .topTrailing) {
            if session.showHotkeyMap {
                HotkeyMapView()
                    .padding(12)
            }
        }
        .focusable()
        .onKeyPress(.space) {
            session.go()
            return .handled
        }
    }

    private var pageBar: some View {
        HStack(spacing: 8) {
            Text("Pages")
                .font(.caption.weight(.bold))
                .foregroundStyle(ConsoleTheme.secondary)
            ForEach(session.show.pages, id: \.id) { page in
                Button(page.name) { session.setPage(page.id) }
                    .buttonStyle(ConsoleChipStyle(selected: session.currentPage?.id == page.id))
            }
            if !session.show.groups.isEmpty {
                ForEach(session.show.groups) { group in
                    Button(group.name) { session.selectGroup(group.id) }
                        .buttonStyle(ConsoleChipStyle(selected: false))
                        .assignControl(HotkeyLearn(action: .selectGroup, groupID: group.id))
                }
            }
            Spacer()
            Button("Keys") { session.showHotkeyMap.toggle() }
                .buttonStyle(ConsoleChipStyle(selected: session.showHotkeyMap))
            if session.locked {
                Text("Volunteer")
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(ConsoleTheme.active.opacity(0.2)))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(ConsoleTheme.panel)
    }

    private func playbackButton(_ playback: Playback) -> some View {
        let snap = session.snapshot?.playbacks.first { $0.id == playback.id }
        let active = (snap?.active ?? false) && !(snap?.releasing ?? false)
        let color = ConsoleTheme.playback(playback.id, order: session.playbackOrder)
        return VStack(alignment: .leading, spacing: 6) {
            Text(playback.name)
                .font(.title3.weight(.bold))
                .lineLimit(1)
            Text(snap?.cueName ?? playback.button.rawValue)
                .font(.callout)
                .lineLimit(1)
                .foregroundStyle(ConsoleTheme.secondary)
            HStack {
                Text(active ? "ON" : playback.button.rawValue.uppercased())
                    .font(.caption.weight(.heavy))
                    .foregroundStyle(active ? Color.black : ConsoleTheme.secondary)
                Spacer()
                if linkCount(playback) > 0 {
                    HStack(spacing: 3) {
                        Image(systemName: "link")
                        Text("\(linkCount(playback))")
                    }
                    .font(.caption2.weight(.bold))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(Color.black.opacity(active ? 0.18 : 0.28)))
                    .accessibilityIdentifier("links-\(playback.id)")
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 108, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(active ? color : ConsoleTheme.raised)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(color, lineWidth: active ? 0 : 2)
        )
        .foregroundStyle(active ? Color.black : ConsoleTheme.text)
        .gesture(press(playback.id))
        .assignControl(HotkeyLearn(action: .go, playbackID: playback.id))
        .contextMenu {
            if !session.locked {
                Button("Learn MIDI for this button") {
                    let action = MIDIAction(rawValue: playback.button.rawValue) ?? .toggle
                    session.learn(action: action, playback: playback.id)
                }
                Button("Learn MIDI for this fader") {
                    session.learn(action: .go, playback: playback.id, velocityIsFader: true)
                }
            }
        }
        .accessibilityLabel(playback.name)
        .accessibilityIdentifier("playback-\(playback.id)")
        .accessibilityAddTraits(.isButton)
    }

    private func linkCount(_ playback: Playback) -> Int {
        let cueLinks = playback.cueIDs.reduce(0) { count, cueID in
            count + (session.show.cues.first { $0.id == cueID }?.links.count ?? 0)
        }
        return playback.links.count + cueLinks
    }

    private func press(_ id: String) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { _ in
                guard !held.contains(id) else { return }
                held.insert(id)
                session.selectedPlaybackID = id
                if let first = session.show.playbacks.first(where: { $0.id == id })?.cueIDs.first {
                    session.selectedCueID = first
                }
                session.press(id, down: true)
            }
            .onEnded { _ in
                held.remove(id)
                session.press(id, down: false)
            }
    }

    private var transport: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(session.selectedPlayback?.name ?? "No list")
                    .font(.headline)
                Text(currentCueLabel)
                    .font(.title2.weight(.semibold))
                    .lineLimit(1)
                HStack {
                    TextField("Cue name", text: $cueName)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 220)
                        .accessibilityIdentifier(AX.cueName)
                    Button("Go name") { session.goCue(named: cueName) }
                        .buttonStyle(ConsoleChipStyle(selected: false))
                        .accessibilityIdentifier(AX.cueGo)
                }
            }
            Spacer()
            Button("BACK") { session.back() }
                .buttonStyle(TransportStyle(color: ConsoleTheme.back))
                .accessibilityIdentifier(AX.back)
            Button("Learn cue") {
                if let cue = session.show.cues.first(where: { $0.id == session.selectedCueID }) {
                    session.learn(action: .cue, playback: session.selectedPlaybackID, cue: cue.name)
                }
            }
            .buttonStyle(ConsoleChipStyle(selected: false))
            .disabled(session.locked || session.selectedCueID == nil)
            Button("GO") { session.go() }
                .buttonStyle(TransportStyle(color: ConsoleTheme.go))
                .accessibilityIdentifier(AX.go)
        }
        .padding(16)
        .background(ConsoleTheme.panel)
    }

    private var currentCueLabel: String {
        guard let playback = session.selectedPlayback else { return "Add a cue list" }
        let snap = session.snapshot?.playbacks.first { $0.id == playback.id }
        if let number = snap?.cueNumber, let name = snap?.cueName {
            return "Cue \(number)  \(name)"
        }
        return "Ready"
    }

    private var faders: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .bottom, spacing: 16) {
                ForEach(session.pagePlaybacks, id: \.id) { playback in
                    VerticalFader(
                        title: playback.name,
                        value: faderBinding(playback.id),
                        tint: ConsoleTheme.playback(playback.id, order: session.playbackOrder)
                    )
                    .assignControl(HotkeyLearn(action: .fader, playbackID: playback.id, level: 1))
                    .contextMenu {
                        if !session.locked {
                            Button("Learn MIDI for this fader") {
                                session.learn(action: .go, playback: playback.id, velocityIsFader: true)
                            }
                        }
                    }
                }
                VerticalFader(
                    title: "Master",
                    value: Binding(
                        get: { session.snapshot?.grandMaster ?? 1 },
                        set: { session.setGrandMaster($0) }
                    ),
                    tint: ConsoleTheme.text
                )
                .assignControl(HotkeyLearn(action: .grandMaster, level: 0))
                Button {
                    session.toggleBlackout()
                } label: {
                    Text((session.snapshot?.blackout ?? false) ? "BLACKOUT\nON" : "BLACKOUT")
                        .font(.headline.weight(.heavy))
                        .multilineTextAlignment(.center)
                        .frame(width: 120, height: 120)
                        .background(RoundedRectangle(cornerRadius: 12).fill((session.snapshot?.blackout ?? false) ? ConsoleTheme.blackout : ConsoleTheme.raised))
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
                .assignControl(HotkeyLearn(action: .blackout, mode: .toggle))
                .accessibilityIdentifier(AX.blackout)
            }
            .padding(16)
        }
        .frame(height: 180)
        .background(ConsoleTheme.background)
    }

    private func faderBinding(_ id: String) -> Binding<Double> {
        Binding(
            get: { session.snapshot?.playbacks.first { $0.id == id }?.fader ?? 1 },
            set: { session.setFader(id, $0) }
        )
    }

    private var stack: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Playback stack")
                .font(.headline)
            Text("Higher priority wins. Partial means this list still owns some fixtures.")
                .font(.caption)
                .foregroundStyle(ConsoleTheme.secondary)
            ScrollView {
                VStack(spacing: 6) {
                    ForEach(session.stack) { row in
                        stackRow(row)
                    }
                }
            }
        }
        .padding(12)
        .frame(maxHeight: .infinity)
        .accessibilityIdentifier(AX.stack)
    }

    private func stackRow(_ row: StackRow) -> some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 2)
                .fill(session.outlineColor(row.ownerKey))
                .frame(width: 6)
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(row.name).font(.subheadline.weight(.semibold)).lineLimit(1)
                    Spacer()
                    Text(row.priorityLabel)
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(ConsoleTheme.secondary)
                }
                Text(row.detail)
                    .font(.caption2)
                    .foregroundStyle(ConsoleTheme.secondary)
                    .lineLimit(1)
            }
            Text(row.state.uppercased())
                .font(.caption2.weight(.heavy))
                .foregroundStyle(stateColor(row.state))
                .frame(width: 78, alignment: .trailing)
        }
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 8).fill(Color.white.opacity(row.state == "Off" ? 0.02 : 0.05)))
        .opacity(row.state == "Off" ? 0.45 : 1)
    }

    private func stateColor(_ state: String) -> Color {
        switch state {
        case "Active": return ConsoleTheme.active
        case "Partial": return ConsoleTheme.go
        case "Overridden": return ConsoleTheme.secondary
        case "Releasing": return ConsoleTheme.back
        default: return ConsoleTheme.secondary
        }
    }
}

struct VerticalFader: View {
    var title: String
    @Binding var value: Double
    var tint: Color

    var body: some View {
        VStack(spacing: 6) {
            Text("\(Int((value * 100).rounded()))")
                .font(.caption.monospacedDigit())
                .foregroundStyle(ConsoleTheme.secondary)
            GeometryReader { geo in
                ZStack(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: 6).fill(Color.white.opacity(0.08))
                    RoundedRectangle(cornerRadius: 6)
                        .fill(tint)
                        .frame(height: max(8, geo.size.height * value))
                }
                .gesture(DragGesture(minimumDistance: 0).onChanged { gesture in
                    let next = 1 - gesture.location.y / max(geo.size.height, 1)
                    value = min(1, max(0, next))
                })
            }
            .frame(width: 36, height: 110)
            Text(title)
                .font(.caption2)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(width: 72)
        }
    }
}

struct TransportStyle: ButtonStyle {
    var color: Color
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 28, weight: .heavy))
            .foregroundStyle(Color.black)
            .frame(minWidth: 120, minHeight: 72)
            .background(RoundedRectangle(cornerRadius: 14).fill(color.opacity(configuration.isPressed ? 0.75 : 1)))
    }
}
