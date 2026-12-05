import Foundation

/// The live page as an operator lays it out: buttons, faders, and frames, with hit testing,
/// grid resize, exclusivity, and a show-file round trip. Geometry is in points. 8 is the edit grid.
public enum LiveLayout {
    public static let grid: Double = LiveBoardMath.grid
    public static let guideSnap: Double = 6
    public static let handle: Double = 16
    public static let buttonSize = Size(width: 144, height: 64)
    public static let faderSize = Size(width: 88, height: 280)
    public static let frameSize = Size(width: 440, height: 200)

    public static let alwaysFrameID = "live-always"
    public static let mastersFrameID = "live-masters"
    public static let houseID = "live-house"
    public static let hazeID = "live-haze"
    public static let blackoutID = "live-blackout"
    public static let housePlaybackID = "live-house-pb"
    public static let hazePlaybackID = "live-haze-pb"

    public static let palette = ["3d6b4f", "3a4a68", "8a3a3a", "c4a15a", "5a4a8a", "2f6f8a", "1c2744"]

    public struct Size: Equatable {
        public var width: Double
        public var height: Double

        public init(width: Double, height: Double) {
            self.width = width
            self.height = height
        }
    }

    public enum Hit: Equatable {
        case miss
        case body(String)
        case resize(String)
    }

    /// What a pointer event does to a live control. Edit mode never fires a cue.
    public struct Pointer: Equatable {
        public var fire: Bool
        public var down: Bool

        public init(fire: Bool, down: Bool) {
            self.fire = fire
            self.down = down
        }
    }

    public enum Drop: Equatable {
        case preset(String)
        case cue(String)
        case playback(String)

        public var token: String {
            switch self {
            case .preset(let id): return "preset:\(id)"
            case .cue(let id): return "cue:\(id)"
            case .playback(let id): return "playback:\(id)"
            }
        }

        public var id: String {
            switch self {
            case .preset(let id), .cue(let id), .playback(let id): return id
            }
        }
    }

    public static func isBoardPlayback(_ id: String) -> Bool {
        id.hasPrefix("live-")
    }

    public static func defaultSize(kind: String) -> Size {
        switch kind {
        case "fader", "groupMaster": return faderSize
        case "frame": return frameSize
        case "label": return Size(width: 160, height: 24)
        case "blackout": return Size(width: 160, height: 64)
        default: return buttonSize
        }
    }

    public static func minimumSize(kind: String) -> Size {
        switch kind {
        case "fader", "groupMaster": return Size(width: 64, height: 200)
        case "frame": return Size(width: 96, height: 80)
        case "label": return Size(width: 32, height: 16)
        default: return Size(width: 48, height: 40)
        }
    }

    public static func parseDrop(_ raw: String) -> Drop? {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let colon = text.firstIndex(of: ":") else { return nil }
        let head = String(text[..<colon])
        let id = String(text[text.index(after: colon)...])
        guard !id.isEmpty else { return nil }
        switch head {
        case "preset": return .preset(id)
        case "cue": return .cue(id)
        case "playback": return .playback(id)
        default: return nil
        }
    }

    /// Toggle ignores the pointer coming up. Flash follows it down and up. Editing fires nothing.
    public static func pointer(kind: String, down: Bool, editing: Bool) -> Pointer {
        if editing { return Pointer(fire: false, down: false) }
        if kind == "flash" { return Pointer(fire: true, down: down) }
        if down { return Pointer(fire: true, down: true) }
        return Pointer(fire: false, down: false)
    }

    public static func behavior(kind: String) -> ButtonMode {
        kind == "flash" ? .flash : .toggle
    }

    /// Front-most control under the point. Frames sit behind buttons. The corner handle wins while editing.
    public static func hit(x: Double, y: Double, controls: [LiveFrame], editing: Bool) -> Hit {
        let ordered = controls.sorted { layer($0) < layer($1) }
        for control in ordered.reversed() {
            if editing, control.kind != "label", inHandle(x, y, control) {
                return .resize(control.id)
            }
            if contains(x, y, control) {
                return .body(control.id)
            }
        }
        return .miss
    }

    public static func contains(_ x: Double, _ y: Double, _ frame: LiveFrame) -> Bool {
        x >= frame.x && x < frame.x + frame.width && y >= frame.y && y < frame.y + frame.height
    }

    public static func inHandle(_ x: Double, _ y: Double, _ frame: LiveFrame) -> Bool {
        let side = min(handle, frame.width, frame.height)
        return x >= frame.x + frame.width - side && x <= frame.x + frame.width
            && y >= frame.y + frame.height - side && y <= frame.y + frame.height
    }

    public static func snap(_ value: Double) -> Double {
        LiveBoardMath.snap(value)
    }

    /// A nearby edge within 6 points wins. Otherwise the value snaps to the 8-point grid.
    public static func snapGuide(_ value: Double, guides: [Double]) -> Double {
        if let guide = guides.min(by: { abs($0 - value) < abs($1 - value) }), abs(guide - value) <= guideSnap {
            return guide
        }
        return snap(value)
    }

    public static func moved(_ control: LiveFrame, x: Double, y: Double, among others: [LiveFrame]) -> LiveFrame {
        var copy = control
        let neighbors = others.filter { $0.id != control.id && $0.kind != "frame" && $0.kind != "label" }
        copy.x = snapGuide(x, guides: neighbors.flatMap { [$0.x, $0.x + $0.width] })
        copy.y = snapGuide(y, guides: neighbors.flatMap { [$0.y, $0.y + $0.height] })
        return adoptSection(copy, among: others)
    }

    public static func resized(_ control: LiveFrame, width: Double, height: Double) -> LiveFrame {
        var copy = control
        let floor = minimumSize(kind: control.kind)
        copy.width = max(floor.width, snap(width))
        copy.height = max(floor.height, snap(height))
        return copy
    }

    /// Buttons, flashes, and faders join the smallest frame that contains their center.
    public static func adoptSection(_ control: LiveFrame, among others: [LiveFrame]) -> LiveFrame {
        guard joinsFrame(control.kind) else { return control }
        var copy = control
        copy.section = containingFrame(copy, frames: others)?.title
        return copy
    }

    public static func containingFrame(_ control: LiveFrame, frames: [LiveFrame]) -> LiveFrame? {
        let centerX = control.x + control.width / 2
        let centerY = control.y + control.height / 2
        return frames
            .filter { $0.kind == "frame" && $0.id != control.id && contains(centerX, centerY, $0) }
            .min { area($0) < area($1) }
    }

    public static func relabeled(_ control: LiveFrame, title: String) -> LiveFrame {
        var copy = control
        copy.title = title
        return copy
    }

    public static func recolored(_ control: LiveFrame, color: String) -> LiveFrame {
        var copy = control
        let cleaned = color.trimmingCharacters(in: CharacterSet.alphanumerics.inverted).lowercased()
        copy.color = cleaned.isEmpty ? control.color : String(cleaned.prefix(6))
        return copy
    }

    public static func deleted(_ frames: [LiveFrame], id: String) -> [LiveFrame] {
        frames.filter { $0.id != id }
    }

    /// The current page, plus every pinned control, frames drawn first. Duplicate ids are dropped.
    public static func visible(on pageID: Int, pages: [Page]) -> [LiveFrame] {
        let current = pages.first { $0.id == pageID }?.frames ?? []
        let pinned = pages.flatMap(\.frames).filter(\.pinned)
        var seen: Set<String> = []
        return (pinned + current).filter { seen.insert($0.id).inserted }
            .sorted { layer($0) < layer($1) }
    }

    /// Adds the pinned house, haze, and blackout controls, a group-master fader per group,
    /// and a button for every playback that is not on the board yet. A second call changes nothing.
    public static func ensuring(_ show: Show) -> Show {
        var copy = show
        if copy.pages.isEmpty {
            copy.pages = [Page(id: 1, name: "Main", playbackIDs: [])]
        }
        installUtilities(&copy)
        placeUnassigned(&copy)
        return copy
    }

    /// Drops a preset, cue, or playback onto the page, or adds an empty control when `drop` is nil.
    public static func insert(
        drop: Drop?,
        kind: String?,
        name: String?,
        x: Double,
        y: Double,
        pageID: Int,
        into show: inout Show
    ) {
        guard let pageIndex = show.pages.firstIndex(where: { $0.id == pageID }) else { return }
        if case .playback(let playbackID) = drop,
           show.pages[pageIndex].frames.contains(where: { $0.playbackID == playbackID }) {
            return
        }
        let resolved = resolve(drop: drop, kind: kind, name: name, show: show)
        var taken = takenIDs(show)
        let cueID = resolved.cue.map { _ in freshID("cue", taken: &taken) }
        let playbackID = resolved.reusePlaybackID ?? freshID("pb", taken: &taken)
        if var cue = resolved.cue, let cueID {
            cue.id = cueID
            show.cues.append(cue)
        }
        if resolved.reusePlaybackID == nil {
            var playback = resolved.playback ?? Playback(
                id: playbackID,
                name: resolved.title,
                priority: LiveBoardMath.rank(page: show.pages[pageIndex].priority, frame: 5, button: 5),
                cueIDs: cueID.map { [$0] } ?? [],
                moveInBlack: false,
                button: behavior(kind: resolved.kind)
            )
            playback.id = playbackID
            playback.name = resolved.title
            playback.priority = LiveBoardMath.rank(page: show.pages[pageIndex].priority, frame: 5, button: 5)
            if playback.cueIDs.isEmpty, let cueID { playback.cueIDs = [cueID] }
            playback.button = behavior(kind: resolved.kind)
            show.playbacks.append(playback)
        }
        let size = defaultSize(kind: resolved.kind)
        let among = visible(on: pageID, pages: show.pages)
        let spot = LiveBoardMath.place(
            x: snap(x),
            y: snap(y),
            width: size.width,
            height: size.height,
            occupied: blockers(among)
        )
        var frame = LiveFrame(
            id: freshID(resolved.kind == "fader" ? "fader" : "btn", taken: &taken),
            title: resolved.title,
            kind: resolved.kind,
            playbackID: playbackID,
            x: spot.0,
            y: spot.1,
            width: size.width,
            height: size.height,
            color: resolved.color,
            pinned: false
        )
        frame = adoptSection(frame, among: among)
        show.pages[pageIndex].frames.append(frame)
        if !show.pages[pageIndex].playbackIDs.contains(playbackID) {
            show.pages[pageIndex].playbackIDs.append(playbackID)
        }
    }

    /// Dropping onto an existing fader or button assigns that preset, cue, or playback.
    public static func assign(_ drop: Drop, to frameID: String, in show: inout Show) {
        guard let located = locate(frameID, in: show) else { return }
        var frame = show.pages[located.page].frames[located.index]
        guard frame.kind == "button" || frame.kind == "flash" || frame.kind == "fader" else { return }
        switch drop {
        case .preset(let presetID):
            guard let preset = show.presets.first(where: { $0.id == presetID }) else { return }
            write(preset: preset, intoCueOf: frame, show: &show)
            frame.title = preset.name
        case .cue(let cueID):
            guard let cue = show.cues.first(where: { $0.id == cueID }) else { return }
            write(cue: cue, intoCueOf: frame, show: &show)
            frame.title = cue.name
        case .playback(let playbackID):
            guard let playback = show.playbacks.first(where: { $0.id == playbackID }) else { return }
            frame.playbackID = playbackID
            frame.title = playback.name
            frame.kind = playback.button == .flash ? "flash" : frame.kind
            if !show.pages[located.page].playbackIDs.contains(playbackID) {
                show.pages[located.page].playbackIDs.append(playbackID)
            }
        }
        show.pages[located.page].frames[located.index] = frame
    }

    public static func groupMasterID(_ groupID: String) -> String {
        "live-gm-\(groupID)"
    }

    // MARK: - Board seeding

    private static func installUtilities(_ show: inout Show) {
        guard let pageIndex = show.pages.indices.first else { return }
        let always = LiveFrame(
            id: alwaysFrameID,
            title: "Always",
            kind: "frame",
            x: 16,
            y: 16,
            width: 560,
            height: 328,
            color: "1c2744",
            section: "Always",
            priority: 8,
            pinned: true
        )
        appendFrame(always, page: pageIndex, show: &show)

        installCueButton(
            frameID: houseID,
            playbackID: housePlaybackID,
            cueID: "live-house-cue",
            title: "House lights",
            kind: "button",
            color: "c4a15a",
            x: 32,
            y: 48,
            width: 160,
            height: 64,
            fixtures: show.fixtures.filter(isHouse).map(\.id),
            levels: ["dimmer": 1],
            fader: 1,
            page: pageIndex,
            show: &show
        )
        installCueButton(
            frameID: blackoutID,
            playbackID: nil,
            cueID: nil,
            title: "Blackout",
            kind: "blackout",
            color: "8a3a3a",
            x: 208,
            y: 48,
            width: 160,
            height: 64,
            fixtures: [],
            levels: [:],
            fader: 1,
            page: pageIndex,
            show: &show
        )
        installCueButton(
            frameID: hazeID,
            playbackID: hazePlaybackID,
            cueID: "live-haze-cue",
            title: "Haze",
            kind: "fader",
            color: "5a6a78",
            x: 384,
            y: 48,
            width: faderSize.width,
            height: faderSize.height,
            fixtures: show.fixtures.filter(isHaze).map(\.id),
            levels: ["dimmer": 1, "fan": 0.5],
            fader: 0,
            page: pageIndex,
            show: &show
        )

        let groups = show.groups
        if !groups.isEmpty {
            let width = 32 + Double(groups.count) * 104
            appendFrame(LiveFrame(
                id: mastersFrameID,
                title: "Masters",
                kind: "frame",
                x: 592,
                y: 16,
                width: width,
                height: 328,
                color: "1c2744",
                section: "Masters",
                priority: 8,
                pinned: true
            ), page: pageIndex, show: &show)
            for (offset, group) in groups.enumerated() {
                let frame = LiveFrame(
                    id: groupMasterID(group.id),
                    title: group.name,
                    kind: "groupMaster",
                    x: 608 + Double(offset) * 104,
                    y: 48,
                    width: faderSize.width,
                    height: faderSize.height,
                    color: group.color,
                    section: "Masters",
                    pinned: true,
                    groupID: group.id
                )
                appendFrame(frame, page: pageIndex, show: &show)
            }
        }
    }

    private static func installCueButton(
        frameID: String,
        playbackID: String?,
        cueID: String?,
        title: String,
        kind: String,
        color: String,
        x: Double,
        y: Double,
        width: Double,
        height: Double,
        fixtures: [String],
        levels: [String: Double],
        fader: Double,
        page: Int,
        show: inout Show
    ) {
        if show.pages.contains(where: { $0.frames.contains { $0.id == frameID } }) { return }
        var attached: String?
        if let playbackID, let cueID {
            if !show.cues.contains(where: { $0.id == cueID }) {
                show.cues.append(Cue(
                    id: cueID,
                    name: title,
                    fadeIn: 0.3,
                    fadeOut: 0.3,
                    fixtureValues: fixtureLevels(fixtures, levels: levels, show: show)
                ))
            }
            if !show.playbacks.contains(where: { $0.id == playbackID }) {
                show.playbacks.append(Playback(
                    id: playbackID,
                    name: title,
                    priority: LiveBoardMath.rank(page: show.pages[page].priority, frame: 8, button: 5),
                    cueIDs: [cueID],
                    moveInBlack: false,
                    fader: fader,
                    button: .toggle
                ))
            }
            attached = playbackID
            if !show.pages[page].playbackIDs.contains(playbackID) {
                show.pages[page].playbackIDs.append(playbackID)
            }
        }
        appendFrame(LiveFrame(
            id: frameID,
            title: title,
            kind: kind,
            playbackID: attached,
            x: x,
            y: y,
            width: width,
            height: height,
            color: color,
            section: "Always",
            pinned: true
        ), page: page, show: &show)
    }

    private static func placeUnassigned(_ show: inout Show) {
        var placed = Set(show.pages.flatMap(\.frames).compactMap(\.playbackID))
        for pageIndex in show.pages.indices {
            let missing = show.pages[pageIndex].playbackIDs.filter { id in
                !placed.contains(id) && show.playbacks.contains { $0.id == id }
            }
            missing.forEach { placed.insert($0) }
            guard !missing.isEmpty else { continue }
            let visibleFrames = visible(on: show.pages[pageIndex].id, pages: show.pages)
            let originX = (visibleFrames.map { $0.x + $0.width }.max() ?? 16) + 16
            let originY = 16.0
            let step = buttonSize.width + grid
            let width = 32 + Double(missing.count) * step - grid
            let frameID = "live-looks-\(show.pages[pageIndex].id)"
            appendFrame(LiveFrame(
                id: frameID,
                title: "Looks",
                kind: "frame",
                x: snap(originX),
                y: originY,
                width: width,
                height: 128,
                color: "1c2744",
                section: "Looks",
                priority: 5
            ), page: pageIndex, show: &show)
            let frameX = show.pages[pageIndex].frames.first { $0.id == frameID }?.x ?? snap(originX)
            for (offset, playbackID) in missing.enumerated() {
                guard let playback = show.playbacks.first(where: { $0.id == playbackID }) else { continue }
                var taken = takenIDs(show)
                let kind = playback.button == .flash ? "flash" : "button"
                let frame = LiveFrame(
                    id: freshID("btn", taken: &taken),
                    title: playback.name,
                    kind: kind,
                    playbackID: playbackID,
                    x: frameX + 16 + Double(offset) * (buttonSize.width + grid),
                    y: originY + 48,
                    width: buttonSize.width,
                    height: buttonSize.height,
                    color: palette[offset % palette.count],
                    section: "Looks"
                )
                show.pages[pageIndex].frames.append(frame)
            }
        }
    }

    private static func appendFrame(_ frame: LiveFrame, page: Int, show: inout Show) {
        guard show.pages.indices.contains(page) else { return }
        guard !show.pages.contains(where: { $0.frames.contains { $0.id == frame.id } }) else { return }
        show.pages[page].frames.append(frame)
    }

    // MARK: - Drop resolution

    private struct Resolved {
        var title: String
        var kind: String
        var cue: Cue?
        var playback: Playback?
        var reusePlaybackID: String?
        var color: String
    }

    private static func resolve(drop: Drop?, kind: String?, name: String?, show: Show) -> Resolved {
        let requested = kind ?? "button"
        switch drop {
        case .preset(let id):
            let preset = show.presets.first { $0.id == id }
            let title = preset?.name ?? name ?? "Preset"
            return Resolved(
                title: title,
                kind: requested,
                cue: Cue(
                    id: "pending",
                    name: title,
                    fadeIn: 0.3,
                    fadeOut: 0.3,
                    presets: preset.map { [$0.id] } ?? [],
                    fixtureValues: preset?.fixtureValues ?? [:]
                ),
                color: "3d6b4f"
            )
        case .cue(let id):
            let cue = show.cues.first { $0.id == id }
            let title = cue?.name ?? name ?? "Cue"
            return Resolved(
                title: title,
                kind: requested,
                playback: Playback(
                    id: "pending",
                    name: title,
                    priority: 50_505,
                    cueIDs: cue.map { [$0.id] } ?? [],
                    moveInBlack: false,
                    button: behavior(kind: requested)
                ),
                color: "3a4a68"
            )
        case .playback(let id):
            let playback = show.playbacks.first { $0.id == id }
            let title = playback?.name ?? name ?? "Playback"
            let kind = playback?.button == .flash ? "flash" : requested
            return Resolved(title: title, kind: kind, reusePlaybackID: id, color: "5a4a8a")
        case nil:
            let title = name ?? (requested == "fader" ? "Fader" : "Button")
            return Resolved(
                title: title,
                kind: requested,
                cue: Cue(id: "pending", name: title, fadeIn: 0.3, fadeOut: 0.3),
                color: requested == "fader" ? "2f6f8a" : "3d6b4f"
            )
        }
    }

    private static func write(preset: Preset, intoCueOf frame: LiveFrame, show: inout Show) {
        guard let playbackID = frame.playbackID,
              let playback = show.playbacks.first(where: { $0.id == playbackID }),
              let cueID = playback.cueIDs.first,
              let index = show.cues.firstIndex(where: { $0.id == cueID }) else { return }
        if !show.cues[index].presets.contains(preset.id) {
            show.cues[index].presets.append(preset.id)
        }
        show.cues[index].name = preset.name
        for (fixture, values) in preset.fixtureValues {
            show.cues[index].fixtureValues[fixture] = values
        }
        if let playbackIndex = show.playbacks.firstIndex(where: { $0.id == playbackID }) {
            show.playbacks[playbackIndex].name = preset.name
        }
    }

    private static func write(cue source: Cue, intoCueOf frame: LiveFrame, show: inout Show) {
        guard let playbackID = frame.playbackID,
              let playback = show.playbacks.first(where: { $0.id == playbackID }),
              let cueID = playback.cueIDs.first,
              let index = show.cues.firstIndex(where: { $0.id == cueID }) else { return }
        show.cues[index].name = source.name
        show.cues[index].fixtureValues = source.fixtureValues
        show.cues[index].groupValues = source.groupValues
        if let playbackIndex = show.playbacks.firstIndex(where: { $0.id == playbackID }) {
            show.playbacks[playbackIndex].name = source.name
        }
    }

    private static func locate(_ id: String, in show: Show) -> (page: Int, index: Int)? {
        for page in show.pages.indices {
            if let index = show.pages[page].frames.firstIndex(where: { $0.id == id }) {
                return (page, index)
            }
        }
        return nil
    }

    private static func fixtureLevels(_ ids: [String], levels: [String: Double], show: Show) -> [String: [String: CueCell]] {
        var result: [String: [String: CueCell]] = [:]
        for id in ids {
            guard let fixture = show.fixtures.first(where: { $0.id == id }),
                  let type = show.fixtureTypes.first(where: { $0.id == fixture.typeID }),
                  let mode = type.modes.first(where: { $0.id == fixture.modeID }) ?? type.modes.first else { continue }
            let known = Set(mode.channels.map(\.attribute))
            var cells: [String: CueCell] = [:]
            for (attribute, value) in levels where known.contains(attribute) {
                cells[attribute] = CueCell(value: value)
            }
            if !cells.isEmpty { result[id] = cells }
        }
        return result
    }

    private static func blockers(_ frames: [LiveFrame]) -> [(x: Double, y: Double, width: Double, height: Double)] {
        frames.filter { $0.kind != "frame" && $0.kind != "label" }.map {
            (x: $0.x, y: $0.y, width: $0.width, height: $0.height)
        }
    }

    private static func takenIDs(_ show: Show) -> Set<String> {
        Set(show.cues.map(\.id) + show.playbacks.map(\.id) + show.pages.flatMap(\.frames).map(\.id))
    }

    static func freshID(_ base: String, taken: inout Set<String>) -> String {
        let pieces = base.lowercased().split { !$0.isLetter && !$0.isNumber }
        let root = pieces.joined(separator: "-")
        let start = root.isEmpty ? "item" : root
        var id = start
        var number = 2
        while taken.contains(id) {
            id = "\(start)-\(number)"
            number += 1
        }
        taken.insert(id)
        return id
    }

    private static func joinsFrame(_ kind: String) -> Bool {
        kind == "button" || kind == "flash" || kind == "fader"
    }

    private static func layer(_ frame: LiveFrame) -> Int {
        frame.kind == "frame" ? 0 : 1
    }

    private static func area(_ frame: LiveFrame) -> Double {
        frame.width * frame.height
    }

    private static func isHouse(_ fixture: Fixture) -> Bool {
        "\(fixture.id) \(fixture.name) \(fixture.purpose ?? "")".lowercased().contains("house")
    }

    private static func isHaze(_ fixture: Fixture) -> Bool {
        let blob = "\(fixture.id) \(fixture.name) \(fixture.typeID) \(fixture.purpose ?? "")".lowercased()
        return blob.contains("haze") || blob.contains("fog")
    }
}
