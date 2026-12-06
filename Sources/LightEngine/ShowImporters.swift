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

/// Per fixture: its id here, its mode's feature map, and the profile's pan and tilt range in degrees.
struct LightkeyFixtureInfo {
    var id: String
    var map: LightkeyModeMap
    var panRange: Double
    var tiltRange: Double
}

/// Reads a user's own .lightkeyproj (an NSKeyedArchiver binary plist). Field names follow the MIT-licensed
/// unofficial map at https://github.com/jimhoggey/Lightkey-Skill and the user's own project. No Lightkey code or assets are used.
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
        var notes: [String] = []
        var stats = LightkeyImportStats()
        var profiles: [String: FixtureType] = [:]
        var modeMaps: [String: [LightkeyModeMap]] = [:]
        var ranges: [String: (pan: Double, tilt: Double)] = [:]
        for profile in graph.instances(of: "LXFixtureProfile") {
            let name = graph.string(profile["name"]) ?? "Fixture"
            let manufacturer = graph.string(profile["manufacturer"])
            let personalities = graph.array(profile["personalities"])
            var modes: [FixtureMode] = []
            var maps: [LightkeyModeMap] = []
            for (modeIndex, personality) in personalities.enumerated() {
                let footprint = graph.int(personality["footprint"]).map { min(512, max(0, $0)) }
                let modeName = graph.string(personality["customName"])
                    ?? graph.string(personality["name"])
                    ?? (footprint.map { "Mode \(modeIndex + 1) (\($0) ch)" } ?? "Mode \(modeIndex + 1)")
                let caps = graph.array(personality["capabilities"])
                var channels: [ChannelDef] = []
                var map = LightkeyModeMap()
                var usedAttributes: Set<String> = []
                var goboWheels = 0
                var colorWheels = 0
                let sorted = caps.enumerated().map { offset, cap in
                    (channel: min(511, max(0, graph.int(cap["channel"]) ?? offset)), cap: cap)
                }.sorted { $0.channel < $1.channel }
                var expected = 0
                for (channelNumber, cap) in sorted {
                    // A second capability on a channel already placed (a conditional range) adds no channel.
                    if channelNumber < expected { continue }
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
                        attribute = "\(attribute)-\(channelNumber + 1)"
                        usedAttributes.insert(attribute)
                    }
                    let settings = lightkeySettings(cap, graph: graph)
                    channels.append(ChannelDef(
                        attribute: attribute,
                        kind: mapped.kind,
                        fadeable: mapped.fadeable,
                        sourceName: label,
                        capabilities: capabilityRanges(settings, className: className)
                    ))
                    map.channels[channelNumber] = attribute
                    map.settings[attribute] = settings
                    let beams = beamIndexes(cap["beamIndexes"], graph: graph)
                    if beams.count == 1, let beam = beams.first {
                        map.beams[beam, default: [:]][mapped.attribute] = attribute
                    } else {
                        if beams.count > 1 { map.multiRangeBeams += 1 }
                        var feature = mapped.attribute
                        if className == "LXGoboCapability" { feature = "gobo\(goboWheels)"; goboWheels += 1 }
                        if className == "LXColorWheelCapability" { feature = "colorwheel\(colorWheels)"; colorWheels += 1 }
                        if map.global[feature] == nil { map.global[feature] = attribute }
                    }
                    if className == "LXZoomCapability",
                       let params = settings.first?.params,
                       let low = (params["minAngle"] as? NSNumber)?.doubleValue,
                       let high = (params["maxAngle"] as? NSNumber)?.doubleValue {
                        map.zoomAngles = (low, high)
                    }
                    expected = channelNumber + 1
                }
                if let footprint {
                    // 16-bit channels take two DMX slots.
                    while channels.reduce(0, { $0 + ($1.resolution == .bit16 ? 2 : 1) }) < footprint {
                        channels.append(ChannelDef(attribute: "", kind: .other, fadeable: false, gap: true))
                    }
                }
                modes.append(FixtureMode(id: "mode-\(modeIndex)", name: modeName, channels: channels))
                maps.append(map)
            }
            if modes.isEmpty {
                modes = [FixtureMode(id: "default", name: "Default", channels: [
                    ChannelDef(attribute: "dimmer", kind: .intensity, sourceName: "Dimmer"),
                ])]
                var map = LightkeyModeMap()
                map.global["dimmer"] = "dimmer"
                maps = [map]
                unmapped.append("profile \(name) had no personalities; a dimmer was assumed")
            }
            let uuid = graph.uuidString(profile["UUID"]) ?? slug(name)
            var typeID = slug(name).isEmpty ? uuid.lowercased() : slug(name)
            if profiles.values.contains(where: { $0.id == typeID }) { typeID = uniqueID(typeID, taken: Set(profiles.values.map(\.id))) }
            let type = FixtureType(
                id: typeID,
                name: name,
                manufacturer: manufacturer,
                modes: modes,
                model: name,
                wheels: profileWheels(personalities, graph: graph),
                physical: lightkeyPhysical(profile, graph: graph)
            )
            profiles[uuid] = type
            modeMaps[uuid] = maps
            let pan = graph.double(profile["panRange"]) ?? 0
            let tilt = graph.double(profile["tiltRange"]) ?? 0
            ranges[uuid] = (pan > 0 ? pan : 540, tilt > 0 ? tilt : 270)
        }

        _ = library
        let assembled = try assemble(graph: graph, top: top, profiles: profiles, modeMaps: modeMaps, ranges: ranges, stats: &stats, unmapped: &unmapped, name: name)
        let show = assembled.show
        notes.append(contentsOf: summary(show: show, assembled: assembled, stats: stats))
        if assembled.usesESP {
            notes.append("This show was saved for ENTTEC ESP Net. Switch the Storm to Art-Net or sACN in its web page before sending DMX. The project file has no IP address.")
        }
        return (show, ImportReport(notes: notes, unmapped: Array(Set(unmapped)).sorted()))
    }

    /// Imported / approximated / skipped lines for the import window.
    private static func summary(show: Show, assembled: Assembled, stats: LightkeyImportStats) -> [String] {
        let stored = show.fixtures.filter(\.inStorage).count
        let buttons = show.pages.reduce(0) { $0 + $1.frames.filter { $0.kind == "button" || $0.kind == "flash" }.count }
        let faders = show.pages.reduce(0) { $0 + $1.frames.filter { $0.kind == "fader" }.count }
        let universes = max(show.universeOutputs.count, Set(show.fixtures.map(\.universe)).count)
        var imported = "Imported: \(show.fixtures.count) fixtures (\(show.fixtureTypes.count) profiles, \(universes) universes"
        imported += stored > 0 ? ", \(stored) in storage)" : ")"
        imported += ", \(assembled.libraryPresets) presets, \(assembled.lightkeyCues) cues, \(assembled.cueLists) cue lists, \(show.sequences.count) sequences, \(show.groups.count) groups"
        imported += ", \(show.pages.count) live pages with \(buttons) buttons and \(faders) faders, \(show.midi.count) MIDI triggers, \(show.hotkeys.count) keyboard shortcuts."
        var approx: [String] = []
        if stats.positionsApproximated > 0 { approx.append("pan/tilt in \(stats.positionsApproximated) preset values (angles turned into fader levels from each profile's pan and tilt range)") }
        if stats.effectsMapped > 0 { approx.append("\(stats.effectsMapped) effects (each became the closest built-in effect)") }
        if stats.strobesApproximated > 0 { approx.append("\(stats.strobesApproximated) strobe settings") }
        if stats.colorWheelsMatched > 0 { approx.append("\(stats.colorWheelsMatched) colour-wheel picks (closest slot)") }
        if stats.cuesWithSequence > 0 { approx.append("\(stats.cuesWithSequence) cues that run a sequence (they start on its first step)") }
        if assembled.multiRangeBeams > 0 { approx.append("\(assembled.multiRangeBeams) pixel channels that span several beams (mapped fixture-wide)") }
        var skipped: [String] = []
        if stats.effectsSkipped > 0 { skipped.append("\(stats.effectsSkipped) effects with no close match") }
        if assembled.movementPaths > 0 { skipped.append("\(assembled.movementPaths) movement path shapes") }
        if stats.extraSegmentsSkipped > 0 { skipped.append("\(stats.extraSegmentsSkipped) pixel segments with no matching beam") }
        let features = stats.skippedFeatures.sorted { $0.value > $1.value }.prefix(6).map { "\($0.key) ×\($0.value)" }
        if !features.isEmpty { skipped.append("preset values for \(features.joined(separator: ", "))") }
        if assembled.inactiveTriggers > 0 { skipped.append("\(assembled.inactiveTriggers) triggers with no cue or page here") }
        var lines = [imported]
        lines.append(approx.isEmpty ? "Approximated: nothing." : "Approximated: " + approx.joined(separator: "; ") + ".")
        lines.append(skipped.isEmpty ? "Skipped: nothing." : "Skipped: " + skipped.joined(separator: "; ") + ".")
        return lines
    }

    private struct Assembled {
        var show: Show
        var usesESP: Bool
        var libraryPresets = 0
        var lightkeyCues = 0
        var cueLists = 0
        var movementPaths = 0
        var multiRangeBeams = 0
        var inactiveTriggers = 0
    }

    private static func assemble(graph: ArchiveGraph, top: [String: Any], profiles: [String: FixtureType], modeMaps: [String: [LightkeyModeMap]], ranges: [String: (pan: Double, tilt: Double)], stats: inout LightkeyImportStats, unmapped: inout [String], name: String?) throws -> Assembled {
        let fixtureTypes = profiles.values.sorted { $0.id < $1.id }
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
        var fixtureInfo: [String: LightkeyFixtureInfo] = [:]
        for raw in graph.instances(of: "LXDMXFixture") {
            let profileID = graph.uuidString(raw["fixtureProfileUUID"]) ?? ""
            let type = profiles[profileID] ?? fixtureTypes.first
            guard let type, !type.modes.isEmpty else { continue }
            let modeIndex = min(max(0, graph.int(raw["personalityIndex"]) ?? 0), type.modes.count - 1)
            let mode = type.modes[modeIndex]
            let shortName = graph.string(raw["shortName"]) ?? "fixture"
            let unique = uniqueID(slug(shortName).isEmpty ? "fixture" : slug(shortName), taken: Set(fixtures.map(\.id)))
            let address = min(512, max(0, graph.int(raw["address"]) ?? 0)) + 1
            let uuid = graph.uuidString(raw["UUID"]) ?? unique
            let universe = universeOf[uuid] ?? min(63999, max(1, graph.int(raw["universe"]) ?? 1))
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
            let maps = modeMaps[profileID] ?? []
            let range = ranges[profileID] ?? (540, 270)
            fixtureInfo[LightkeyValues.uuidKey(uuid)] = LightkeyFixtureInfo(id: unique, map: maps.indices.contains(modeIndex) ? maps[modeIndex] : LightkeyModeMap(), panRange: range.pan, tiltRange: range.tilt)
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
            var effects: [CueEffect] = []
            if let bytes = graph.data(raw["fpStore"]),
               let plist = try? PropertyListSerialization.propertyList(from: bytes, options: [], format: nil),
               let inner = graph.dictionaryValue(plist) {
                values = presetValues(inner, fixtures: fixtureInfo, stats: &stats)
                effects = presetEffects(inner, presetID: id, fixtures: fixtureInfo, stats: &stats)
            }
            presets.append(Preset(id: id, name: name, fixtureValues: values, effects: effects, folder: folders[uuid]))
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
        var sequences: [Sequence] = []
        var sequenceByUUID: [String: Sequence] = [:]
        for raw in graph.instances(of: "LXSequence") {
            let name = graph.string(raw["name"]) ?? "Sequence"
            let uuid = graph.uuidString(raw["UUID"]) ?? "seq-\(sequences.count + 1)"
            let hold = max(0, graph.double(raw["holdDuration"]) ?? 1)
            let fade = max(0, graph.double(raw["crossfadeDuration"]) ?? 0)
            let steps = graph.array(raw["childNodes"]).compactMap { node -> SequenceStep? in
                guard let presetUUID = graph.uuidString(node["UUID"]), let presetID = presetByUUID[presetUUID] else { return nil }
                return SequenceStep(presetID: presetID, hold: hold, fade: fade)
            }
            guard !steps.isEmpty else { continue }
            let repeatCount = graph.int(raw["repeatCount"]).map { max(0, $0) }
            let sequence = Sequence(
                id: uniqueID("seq-\(uuid.lowercased())", taken: Set(sequences.map(\.id))),
                name: name,
                steps: steps,
                timing: .seconds,
                repeatCount: repeatCount,
                freezeOnCompletion: graph.bool(raw["freezesAtEnd"]) ?? false,
                speedRate: max(0.01, graph.double(raw["speed"]) ?? 1)
            )
            sequences.append(sequence)
            sequenceByUUID[uuid] = sequence
        }

        for raw in graph.instances(of: "LXCue") {
            let name = graph.string(raw["name"]) ?? "Cue"
            let uuid = graph.uuidString(raw["UUID"]) ?? "cue-\(cues.count + 1)"
            let id = uniqueID(uuid.lowercased(), taken: Set(cues.map(\.id)))
            let presetIDs = graph.array(raw["presets"]).compactMap { preset -> String? in
                if let uuid = graph.uuidString(preset["UUID"]), let id = presetByUUID[uuid] { return id }
                if graph.className(preset) == "LXSequence" {
                    guard let uuid = graph.uuidString(preset["UUID"]), let sequence = sequenceByUUID[uuid] else { return nil }
                    stats.cuesWithSequence += 1
                    return sequence.steps.first?.presetID
                }
                let name = graph.string(preset["name"]) ?? ""
                return presets.first { $0.name == name }?.id
            }
            let fade = max(0, graph.double(raw["fadeDuration"]) ?? graph.double(raw["fadeInDuration"]) ?? 0)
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
        var inactiveTriggers = 0
        for raw in graph.instances(of: "LXBinding") {
            guard let action = graph.object(raw["action"]) else { inactiveTriggers += 1; continue }
            let params = graph.dictionary(action["params"])
            let kind = graph.string(params["type"]) ?? ""
            let cueUUID = graph.uuidString(params["cueUUID"]) ?? ""
            let playbackID = playbackForCue[cueUUID]
            let behavior = graph.int(params["activationBehavior"]) ?? 1
            let verb = midiVerb(kind: kind, behavior: behavior)
            if let trigger = graph.object(raw["trigger"]), graph.className(trigger) == "LXMIDITrigger" {
                let channel = min(15, max(0, graph.int(trigger["channel"]) ?? 0)) + 1
                let command = graph.int(trigger["commandType"]) ?? 159
                let page = playbackID.flatMap { cuePage[$0] }
                if command == 207 {
                    let program = graph.int(trigger["programNumber"]) ?? 0
                    if let pageUUID = graph.uuidString(params["livePageUUID"]), let livePage = pageByUUID[pageUUID] {
                        midi.append(MIDIBinding(channel: channel, note: min(127, max(0, program)), action: .page, livePage: livePage))
                    } else {
                        inactiveTriggers += 1
                    }
                } else if command == 191 {
                    let controller = graph.int(trigger["controllerNumber"]) ?? 0
                    let value = graph.int(trigger["controllerValue"]) ?? 0
                    let list = playbacks.first { $0.id.hasPrefix("list-") }?.id
                    midi.append(MIDIBinding(channel: channel, note: value, action: transportVerb(kind), playbackID: list, controller: controller, controllerValue: value))
                } else {
                    let note = min(127, max(0, graph.int(trigger["note"]) ?? 0))
                    if playbackID == nil && (kind.isEmpty || kind.hasSuffix("Cue") && !cueUUID.isEmpty || kind == "ToggleCue") {
                        inactiveTriggers += 1
                        continue
                    }
                    midi.append(MIDIBinding(channel: channel, note: note, action: verb, playbackID: playbackID, livePage: page))
                }
            } else if let trigger = graph.object(raw["trigger"]), graph.className(trigger) == "LXKeyTrigger", let playbackID {
                var shortcut = graph.dictionary(trigger["shortcut"])
                if shortcut.isEmpty { shortcut = trigger }
                let key = (graph.string(shortcut["charactersIgnoringModifiers"]) ?? graph.string(shortcut["characters"]) ?? "").lowercased()
                guard key.count == 1 || key == " " else { continue }
                let letter = key == " " ? "space" : key
                let chord = LightkeyValues.chord(key: letter, modifierFlags: graph.int(shortcut["modifierFlags"]) ?? 0)
                let page = cuePage[playbackID]
                guard !hotkeys.contains(where: { $0.chord == chord && $0.livePage == page }) else { continue }
                hotkeys.append(HotkeyBinding(
                    id: "lk-\(playbackID)-\(letter)",
                    chord: chord,
                    mode: behavior == 0 ? .hold : .toggle,
                    action: behavior == 0 ? .flash : .toggle,
                    playbackID: playbackID,
                    livePage: page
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
            sequences: sequences,
            universeOutputs: universeOutputs
        )
        var assembled = Assembled(show: show, usesESP: usesESP)
        var library: Set<String> = []
        if let root = graph.object(top["rootPresetGroup"]) { countPresets(root, graph: graph, into: &library) }
        assembled.libraryPresets = library.isEmpty ? presets.count : library.count
        assembled.lightkeyCues = cues.count
        assembled.cueLists = playbacks.filter { $0.id.hasPrefix("list-") }.count
        assembled.movementPaths = graph.array(top["movementPaths"]).count
        assembled.multiRangeBeams = modeMaps.values.flatMap { $0 }.reduce(0) { $0 + $1.multiRangeBeams }
        assembled.inactiveTriggers = inactiveTriggers
        return assembled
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
                kind: (graph.int(item["type"]) ?? 0) == 1 ? "fader" : (behavior == 1 ? "flash" : "button"),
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

    private static func presetValues(_ inner: [String: Any], fixtures: [String: LightkeyFixtureInfo], stats: inout LightkeyImportStats) -> [String: [String: CueCell]] {
        var values: [String: [String: CueCell]] = [:]
        let containers = dict(inner["umbrellaContainers"]) ?? dict(inner["containers"]) ?? [:]
        for (uuid, raw) in containers {
            guard let body = dict(raw), let info = fixtures[LightkeyValues.uuidKey(uuid)] else { continue }
            let map = info.map
            let segments = (body["segmentContainers"] as? [Any])?.compactMap { dict($0) }
                ?? ((body["subcontainers"] as? [Any])?.compactMap { dict(dict($0)?["content"]) })
                ?? []
            var cells: [String: CueCell] = [:]
            let masterDimmer = map.global["dimmer"]
            for (index, segment) in segments.enumerated() {
                let target: [String: String]
                if let beam = map.beams[index] {
                    target = beam
                } else if index == 0 {
                    target = map.global
                } else {
                    if segment["color"] != nil || segment["intensity"] != nil { stats.extraSegmentsSkipped += 1 }
                    continue
                }
                let intensity = number(segment["intensity"])
                if let intensity, let attribute = target["dimmer"] ?? (index == 0 ? masterDimmer : nil) {
                    cells[attribute] = CueCell(value: min(1, max(0, intensity)))
                }
                // Fixtures with no dimmer channel take intensity in their colour mix, as Lightkey does.
                let scale = (target["dimmer"] == nil && masterDimmer == nil) ? min(1, max(0, intensity ?? 1)) : 1
                if let first = (segment["color"] as? [Any])?.first, let packed = int64(first) {
                    let rgb = LightkeyValues.unpackColor(packed)
                    if let a = target["red"] { cells[a] = CueCell(value: rgb.red * scale) }
                    if let a = target["green"] { cells[a] = CueCell(value: rgb.green * scale) }
                    if let a = target["blue"] { cells[a] = CueCell(value: rgb.blue * scale) }
                    if target["red"] == nil, let wheel = map.global["colorwheel0"], index == 0,
                       let slot = LightkeyValues.nearestSlot(red: rgb.red, green: rgb.green, blue: rgb.blue, in: map.settings[wheel] ?? []) {
                        cells[wheel] = CueCell(value: slot.middle)
                        stats.colorWheelsMatched += 1
                    }
                }
                let white = max(number(segment["warmWhite"]) ?? -1, number(segment["coolWhite"]) ?? -1)
                if white >= 0, let a = target["white"] { cells[a] = CueCell(value: min(1, white) * scale) }
                guard index == 0 else { continue }
                if let pan = number(segment["panAngle"]), let a = map.global["pan"] {
                    cells[a] = CueCell(value: LightkeyValues.angleToFader(radians: pan, rangeDegrees: info.panRange))
                    stats.positionsApproximated += 1
                }
                if let tilt = number(segment["tiltAngle"]), let a = map.global["tilt"] {
                    cells[a] = CueCell(value: LightkeyValues.angleToFader(radians: tilt, rangeDegrees: info.tiltRange))
                }
                if let state = number(segment["shutterState"]), state == 1, let a = map.global["shutter"] {
                    // State 2 is an open shutter (the channel default). State 1 strobes.
                    let settings = map.settings[a] ?? []
                    if let strobe = settings.first(where: { (($0.params["mode"] as? NSNumber)?.intValue ?? -1) == 2 }) ?? settings.last {
                        cells[a] = CueCell(value: LightkeyValues.level(in: strobe, fraction: number(segment["strobeSpeed"]) ?? 0.5))
                        stats.strobesApproximated += 1
                    }
                }
            }
            for (key, value) in dict(body["fixtureContainer"]) ?? [:] {
                if let cell = fixtureFeature(key, value, map: map, stats: &stats) {
                    cells[cell.attribute] = CueCell(value: cell.value)
                }
            }
            if !cells.isEmpty { values[info.id] = cells }
        }
        return values
    }

    /// One fixture-wide preset value (zoom, focus, gobo, custom channel, ...) to an attribute level.
    private static func fixtureFeature(_ key: String, _ value: Any, map: LightkeyModeMap, stats: inout LightkeyImportStats) -> (attribute: String, value: Double)? {
        if key.hasPrefix("custom--") {
            // custom--<profile UUID>--<personality>--<channel>: [setting index, fraction]
            let parts = key.components(separatedBy: "--")
            guard parts.count >= 4, let channel = Int(parts[parts.count - 1]), let attribute = map.channels[channel] else {
                stats.skip("custom channels"); return nil
            }
            let pair = (value as? [Any]) ?? []
            let index = pair.first.flatMap { int64($0) }.map { Int(clamping: $0) } ?? 0
            let fraction = pair.count > 1 ? (number(pair[1]) ?? 0) : 0
            let settings = map.settings[attribute] ?? []
            guard settings.indices.contains(index) else { stats.skip("custom channels"); return nil }
            return (attribute, LightkeyValues.level(in: settings[index], fraction: fraction))
        }
        switch key {
        case "zoomAngle":
            guard let a = map.global["zoom"], let degrees = number(value) else { break }
            if let angles = map.zoomAngles, let level = LightkeyValues.zoomLevel(degrees: degrees, minAngle: angles.min, maxAngle: angles.max) {
                return (a, level)
            }
            stats.skip("zoom")
            return nil
        case "focus":
            if let a = map.global["focus"], let v = number(value) { return (a, min(1, max(0, v))) }
        case "fogAmount":
            if let a = map.global["fog"] ?? map.global["dimmer"], let v = number(value) { return (a, min(1, max(0, v))) }
        case "vectorSpeed":
            if let a = map.global["speed"], let v = number(value) { return (a, min(1, max(0, v))) }
        case "speedMode":
            return nil
        default:
            if key.hasPrefix("gobo"), let wheel = Int(key.dropFirst(4)), let a = map.global["gobo\(wheel)"],
               let id = dict(value)?["id"] as? String,
               let slot = (map.settings[a] ?? []).first(where: { ($0.params["goboIdentifier"] as? String) == id }) {
                return (a, slot.middle)
            }
            if key.hasPrefix("color"), let wheel = Int(key.dropFirst(5)), let a = map.global["colorwheel\(wheel)"],
               let component = dict(dict(value)?["component"]),
               let packed = component.values.first.flatMap({ ($0 as? [Any])?.first }).flatMap({ int64($0) }) {
                let rgb = LightkeyValues.unpackColor(packed)
                if let slot = LightkeyValues.nearestSlot(red: rgb.red, green: rgb.green, blue: rgb.blue, in: map.settings[a] ?? []) {
                    stats.colorWheelsMatched += 1
                    return (a, slot.middle)
                }
            }
        }
        let family = key.trimmingCharacters(in: .decimalDigits)
        stats.skip(family)
        return nil
    }

    /// Lightkey preset effects to the closest built-in effect.
    private static func presetEffects(_ inner: [String: Any], presetID: String, fixtures: [String: LightkeyFixtureInfo], stats: inout LightkeyImportStats) -> [CueEffect] {
        var effects: [CueEffect] = []
        for raw in (inner["effects"] as? [Any]) ?? [] {
            guard let effect = dict(raw) else { continue }
            let effectClass = int64(effect["effectClass"] as Any).map { Int(clamping: $0) } ?? 0
            let feature = effect["feature"] as? String ?? ""
            guard let kind = LightkeyEffects.kind(effectClass: effectClass, feature: feature) else {
                stats.effectsSkipped += 1
                continue
            }
            let ids = (dict(effect["extent"]) ?? [:]).keys.compactMap { fixtures[LightkeyValues.uuidKey($0)]?.id }.sorted()
            guard !ids.isEmpty else { stats.effectsSkipped += 1; continue }
            let params = effectParameters(effect["parameters"])
            effects.append(CueEffect(
                id: "\(presetID)-fx\(effects.count + 1)",
                kind: kind,
                speedHz: LightkeyEffects.speedHz(duration: number(params["duration"] as Any)),
                phase: min(1, max(0, number(params["phase"] as Any) ?? number(params["shift0"] as Any) ?? 0)),
                fan: min(1, max(0, number(params["phasing"] as Any) ?? number(params["chaseShift"] as Any) ?? 0)),
                fixtureIDs: ids
            ))
            stats.effectsMapped += 1
        }
        return effects
    }

    /// The effect's archived parameter dictionary, scalar values only.
    private static func effectParameters(_ value: Any?) -> [String: Any] {
        guard let data = value as? Data,
              let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) else { return [:] }
        let graph = ArchiveGraph(objects: [])
        guard let archive = graph.dictionaryValue(plist), let objects = archive["$objects"] as? [Any],
              let top = graph.dictionaryValue(archive["$top"]) else { return [:] }
        let inner = ArchiveGraph(objects: objects)
        let root = inner.dictionary(top["root"])
        var result: [String: Any] = [:]
        for (key, raw) in root {
            let value = inner.scalar(raw) as Any
            if let n = value as? NSNumber { result[key] = n } else if let s = inner.string(value) { result[key] = s }
        }
        return result
    }

    private static func dict(_ value: Any?) -> [String: Any]? {
        ArchiveGraph(objects: []).dictionaryValue(value)
    }

    private static func number(_ value: Any?) -> Double? {
        if let n = value as? NSNumber {
            let d = n.doubleValue
            return d.isFinite ? d : nil
        }
        if let d = value as? Double, d.isFinite { return d }
        return nil
    }

    private static func int64(_ value: Any) -> Int64? {
        if let n = value as? NSNumber { return n.int64Value }
        if let i = value as? Int { return Int64(i) }
        if let i = value as? Int64 { return i }
        return nil
    }

    /// Capability settings with their DMX range. Range ends are signed bytes in the file.
    private static func lightkeySettings(_ cap: [String: Any], graph: ArchiveGraph) -> [LightkeySetting] {
        graph.array(cap["settings"]).map { setting in
            let range = graph.object(setting["$0"]) ?? [:]
            let from = LightkeyValues.dmxByte(graph.int(range["$0"]) ?? 0)
            let to = LightkeyValues.dmxByte(graph.int(range["$1"]) ?? -1)
            var params: [String: Any] = [:]
            for (key, raw) in graph.dictionary(setting["params"]) {
                // Scalars come back as archive references; nested objects come back already resolved.
                let value = graph.scalar(raw) as Any
                let record = graph.dictionaryValue(value)
                let color = record.flatMap { $0["Cmps"] != nil ? $0 : graph.object($0["leftColor"]) }
                if let text = value as? String {
                    if text != "$null" { params[key] = text }
                } else if let n = value as? NSNumber {
                    params[key] = n
                } else if let text = graph.string(value) {
                    params[key] = text
                } else if let color, let bytes = graph.data(color["Cmps"]), bytes.count >= 3 {
                    params[key] = String(format: "%02x%02x%02x", bytes[bytes.startIndex], bytes[bytes.startIndex + 1], bytes[bytes.startIndex + 2])
                }
            }
            return LightkeySetting(from: from, to: to, params: params)
        }
    }

    /// Named DMX ranges for the channel editor: gobo slots, wheel colours, and custom names.
    private static func capabilityRanges(_ settings: [LightkeySetting], className: String) -> [CapabilityRange] {
        guard settings.count > 1 else { return [] }
        return settings.map { setting in
            let gobo = setting.params["goboIdentifier"] as? String
            let color = className.contains("ColorWheel") ? setting.params["color"] as? String : nil
            let name = (setting.params["name"] as? String)
                ?? gobo.map { ($0.split(separator: ".").last.map(String.init) ?? $0).replacingOccurrences(of: "_", with: " ") }
                ?? color
                ?? "\(setting.from)-\(setting.to)"
            return CapabilityRange(
                name: name,
                dmxFrom: min(setting.from, setting.to),
                dmxTo: max(setting.from, setting.to),
                kind: gobo != nil ? "gobo" : (color != nil ? "color" : "range"),
                colorHex: color,
                goboID: gobo
            )
        }
    }

    /// Lightkey beam index sets. Only single ranges are read; several ranges come back empty-with-count.
    private static func beamIndexes(_ value: Any?, graph: ArchiveGraph) -> [Int] {
        guard let set = graph.object(value) else { return [] }
        let count = graph.int(set["NSRangeCount"]) ?? 0
        if count == 1, let location = graph.int(set["NSLocation"]), let length = graph.int(set["NSLength"]), location >= 0, length > 0 {
            return Array(location..<(location + min(length, 512)))
        }
        return count > 1 ? [-1, -1] : []
    }

    private static func lightkeyPhysical(_ profile: [String: Any], graph: ArchiveGraph) -> PhysicalData? {
        let pan = graph.double(profile["panRange"]) ?? 0
        let tilt = graph.double(profile["tiltRange"]) ?? 0
        guard pan > 0 || tilt > 0 else { return nil }
        return PhysicalData(panMax: pan > 0 ? pan : nil, tiltMax: tilt > 0 ? tilt : nil)
    }

    private static func countPresets(_ node: [String: Any], graph: ArchiveGraph, into found: inout Set<String>) {
        if graph.className(node) == "LXPreset", let uuid = graph.uuidString(node["UUID"]) { found.insert(uuid) }
        for child in graph.array(node["childNodes"]) { countPresets(child, graph: graph, into: &found) }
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

    /// A scalar, or the scalar an archive reference points at (dictionary values are references).
    func scalar(_ value: Any?) -> Any? {
        if value is NSNumber || value is Int || value is Double || value is Bool { return value }
        guard dictionaryValue(value) != nil || !(value is String), let index = uid(value) else { return value }
        let target = object(at: index)
        return target is NSNumber || target is Int || target is Double || target is Bool ? target : value
    }

    func int(_ value: Any?) -> Int? {
        let value = scalar(value)
        if let value = value as? Int { return value }
        if let value = value as? Double {
            // Int(Double) traps on NaN, infinity, and out-of-range values.
            guard value.isFinite, abs(value) < 9.0e18 else { return nil }
            return Int(value)
        }
        if let value = value as? NSNumber {
            let d = value.doubleValue
            guard d.isFinite else { return nil }
            return value.intValue
        }
        return nil
    }

    func double(_ value: Any?) -> Double? {
        let value = scalar(value)
        if let value = value as? Double { return value }
        if let value = value as? Int { return Double(value) }
        if let value = value as? NSNumber { return value.doubleValue }
        return nil
    }

    func bool(_ value: Any?) -> Bool? {
        let value = scalar(value)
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
        // Layout code turns these into Ints, so keep them finite and in range.
        return values.map { $0.isFinite ? min(1_000_000, max(-1_000_000, $0)) : 0 }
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
