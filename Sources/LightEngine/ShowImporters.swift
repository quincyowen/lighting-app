import Foundation

public struct ImportReport: Equatable {
    public var notes: [String]
    public var unmapped: [String]

    public init(notes: [String] = [], unmapped: [String] = []) {
        self.notes = notes
        self.unmapped = unmapped
    }

    public var summary: String {
        var lines = notes
        if !unmapped.isEmpty {
            lines.append("Some Lightkey details did not come across (\(unmapped.count) kinds). The names are in the import log, not in this window.")
        }
        return lines.joined(separator: "\n")
    }

    public var logText: String {
        (notes + [""] + unmapped.map { "Left out: \($0)" }).joined(separator: "\n")
    }
}

public enum ImportKind: String, Codable, CaseIterable {
    case gdtf
    case openFixtureLibrary
    case qlcplus
    case lightkeyTable
    case lightkeyProject
    case grandma2
    case grandma3
    case avolitesD4
    case freestyler
    case hog
    case mvr
}

public struct ImporterHook: Equatable {
    public var kind: ImportKind
    public var implemented: Bool
    public var summary: String
}

public enum ImportOutcome: Equatable {
    case fixture(FixtureType, ImportReport)
    case show(Show, ImportReport)
}

/// Fixture and show importers. Vendor console libraries are not bundled, and
/// encrypted libraries are not decrypted. Formats without a parser are hooks
/// that report themselves instead of pretending to read the file.
public enum ShowImport {
    public static let hooks: [ImporterHook] = [
        ImporterHook(kind: .gdtf, implemented: true, summary: "GDTF 1.2 description.xml inside a .gdtf zip"),
        ImporterHook(kind: .openFixtureLibrary, implemented: true, summary: "Open Fixture Library JSON (MIT)"),
        ImporterHook(kind: .qlcplus, implemented: true, summary: "QLC+ .qxf fixture XML"),
        ImporterHook(kind: .lightkeyTable, implemented: true, summary: "Lightkey CSV or TSV fixture table"),
        ImporterHook(kind: .lightkeyProject, implemented: true, summary: "Best-effort .lightkeyproj NSKeyedArchiver plist"),
        ImporterHook(kind: .grandma2, implemented: false, summary: "grandMA2 XML is reserved"),
        ImporterHook(kind: .grandma3, implemented: false, summary: "grandMA3 XML is reserved"),
        ImporterHook(kind: .avolitesD4, implemented: false, summary: "Avolites D4 is reserved"),
        ImporterHook(kind: .freestyler, implemented: false, summary: "Freestyler .fxt is reserved"),
        ImporterHook(kind: .hog, implemented: false, summary: "Hog user XML is reserved"),
        ImporterHook(kind: .mvr, implemented: true, summary: "MVR 1.6 GeneralSceneDescription.xml inside a .mvr zip"),
    ]

    public static func kind(filename: String, data: Data) -> ImportKind? {
        let name = filename.lowercased()
        if name.hasSuffix(".gdtf") || data.starts(with: [0x50, 0x4b, 0x03, 0x04]) { return .gdtf }
        if name.hasSuffix(".qxf") { return .qlcplus }
        if name.hasSuffix(".lightkeyproj") { return .lightkeyProject }
        if name.hasSuffix(".fxt") { return .freestyler }
        if name.hasSuffix(".d4") { return .avolitesD4 }
        if name.hasSuffix(".mvr") { return .mvr }
        if name.hasSuffix(".csv") || name.hasSuffix(".tsv") { return .lightkeyTable }
        if name.contains("grandma3") || name.hasSuffix(".xml") && name.contains("gma3") { return .grandma3 }
        if name.contains("grandma") || name.contains("ma2") { return .grandma2 }
        if name.contains("hog") { return .hog }
        if let text = String(data: data.prefix(800), encoding: .utf8)?.lowercased() {
            if text.contains("<gdtf") || text.contains("<fixturetype") { return .gdtf }
            if text.contains("<fixturedefinition") { return .qlcplus }
            if text.contains("availablechannels") { return .openFixtureLibrary }
        }
        if name.hasSuffix(".json") { return .openFixtureLibrary }
        return nil
    }

    public static func importData(
        _ data: Data,
        filename: String,
        id: String? = nil,
        library: [FixtureType] = []
    ) throws -> ImportOutcome {
        guard let kind = kind(filename: filename, data: data) else {
            throw LightError("Could not tell what \(filename) is. Use a GDTF, MVR, OFL JSON, QLC+ .qxf, Lightkey table, or .lightkeyproj file.")
        }
        if let hook = hooks.first(where: { $0.kind == kind }), !hook.implemented {
            throw LightError("\(hook.summary). No vendor library is bundled, and encrypted libraries are not decrypted.")
        }
        switch kind {
        case .gdtf:
            let (type, notes) = try GDTFImport.read(data, id: id)
            return .fixture(type, ImportReport(notes: notes))
        case .openFixtureLibrary:
            return .fixture(try FixtureImport.openFixtureLibrary(data, id: id), ImportReport(notes: [
                "Open Fixture Library JSON is MIT licensed. This file was read; the OFL catalog is not bundled.",
            ]))
        case .qlcplus:
            return .fixture(try QLCImport.read(data, id: id), ImportReport())
        case .lightkeyTable:
            return .fixture(try FixtureImport.lightkeyTable(data, id: id), ImportReport())
        case .lightkeyProject:
            let stem = URL(fileURLWithPath: filename).deletingPathExtension().lastPathComponent
            let (show, report) = try LightkeyProjectImport.read(data, library: library, name: stem)
            return .show(show, report)
        case .mvr:
            return .show(try MVRArchive.read(data), ImportReport(notes: [
                "MVR 1.6 scene. Embedded GDTF personalities were read. Meshes stay in the GDTF package.",
            ]))
        case .grandma2, .grandma3, .avolitesD4, .freestyler, .hog:
            throw LightError("\(kind.rawValue) import is not implemented.")
        }
    }
}

public enum FixtureMatch {
    public struct Hit: Equatable {
        public var type: FixtureType
        public var modeID: String
        public var score: Int
    }

    /// Scores make, model, and mode. 3 is an exact mode match, 2 is make and model.
    public static func best(manufacturer: String?, model: String?, mode: String?, in library: [FixtureType]) -> Hit? {
        var winner: Hit?
        for type in library {
            for fixtureMode in type.modes {
                let score = score(manufacturer: manufacturer, model: model, mode: mode, type: type, modeName: fixtureMode.name, modeID: fixtureMode.id)
                if score >= 2 && (winner == nil || score > winner!.score) {
                    winner = Hit(type: type, modeID: fixtureMode.id, score: score)
                }
            }
        }
        return winner
    }

    static func score(manufacturer: String?, model: String?, mode: String?, type: FixtureType, modeName: String, modeID: String) -> Int {
        let wantedModel = normalize(model)
        let haveModel = normalize(type.model ?? type.name)
        guard !wantedModel.isEmpty, wantedModel == haveModel else { return 0 }
        let wantedMake = normalize(manufacturer)
        let haveMake = normalize(type.manufacturer)
        if !wantedMake.isEmpty && !haveMake.isEmpty {
            let sameMake = wantedMake == haveMake || wantedMake.contains(haveMake) || haveMake.contains(wantedMake)
            if !sameMake { return 0 }
        }
        let wantedMode = normalize(mode)
        let haveMode = normalize(modeName)
        let haveID = normalize(modeID)
        if !wantedMode.isEmpty && (wantedMode == haveMode || wantedMode == haveID) { return 3 }
        return 2
    }

    static func normalize(_ text: String?) -> String {
        guard let text else { return "" }
        return text.lowercased().filter { $0.isLetter || $0.isNumber }
    }
}

enum LightkeyProjectImport {
    static func read(_ data: Data, library: [FixtureType], name: String? = nil) throws -> (Show, ImportReport) {
        var format = PropertyListSerialization.PropertyListFormat.xml
        let plist: Any
        do {
            plist = try PropertyListSerialization.propertyList(from: data, options: [], format: &format)
        } catch {
            throw LightError("Lightkey project is not a property list. Encrypted libraries are not decrypted.")
        }
        guard let archive = plist as? [String: Any],
              let objects = archive["$objects"] as? [Any],
              let top = archive["$top"] as? [String: Any] else {
            throw LightError("Lightkey project is not an NSKeyedArchiver file")
        }
        let graph = ArchiveGraph(objects: objects)
        var unmapped: [String] = []
        let known: Set<String> = [
            "LXDMXFixture", "LXFixtureProfile", "LXPersonality", "LXDMXUniverse",
            "LXPreset", "LXPresetGroup", "LXRootPresetGroup", "LXCue", "LXCpanButton",
            "LXControlPanel", "LXBindingsCategory", "LXBindingsConfiguration", "LXBinding",
            "LXMIDITrigger", "LXAction", "NSArray", "NSMutableArray", "NSDictionary",
            "NSMutableDictionary", "NSSet", "NSUUID", "NSMutableString", "NSString",
        ]
        var seen: Set<String> = []
        for object in objects {
            guard let name = graph.className(object), name.hasPrefix("LX"), !known.contains(name) else { continue }
            if seen.insert(name).inserted {
                unmapped.append(name)
            }
        }
        if seen.contains(where: { $0.lowercased().contains("effect") }) || objects.contains(where: { graph.className($0)?.contains("Effect") == true }) {
            if !unmapped.contains(where: { $0.lowercased().contains("effect") }) {
                unmapped.append("native effects")
            }
        }

        var notes = [
            "Lightkey project read with the field names from the MIT-licensed unofficial map at https://github.com/jimhoggey/Lightkey-Skill. Native effects and movement paths are reported, not decoded.",
        ]
        var profiles: [String: FixtureType] = [:]
        for profile in graph.instances(of: "LXFixtureProfile") {
            let name = graph.string(profile["name"]) ?? "Fixture"
            let manufacturer = graph.string(profile["manufacturer"])
            let personalities = graph.array(profile["personalities"])
            var modes: [FixtureMode] = []
            for (modeIndex, personality) in personalities.enumerated() {
                let footprint = graph.int(personality["footprint"])
                let modeName = graph.string(personality["customName"])
                    ?? graph.string(personality["name"])
                    ?? (footprint.map { "Mode \(modeIndex + 1) (\($0) ch)" } ?? "Mode \(modeIndex + 1)")
                let caps = graph.array(personality["capabilities"])
                var channels: [ChannelDef] = []
                var usedAttributes: Set<String> = []
                let sorted = caps.enumerated().sorted { lhs, rhs in
                    let left = graph.int(lhs.element["channel"]) ?? lhs.offset + 1
                    let right = graph.int(rhs.element["channel"]) ?? rhs.offset + 1
                    return left < right
                }
                var expected = 1
                for (offset, cap) in sorted {
                    let channelNumber = graph.int(cap["channel"]) ?? offset + 1
                    while expected < channelNumber {
                        channels.append(ChannelDef(attribute: "", kind: .other, fadeable: false, gap: true))
                        expected += 1
                    }
                    let className = graph.className(cap) ?? ""
                    let label = graph.string(cap["customName"]) ?? graph.string(cap["name"]) ?? componentLabel(cap, graph: graph) ?? className
                    let mapped = mapCapability(className: className, name: label)
                    let fine = className.contains("Fine")
                    if fine, var previous = channels.last, !previous.gap {
                        previous.resolution = .bit16
                        channels[channels.count - 1] = previous
                        expected += 1
                        continue
                    }
                    var attribute = mapped.attribute
                    if !attribute.isEmpty && !usedAttributes.insert(attribute).inserted {
                        attribute = "\(attribute)-\(channelNumber)"
                    }
                    channels.append(ChannelDef(
                        attribute: attribute,
                        kind: mapped.kind,
                        fadeable: mapped.fadeable,
                        sourceName: label
                    ))
                    expected = channelNumber + 1
                }
                modes.append(FixtureMode(id: "mode-\(modeIndex)", name: modeName, channels: channels))
            }
            if modes.isEmpty {
                modes = [FixtureMode(id: "default", name: "Default", channels: [
                    ChannelDef(attribute: "dimmer", kind: .intensity, sourceName: "Dimmer"),
                ])]
                unmapped.append("profile \(name) had no personalities; a dimmer was assumed")
            }
            let uuid = graph.uuidString(profile["UUID"]) ?? slug(name)
            let type = FixtureType(
                id: slug(name).isEmpty ? uuid : slug(name),
                name: name,
                manufacturer: manufacturer,
                modes: modes,
                model: name,
                wheels: profileWheels(personalities, graph: graph)
            )
            profiles[uuid] = type
        }

        _ = library
        let assembled = try assemble(graph: graph, top: top, profiles: profiles, notes: &notes, unmapped: &unmapped, name: name)
        notes.insert("Imported \(assembled.show.fixtures.count) fixtures and \(assembled.show.pages.count) live pages. \(assembled.show.fixtures.filter { $0.layerID == "storage" }.count) fixtures are in storage, so they are not on the stage plot.", at: 0)
        if !unmapped.isEmpty { notes.append("Movement paths and native effects were kept as names. They do not play back yet.") }
        notes.append("Button colors are not stored in this Lightkey file, so each button is tinted from its frame.")
        if assembled.usesESP {
            notes.append("This show was saved for ENTTEC ESP Net. Switch the Storm to Art-Net or sACN in its web page before sending DMX. The project file has no IP address.")
        }
        return (assembled.show, ImportReport(notes: notes, unmapped: Array(Set(unmapped)).sorted()))
    }

    private struct Assembled {
        var show: Show
        var usesESP: Bool
    }

    private static func assemble(graph: ArchiveGraph, top: [String: Any], profiles: [String: FixtureType], notes: inout [String], unmapped: inout [String], name: String?) throws -> Assembled {
        let fixtureTypes = Array(profiles.values)
        var universeOf: [String: Int] = [:]
        var universeOutputs: [UniverseOutput] = []
        var usesESP = false
        for universe in graph.array(top["universes"]) {
            let index = graph.int(universe["index"]) ?? (universeOutputs.count + 1)
            for fixture in graph.array(universe["fixtures"]) {
                if let id = graph.uuidString(fixture["UUID"]) { universeOf[id] = index }
            }
            let priority = graph.int(universe["priority"]) ?? 100
            universeOutputs.append(UniverseOutput(universe: index, sacnPriority: min(200, max(0, priority))))
            let device = (graph.string(universe["lastKnownDeviceName"]) ?? "").lowercased()
            if device.contains("esp") { usesESP = true }
        }

        var positions: [String: (Double, Double)] = [:]
        for item in graph.instances(of: "LXFixtureStageItem") {
            guard let fixture = graph.object(item["fixture"]), let uuid = graph.uuidString(fixture["UUID"]) else { continue }
            if let point = ArchiveGraph.point(graph.text(item["center"])) {
                positions[uuid] = point
            }
        }
        let storage = graph.object(top["fixtureStorageStage"])
        var stored: Set<String> = []
        for item in graph.array(storage?["items"]) where graph.className(item) == "LXFixtureStageItem" {
            if let fixture = graph.object(item["fixture"]), let uuid = graph.uuidString(fixture["UUID"]) {
                stored.insert(uuid)
            }
        }

        var fixtures: [Fixture] = []
        var fixtureUUID: [String: String] = [:]
        for raw in graph.instances(of: "LXDMXFixture") {
            let profileID = graph.uuidString(raw["fixtureProfileUUID"]) ?? ""
            let type = profiles[profileID] ?? fixtureTypes.first
            guard let type, !type.modes.isEmpty else { continue }
            let modeIndex = min(max(0, graph.int(raw["personalityIndex"]) ?? 0), type.modes.count - 1)
            let mode = type.modes[modeIndex]
            let shortName = graph.string(raw["shortName"]) ?? "fixture"
            let unique = uniqueID(slug(shortName).isEmpty ? "fixture" : slug(shortName), taken: Set(fixtures.map(\.id)))
            let address = (graph.int(raw["address"]) ?? 0) + 1
            let uuid = graph.uuidString(raw["UUID"]) ?? unique
            let universe = universeOf[uuid] ?? max(1, graph.int(raw["universe"]) ?? 1)
            let point = positions[uuid]
            let house = shortName.uppercased().hasPrefix("P") && shortName.dropFirst().first?.isNumber == true
            fixtures.append(Fixture(
                id: unique,
                name: shortName,
                typeID: type.id,
                modeID: mode.id,
                universe: universe,
                address: min(512, max(1, address)),
                stageX: nil,
                stageY: nil,
                layerID: stored.contains(uuid) ? "storage" : (house ? "house" : "stage"),
                xMM: point?.0,
                yMM: point?.1,
                ignoreGrandMaster: graph.bool(raw["ignoresMasterIntensity"]) ?? false,
                inStorage: stored.contains(uuid)
            ))
            fixtureUUID[uuid] = unique
        }
        if fixtureTypes.isEmpty && fixtures.isEmpty {
            unmapped.append("no fixtures were found")
        }

        var folders: [String: String] = [:]
        if let root = graph.object(top["rootPresetGroup"]) {
            walkPresets(root, path: [], graph: graph, into: &folders)
        }
        var presets: [Preset] = []
        var presetByUUID: [String: String] = [:]
        for raw in graph.instances(of: "LXPreset") {
            let name = graph.string(raw["name"]) ?? "Preset"
            let uuid = graph.uuidString(raw["UUID"]) ?? "preset-\(presets.count + 1)"
            let id = uniqueID(uuid.lowercased(), taken: Set(presets.map(\.id)))
            var values: [String: [String: CueCell]] = [:]
            if let bytes = graph.data(raw["fpStore"]), let inner = try? PropertyListSerialization.propertyList(from: bytes, options: [], format: nil) as? [String: Any] {
                values = presetValues(inner, fixtures: fixtureUUID)
            }
            presets.append(Preset(id: id, name: name, fixtureValues: values, folder: folders[uuid]))
            presetByUUID[uuid] = id
        }

        var groups: [Group] = []
        var groupNumber = 1
        for raw in graph.instances(of: "LXCanvasItemGroup") {
            var members: [String] = []
            for item in graph.array(raw["members"]) {
                guard let fixture = graph.object(item["fixture"]),
                      let uuid = graph.uuidString(fixture["UUID"]),
                      let id = fixtureUUID[uuid] else { continue }
                if !members.contains(id) { members.append(id) }
            }
            if members.isEmpty { continue }
            let name = graph.string(raw["name"]) ?? "Plot \(groupNumber)"
            groupNumber += 1
            groups.append(Group(id: uniqueID(slug(name).isEmpty ? "plot" : slug(name), taken: Set(groups.map(\.id))), name: name, fixtureIDs: members))
        }

        var cues: [Cue] = []
        var playbacks: [Playback] = []
        var playbackForCue: [String: String] = [:]
        for raw in graph.instances(of: "LXCue") {
            let name = graph.string(raw["name"]) ?? "Cue"
            let uuid = graph.uuidString(raw["UUID"]) ?? "cue-\(cues.count + 1)"
            let id = uniqueID(uuid.lowercased(), taken: Set(cues.map(\.id)))
            let presetIDs = graph.array(raw["presets"]).compactMap { preset -> String? in
                if let uuid = graph.uuidString(preset["UUID"]), let id = presetByUUID[uuid] { return id }
                let name = graph.string(preset["name"]) ?? ""
                return presets.first { $0.name == name }?.id
            }
            let fade = graph.double(raw["fadeDuration"]) ?? graph.double(raw["fadeInDuration"]) ?? 0
            cues.append(Cue(
                id: id,
                name: name,
                fadeIn: fade,
                fadeOut: graph.double(raw["fadeOutDuration"]) ?? fade,
                presets: presetIDs
            ))
            let playbackID = "pb-\(id)"
            playbacks.append(Playback(
                id: playbackID,
                name: name,
                priority: graph.int(raw["priority"]) ?? playbacks.count + 1,
                cueIDs: [id],
                moveInBlack: false,
                activateAtStartup: graph.bool(raw["activateAtStartup"]) ?? false,
                button: .toggle
            ))
            playbackForCue[uuid] = playbackID
        }

        var cuePage: [String: Int] = [:]
        var pages: [Page] = []
        let panels = graph.array(top["livePanels"])
        var pageByUUID: [String: Int] = [:]
        var panelFrames: [String: [LiveFrame]] = [:]
        var panelPlaybacks: [String: [String]] = [:]
        for panel in panels {
            let uuid = graph.uuidString(panel["UUID"]) ?? "page-\(pages.count)"
            let frames = liveFrames(panel, graph: graph, playbackForCue: playbackForCue, cuePage: &cuePage, pageID: pages.count)
            panelFrames[uuid] = frames
            panelPlaybacks[uuid] = frames.compactMap(\.playbackID)
            pageByUUID[uuid] = pages.count
            pages.append(Page(id: pages.count, name: graph.string(panel["name"]) ?? "Page \(pages.count + 1)", playbackIDs: [], frames: [], priority: graph.int(panel["priority"]) ?? 5))
        }
        var programPages: [Int: String] = [:]
        for binding in graph.instances(of: "LXBinding") {
            guard let trigger = graph.object(binding["trigger"]), graph.className(trigger) == "LXMIDITrigger" else { continue }
            guard (graph.int(trigger["commandType"]) ?? 0) == 207 else { continue }
            guard let action = graph.object(binding["action"]) else { continue }
            let params = graph.dictionary(action["params"])
            guard graph.string(params["type"]) == "SelectLivePage" else { continue }
            let program = graph.int(trigger["programNumber"]) ?? graph.int(trigger["note"]) ?? 0
            if let pageUUID = graph.uuidString(params["livePageUUID"]) {
                programPages[program] = pageUUID
            }
        }
        if !programPages.isEmpty {
            var ordered: [Page] = []
            var used: Set<String> = []
            for program in programPages.keys.sorted() {
                guard let uuid = programPages[program], let old = pageByUUID[uuid] else { continue }
                let source = pages[old]
                ordered.append(Page(id: program, name: source.name, playbackIDs: panelPlaybacks[uuid] ?? [], frames: panelFrames[uuid] ?? [], fade: source.fade, priority: source.priority))
                used.insert(uuid)
                pageByUUID[uuid] = program
            }
            var next = (programPages.keys.max() ?? -1) + 1
            for panel in panels {
                let uuid = graph.uuidString(panel["UUID"]) ?? ""
                if used.contains(uuid) { continue }
                ordered.append(Page(id: next, name: graph.string(panel["name"]) ?? "Page", playbackIDs: panelPlaybacks[uuid] ?? [], frames: panelFrames[uuid] ?? [], priority: graph.int(panel["priority"]) ?? 5))
                pageByUUID[uuid] = next
                next += 1
            }
            pages = ordered
            cuePage = [:]
            for page in pages {
                for frame in page.frames {
                    if let playback = frame.playbackID { cuePage[playback] = page.id }
                }
            }
        } else {
            pages = pages.enumerated().map { index, page in
                let uuid = panels.indices.contains(index) ? (graph.uuidString(panels[index]["UUID"]) ?? "") : ""
                return Page(id: page.id, name: page.name, playbackIDs: panelPlaybacks[uuid] ?? [], frames: panelFrames[uuid] ?? [])
            }
        }

        for item in graph.instances(of: "LXCpanCuelist") {
            let name = graph.string(item["name"]) ?? "Cue list"
            var ids: [String] = []
            collectCues(graph.object(item["rootCueGroup"]), graph: graph, into: &ids, playbackForCue: playbackForCue)
            if ids.isEmpty { continue }
            let id = uniqueID("list-\(slug(name))", taken: Set(playbacks.map(\.id)))
            playbacks.append(Playback(id: id, name: name, priority: 1, cueIDs: ids, moveInBlack: false))
        }

        applyLiveStacking(&playbacks, pages: pages)
        var midi: [MIDIBinding] = []
        var hotkeys: [HotkeyBinding] = []
        for raw in graph.instances(of: "LXBinding") {
            guard let action = graph.object(raw["action"]) else { continue }
            let params = graph.dictionary(action["params"])
            let kind = graph.string(params["type"]) ?? ""
            let cueUUID = graph.uuidString(params["cueUUID"]) ?? ""
            let playbackID = playbackForCue[cueUUID]
            let behavior = graph.int(params["activationBehavior"]) ?? 1
            let verb = midiVerb(kind: kind, behavior: behavior)
            if let trigger = graph.object(raw["trigger"]), graph.className(trigger) == "LXMIDITrigger" {
                let channel = min(16, max(1, (graph.int(trigger["channel"]) ?? 0) + 1))
                let command = graph.int(trigger["commandType"]) ?? 159
                let page = playbackID.flatMap { cuePage[$0] }
                if command == 207 {
                    let program = graph.int(trigger["programNumber"]) ?? 0
                    if let pageUUID = graph.uuidString(params["livePageUUID"]), let livePage = pageByUUID[pageUUID] {
                        midi.append(MIDIBinding(channel: channel, note: program, action: .page, livePage: livePage))
                    }
                } else if command == 191 {
                    let controller = graph.int(trigger["controllerNumber"]) ?? 0
                    let value = graph.int(trigger["controllerValue"]) ?? 0
                    let list = playbacks.first { $0.id.hasPrefix("list-") }?.id
                    midi.append(MIDIBinding(channel: channel, note: value, action: transportVerb(kind), playbackID: list, controller: controller, controllerValue: value))
                } else {
                    let note = min(127, max(0, graph.int(trigger["note"]) ?? 0))
                    midi.append(MIDIBinding(channel: channel, note: note, action: verb, playbackID: playbackID, livePage: page))
                }
            } else if let trigger = graph.object(raw["trigger"]), graph.className(trigger) == "LXKeyTrigger", let playbackID {
                let shortcut = graph.object(trigger["shortcut"]) ?? trigger
                let key = (graph.string(shortcut["charactersIgnoringModifiers"]) ?? graph.string(shortcut["characters"]) ?? "").lowercased()
                guard key.count == 1 || key == " " else { continue }
                let letter = key == " " ? "space" : key
                hotkeys.append(HotkeyBinding(
                    id: "lk-\(playbackID)-\(letter)",
                    chord: HotkeyChord(key: letter),
                    mode: behavior == 0 ? .hold : .toggle,
                    action: behavior == 0 ? .flash : .toggle,
                    playbackID: playbackID,
                    livePage: cuePage[playbackID]
                ))
            }
        }

        let show = Show(
            name: (name?.isEmpty == false ? name! : "Imported Lightkey show"),
            fixtureTypes: fixtureTypes.isEmpty ? [FixtureType(id: "dimmer", name: "Dimmer", modes: [FixtureMode(id: "default", name: "Default", channels: [ChannelDef(attribute: "dimmer", kind: .intensity)])])] : fixtureTypes,
            fixtures: fixtures,
            groups: groups,
            presets: presets,
            cues: cues.isEmpty ? [Cue(id: "empty", name: "Empty")] : cues,
            playbacks: playbacks.isEmpty ? [Playback(id: "empty", priority: 1, cueIDs: cues.isEmpty ? ["empty"] : [cues[0].id], moveInBlack: false)] : playbacks,
            pages: pages.isEmpty ? [Page(id: 1, name: "Live", playbackIDs: playbacks.map(\.id))] : pages,
            midi: midi,
            scene: plotScene(graph: graph, top: top),
            hotkeys: hotkeys,
            universeOutputs: universeOutputs
        )
        return Assembled(show: show, usesESP: usesESP)
    }

    private static func walkPresets(_ node: [String: Any], path: [String], graph: ArchiveGraph, into folders: inout [String: String]) {
        let className = graph.className(node) ?? ""
        let name = graph.string(node["name"]) ?? ""
        if className == "LXPreset", let uuid = graph.uuidString(node["UUID"]) {
            folders[uuid] = path.joined(separator: " / ")
        }
        let next = (className == "LXRootPresetGroup" || className == "LXPreset") ? path : path + (name.isEmpty ? [] : [name])
        for child in graph.array(node["childNodes"]) {
            walkPresets(child, path: next, graph: graph, into: &folders)
        }
    }

    private static func liveFrames(_ panel: [String: Any], graph: ArchiveGraph, playbackForCue: [String: String], cuePage: inout [String: Int], pageID: Int) -> [LiveFrame] {
        let items = graph.array(panel["items"])
        var frames: [(x: Double, y: Double, w: Double, h: Double, name: String, priority: Int)] = []
        for item in items where graph.className(item) == "LXCpanFrame" {
            let rect = ArchiveGraph.rect(graph.text(item["rect"])) ?? (0, 0, 200, 80)
            frames.append((rect.0, rect.1, rect.2, rect.3, graph.string(item["name"]) ?? "Frame", graph.int(item["priority"]) ?? 5))
        }
        var result: [LiveFrame] = []
        for item in items where graph.className(item) == "LXCpanButton" {
            let rect = ArchiveGraph.rect(graph.text(item["rect"])) ?? (0, 0, 120, 36)
            let cue = graph.object(item["cue"])
            let cueUUID = graph.uuidString(cue?["UUID"]) ?? ""
            let playback = playbackForCue[cueUUID]
            let title = graph.string(cue?["name"]) ?? "Button"
            let section = frames.first { rect.0 >= $0.x && rect.1 >= $0.y && rect.0 <= $0.x + $0.w && rect.1 <= $0.y + $0.h }?.name
            let behavior = graph.int(item["behavior"]) ?? 0
            if let playback { cuePage[playback] = pageID }
            result.append(LiveFrame(
                id: "btn-\(cueUUID.isEmpty ? "\(result.count)" : cueUUID.lowercased())",
                title: title,
                kind: behavior == 1 ? "flash" : "button",
                playbackID: playback,
                x: rect.0,
                y: rect.1,
                width: rect.2,
                height: rect.3,
                color: buttonTint(section: section, title: title),
                section: section,
                priority: graph.int(item["priority"]) ?? 5
            ))
        }
        for item in items where graph.className(item) == "LXTextCanvasItem" {
            let rect = ArchiveGraph.rect(graph.text(item["rect"])) ?? (0, 0, 160, 24)
            result.append(LiveFrame(
                id: "label-\(result.count)",
                title: graph.string(item["string"]) ?? graph.string(item["text"]) ?? "",
                kind: "label",
                x: rect.0,
                y: rect.1,
                width: rect.2,
                height: rect.3,
                color: "00000000"
            ))
        }
        for frame in frames {
            result.append(LiveFrame(
                id: "frame-\(slug(frame.name))-\(Int(frame.x))-\(Int(frame.y))",
                title: frame.name,
                kind: "frame",
                x: frame.x,
                y: frame.y,
                width: frame.w,
                height: frame.h,
                color: "1c2744",
                section: frame.name,
                priority: frame.priority
            ))
        }
        return result
    }

    private static func applyLiveStacking(_ playbacks: inout [Playback], pages: [Page]) {
        for page in pages {
            let boxes = page.frames.filter { $0.kind == "frame" }
            for button in page.frames where button.kind == "button" || button.kind == "flash" {
                guard let playbackID = button.playbackID, let index = playbacks.firstIndex(where: { $0.id == playbackID }) else { continue }
                let framePriority = boxes.first { $0.title == button.section }?.priority ?? 5
                playbacks[index].priority = LiveBoardMath.rank(page: page.priority, frame: framePriority, button: button.priority)
                if button.kind == "flash" { playbacks[index].button = .flash }
            }
        }
    }

    private static func plotScene(graph: ArchiveGraph, top: [String: Any]) -> StageScene? {
        var marks: [PlotArtwork] = []
        for stage in graph.array(top["stages"]) {
            for item in graph.array(stage["items"]) {
                let className = graph.className(item) ?? ""
                let kind: String
                if className.contains("Oval") { kind = "oval" }
                else if className.contains("Spline") || className.contains("Line") { kind = "line" }
                else if className.contains("Text") { kind = "text" }
                else if className.contains("Image") { kind = "image" }
                else if className.contains("Rect") { kind = "rect" }
                else { continue }
                let center = ArchiveGraph.point(graph.text(item["center"])) ?? (0, 0)
                let size = ArchiveGraph.point(graph.text(item["unrotatedSize"])) ?? (20, 20)
                marks.append(PlotArtwork(
                    id: "mark-\(marks.count)",
                    kind: kind,
                    x: center.0,
                    y: center.1,
                    width: size.0,
                    height: size.1,
                    title: graph.string(item["artworkIdentifier"]) ?? graph.string(item["string"]) ?? graph.string(item["text"])
                ))
            }
        }
        return marks.isEmpty ? nil : StageScene(artwork: marks)
    }

    private static func collectCues(_ node: [String: Any]?, graph: ArchiveGraph, into ids: inout [String], playbackForCue: [String: String]) {
        guard let node else { return }
        if graph.className(node) == "LXCueNode", let cue = graph.object(node["cue"]), let uuid = graph.uuidString(cue["UUID"]), let playback = playbackForCue[uuid] {
            let cueID = String(playback.dropFirst(3))
            if !ids.contains(cueID) { ids.append(cueID) }
        }
        for child in graph.array(node["childNodes"]) {
            collectCues(child, graph: graph, into: &ids, playbackForCue: playbackForCue)
        }
    }

    private static func midiVerb(kind: String, behavior: Int) -> MIDIAction {
        if kind == "FlashCue" || behavior == 0 { return .flash }
        if behavior == 2 { return .toggle }
        return .toggle
    }

    private static func transportVerb(_ kind: String) -> MIDIAction {
        switch kind {
        case "NextCue": return .go
        case "PreviousCue": return .back
        case "DeactivateAllCues": return .release
        case "StartStopCuelist", "PauseResumeCuelist": return .toggle
        default: return .go
        }
    }

    private static func buttonTint(section: String?, title: String) -> String {
        let name = title.lowercased()
        if name.contains("blackout") { return "222222" }
        if name.contains("preach") { return "d6b23a" }
        if name.contains("haze") { return "6a6a6a" }
        if name.contains("confetti") { return "c45cff" }
        let palette = ["2f7d4a", "c4a03a", "1f6f8a", "8d3d3d", "3d4f96", "6b4a8a", "c45a2a", "3f8f78"]
        let basis = (section ?? title).unicodeScalars.reduce(0) { $0 + Int($1.value) } + title.count
        return palette[abs(basis) % palette.count]
    }

    private static func presetValues(_ inner: [String: Any], fixtures: [String: String]) -> [String: [String: CueCell]] {
        var values: [String: [String: CueCell]] = [:]
        let containers = (inner["umbrellaContainers"] as? [String: Any]) ?? (inner["containers"] as? [String: Any]) ?? [:]
        for (uuid, raw) in containers {
            guard let body = raw as? [String: Any], let fixtureID = fixtures[uuid] else { continue }
            let segments = (body["segmentContainers"] as? [[String: Any]])
                ?? ((body["subcontainers"] as? [[String: Any]])?.compactMap { $0["content"] as? [String: Any] })
                ?? []
            guard let segment = segments.first else { continue }
            var cells: [String: CueCell] = [:]
            if let intensity = segment["intensity"] as? Double {
                cells["dimmer"] = CueCell(value: intensity)
            }
            if let color = (segment["color"] as? [Any])?.first {
                let packed = (color as? NSNumber)?.int64Value ?? Int64((color as? Int) ?? 0)
                cells["red"] = CueCell(value: Double((packed >> 32) & 0xffff) / 65535)
                cells["green"] = CueCell(value: Double((packed >> 16) & 0xffff) / 65535)
                cells["blue"] = CueCell(value: Double(packed & 0xffff) / 65535)
            }
            values[fixtureID] = cells
        }
        return values
    }

    private static func profileWheels(_ personalities: [[String: Any]], graph: ArchiveGraph) -> [FixtureWheel] {
        var wheels: [FixtureWheel] = []
        for personality in personalities {
            for cap in graph.array(personality["capabilities"]) {
                let className = graph.className(cap) ?? ""
                if className.contains("Gobo") && !className.contains("Rotation"), !wheels.contains(where: { $0.name == "Gobo" }) {
                    let slots = wheelSlots(cap, graph: graph)
                    if !slots.isEmpty { wheels.append(FixtureWheel(name: "Gobo", slots: slots)) }
                }
                if className.contains("ColorWheel"), !wheels.contains(where: { $0.name == "Color" }) {
                    let slots = wheelSlots(cap, graph: graph)
                    if !slots.isEmpty { wheels.append(FixtureWheel(name: "Color", slots: slots)) }
                }
            }
        }
        return wheels
    }

    private static func wheelSlots(_ cap: [String: Any], graph: ArchiveGraph) -> [WheelSlot] {
        var slots: [WheelSlot] = []
        for setting in graph.array(cap["settings"]) {
            let params = graph.dictionary(setting["params"])
            if let identifier = graph.string(params["goboIdentifier"]) {
                let raw = identifier.split(separator: ".").last.map(String.init) ?? identifier
                slots.append(WheelSlot(name: raw.replacingOccurrences(of: "_", with: " ")))
                continue
            }
            let color = (params["color"] as? [String: Any]) ?? graph.object(params["color"])
            if let color, let bytes = (color["Cmps"] as? Data) ?? graph.data(color["Cmps"]), bytes.count >= 3 {
                let hex = String(format: "%02x%02x%02x", bytes[0], bytes[1], bytes[2])
                slots.append(WheelSlot(name: hex, color: hex))
            }
        }
        return slots
    }

    private static func componentLabel(_ cap: [String: Any], graph: ArchiveGraph) -> String? {
        for setting in graph.array(cap["settings"]) {
            let params = graph.dictionary(setting["params"])
            if let name = graph.string(params["componentName"]) ?? graph.string(params["name"]) { return name }
        }
        return nil
    }

    private static func mapCapability(className: String, name: String) -> (attribute: String, kind: AttributeKind, fadeable: Bool) {
        let lower = name.lowercased()
        if className.contains("Intensity") { return ("dimmer", .intensity, true) }
        if className.contains("ColorComponent") {
            if lower.contains("red") { return ("red", .color, true) }
            if lower.contains("green") { return ("green", .color, true) }
            if lower.contains("blue") { return ("blue", .color, true) }
            if lower.contains("white") || lower.contains("amber") { return ("white", .color, true) }
            return ("color", .color, true)
        }
        if className.contains("Color") { return ("color", .color, true) }
        if className.contains("PanTiltSpeed") { return ("speed", .beam, true) }
        if className.contains("Pan") && !className.contains("Tilt") { return ("pan", .position, true) }
        if className.contains("Tilt") { return ("tilt", .position, true) }
        if className.contains("Zoom") { return ("zoom", .beam, true) }
        if className.contains("Focus") { return ("focus", .beam, true) }
        if className.contains("Shutter") { return ("shutter", .beam, false) }
        if className.contains("Gobo") { return ("gobo", .gobo, false) }
        if className.contains("Prism") { return ("prism", .beam, false) }
        return (slug(name).isEmpty ? "control" : slug(name), .control, false)
    }

    private static func uniqueID(_ base: String, taken: Set<String>) -> String {
        if !taken.contains(base) { return base }
        var number = 2
        while taken.contains("\(base)-\(number)") { number += 1 }
        return "\(base)-\(number)"
    }
}

struct ArchiveGraph {
    var objects: [Any]

    func object(at index: Int) -> Any? {
        guard objects.indices.contains(index) else { return nil }
        return objects[index]
    }

    func object(_ value: Any?) -> [String: Any]? {
        guard let index = uid(value), let object = dictionaryValue(object(at: index)) else { return nil }
        return object
    }

    func className(_ value: Any?) -> String? {
        guard let object = dictionaryValue(value) ?? object(value) else { return nil }
        guard let classObject = self.object(object["$class"]) else { return nil }
        return classObject["$classname"] as? String
    }

    func instances(of name: String) -> [[String: Any]] {
        objects.compactMap { value in
            guard let object = dictionaryValue(value), className(object) == name else { return nil }
            return object
        }
    }

    func string(_ value: Any?) -> String? {
        if let text = value as? String, text != "$null" { return text }
        if let index = uid(value), let text = object(at: index) as? String, text != "$null" { return text }
        let record = object(value) ?? dictionaryValue(value)
        if let text = record?["NS.string"] as? String, text != "$null" { return text }
        if let text = record?["NS.uuidstring"] as? String { return text }
        if let nested = record?["NS.string"], let index = uid(nested), let text = object(at: index) as? String, text != "$null" {
            return text
        }
        return nil
    }

    func uuidString(_ value: Any?) -> String? {
        if let dict = dictionaryValue(value), let bytes = dict["NS.uuidbytes"] as? Data {
            return bytes.map { String(format: "%02x", $0) }.joined()
        }
        if let text = string(value), text.count >= 32 { return text }
        if let object = object(value), let bytes = object["NS.uuidbytes"] as? Data {
            return bytes.map { String(format: "%02x", $0) }.joined()
        }
        return nil
    }

    func int(_ value: Any?) -> Int? {
        if let value = value as? Int { return value }
        if let value = value as? Double { return Int(value) }
        if let value = value as? NSNumber { return value.intValue }
        return nil
    }

    func double(_ value: Any?) -> Double? {
        if let value = value as? Double { return value }
        if let value = value as? Int { return Double(value) }
        if let value = value as? NSNumber { return value.doubleValue }
        return nil
    }

    func bool(_ value: Any?) -> Bool? {
        if let value = value as? Bool { return value }
        if let value = value as? NSNumber { return value.boolValue }
        return nil
    }

    func array(_ value: Any?) -> [[String: Any]] {
        let object = object(value) ?? dictionaryValue(value)
        let list = (object?["NS.objects"] as? [Any]) ?? []
        return list.compactMap { self.object($0) }
    }

    func dictionary(_ value: Any?) -> [String: Any] {
        guard let object = object(value) else { return [:] }
        let keys = object["NS.keys"] as? [Any] ?? []
        let values = object["NS.objects"] as? [Any] ?? []
        var result: [String: Any] = [:]
        for (key, value) in zip(keys, values) {
            let name = string(key) ?? ""
            if let nested = self.object(value) {
                result[name] = nested
            } else {
                result[name] = value
            }
        }
        return result
    }

    func data(_ value: Any?) -> Data? {
        if let data = value as? Data { return data }
        if let index = uid(value), let data = object(at: index) as? Data { return data }
        return nil
    }

    func text(_ value: Any?) -> String? {
        if let direct = string(value), direct.contains("{") || direct.contains(",") { return direct }
        if let direct = string(value), !direct.isEmpty, object(value) == nil { return direct }
        guard let object = object(value) else { return string(value) }
        for key in ["NS.rectval", "NS.pointval", "NS.sizeval", "NS.string"] {
            if let nested = string(object[key]) { return nested }
        }
        return string(value)
    }

    static func point(_ text: String?) -> (Double, Double)? {
        let values = numbers(text)
        guard values.count >= 2 else { return nil }
        return (values[0], values[1])
    }

    static func rect(_ text: String?) -> (Double, Double, Double, Double)? {
        let values = numbers(text)
        guard values.count >= 4 else { return nil }
        return (values[0], values[1], values[2], values[3])
    }

    private static func numbers(_ text: String?) -> [Double] {
        guard let text else { return [] }
        var values: [Double] = []
        var current = ""
        for character in text {
            if character.isNumber || character == "." || character == "-" || character == "+" {
                current.append(character)
            } else if !current.isEmpty {
                if let value = Double(current) { values.append(value) }
                current = ""
            }
        }
        if let value = Double(current) { values.append(value) }
        return values
    }

    /// Property lists on Linux decode dictionaries as `[AnyHashable: Any]`, which does not cast to `[String: Any]`.
    func dictionaryValue(_ value: Any?) -> [String: Any]? {
        if let dict = value as? [String: Any] { return dict }
        guard let dict = value as? [AnyHashable: Any] else { return nil }
        var result: [String: Any] = [:]
        result.reserveCapacity(dict.count)
        for (key, item) in dict {
            guard let key = key as? String ?? (key.base as? String) else { continue }
            result[key] = item
        }
        return result
    }

    func uid(_ value: Any?) -> Int? {
        if let dict = dictionaryValue(value) {
            if let number = dict["CF$UID"] as? Int { return number }
            if let number = dict["CF$UID"] as? NSNumber { return number.intValue }
        }
        if let dict = value as? NSDictionary {
            if let number = dict["CF$UID"] as? Int { return number }
            if let number = dict["CF$UID"] as? NSNumber { return number.intValue }
        }
        if let number = keyedArchiverUID(value) { return number }
        if let object = value as? NSObject {
            let text = object.description
            if text.contains("CFKeyedArchiverUID"), let marker = text.range(of: "value = ") {
                let digits = text[marker.upperBound...].prefix { $0.isNumber }
                return Int(digits)
            }
            // Linux Foundation decodes CF$UID as _NSKeyedArchiverUID and omits the number from description.
            let typeName = NSStringFromClass(type(of: object))
            if typeName.contains("KeyedArchiverUID") {
                for child in Mirror(reflecting: object).children where child.label == "value" {
                    if let number = child.value as? UInt32 { return Int(number) }
                    if let number = child.value as? Int { return number }
                    if let number = child.value as? UInt { return Int(number) }
                    if let number = child.value as? NSNumber { return number.intValue }
                }
            }
        }
        return nil
    }

    /// Linux Foundation decodes archive UIDs as `_NSKeyedArchiverUID` and does not print the number.
    private func keyedArchiverUID(_ value: Any?) -> Int? {
        guard let value else { return nil }
        let mirror = Mirror(reflecting: value)
        let typeName = String(describing: mirror.subjectType)
        guard typeName.contains("KeyedArchiverUID") else { return nil }
        for child in mirror.children where child.label == "value" {
            if let number = child.value as? Int { return number }
            if let number = child.value as? UInt { return Int(number) }
            if let number = child.value as? UInt32 { return Int(number) }
            if let number = child.value as? Int32 { return Int(number) }
            if let number = child.value as? NSNumber { return number.intValue }
        }
        return nil
    }
}
