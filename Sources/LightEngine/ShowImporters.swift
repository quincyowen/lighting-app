import Foundation

public struct ImportReport: Equatable {
    public var notes: [String]
    public var unmapped: [String]

    public init(notes: [String] = [], unmapped: [String] = []) {
        self.notes = notes
        self.unmapped = unmapped
    }

    public var summary: String {
        (notes + unmapped.map { "Unmapped: \($0)" }).joined(separator: "\n")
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
            let (show, report) = try LightkeyProjectImport.read(data, library: library)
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
    static func read(_ data: Data, library: [FixtureType]) throws -> (Show, ImportReport) {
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
            for personality in personalities {
                let modeName = graph.string(personality["name"]) ?? "Default"
                let caps = graph.array(personality["capabilities"])
                var channels: [ChannelDef] = []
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
                    let label = graph.string(cap["name"]) ?? className
                    let mapped = mapCapability(className: className, name: label)
                    let fine = className.contains("Fine")
                    if fine, var previous = channels.last, !previous.gap {
                        previous.resolution = .bit16
                        channels[channels.count - 1] = previous
                        expected += 1
                        continue
                    }
                    channels.append(ChannelDef(
                        attribute: mapped.attribute,
                        kind: mapped.kind,
                        fadeable: mapped.fadeable,
                        sourceName: label
                    ))
                    expected = channelNumber + 1
                }
                modes.append(FixtureMode(id: slug(modeName).isEmpty ? "default" : slug(modeName), name: modeName, channels: channels))
            }
            if modes.isEmpty {
                modes = [FixtureMode(id: "default", name: "Default", channels: [
                    ChannelDef(attribute: "dimmer", kind: .intensity, sourceName: "Dimmer"),
                ])]
                unmapped.append("profile \(name) had no personalities; a dimmer was assumed")
            }
            let uuid = graph.uuidString(profile["UUID"]) ?? slug(name)
            var type = FixtureType(id: slug(name).isEmpty ? uuid : slug(name), name: name, manufacturer: manufacturer, modes: modes, model: name)
            if let hit = FixtureMatch.best(manufacturer: manufacturer, model: name, mode: modes.first?.name, in: library) {
                type = FixtureType(
                    id: type.id,
                    name: name,
                    manufacturer: hit.type.manufacturer ?? manufacturer,
                    modes: hit.type.modes,
                    model: hit.type.model,
                    wheels: hit.type.wheels,
                    physical: hit.type.physical
                )
                notes.append("Matched \(name) to \(hit.type.manufacturer ?? "unknown") \(hit.type.model ?? hit.type.name) mode \(hit.modeID).")
            }
            profiles[uuid] = type
        }

        var fixtureTypes = Array(profiles.values)
        var fixtures: [Fixture] = []
        var fixtureUUID: [String: String] = [:]
        for raw in graph.instances(of: "LXDMXFixture") {
            let profileID = graph.uuidString(raw["fixtureProfileUUID"]) ?? ""
            let type = profiles[profileID] ?? fixtureTypes.first
            guard let type else { continue }
            let mode = type.modes[min(graph.int(raw["personalityIndex"]) ?? 0, type.modes.count - 1)]
            let id = slug(graph.string(raw["shortName"]) ?? "fixture")
            let unique = uniqueID(id, taken: Set(fixtures.map(\.id)))
            let address = max(1, graph.int(raw["address"]) ?? 1)
            let universe = max(1, graph.int(raw["universeIndex"]) ?? graph.int(raw["universe"]) ?? 1)
            fixtures.append(Fixture(id: unique, name: graph.string(raw["shortName"]) ?? unique, typeID: type.id, modeID: mode.id, universe: universe, address: address))
            if let uuid = graph.uuidString(raw["UUID"]) { fixtureUUID[uuid] = unique }
        }
        if fixtureTypes.isEmpty && fixtures.isEmpty {
            unmapped.append("no fixtures were found")
        }

        var presets: [Preset] = []
        for raw in graph.instances(of: "LXPreset") {
            let name = graph.string(raw["name"]) ?? "Preset"
            var values: [String: [String: CueCell]] = [:]
            if let bytes = graph.data(raw["fpStore"]), let inner = try? PropertyListSerialization.propertyList(from: bytes, options: [], format: nil) as? [String: Any] {
                values = presetValues(inner, fixtures: fixtureUUID)
                if inner["effects"] != nil || inner["nativeEffects"] != nil {
                    unmapped.append("native effects in preset \(name)")
                }
            } else if raw["fpStore"] != nil {
                unmapped.append("preset \(name) fpStore")
            }
            presets.append(Preset(id: slug(name).isEmpty ? "preset-\(presets.count + 1)" : slug(name), name: name, fixtureValues: values))
        }

        var groups: [Group] = []
        for raw in graph.instances(of: "LXPresetGroup") {
            let name = graph.string(raw["name"]) ?? "Group"
            var members: Set<String> = []
            for child in graph.array(raw["childNodes"]) {
                guard let bytes = graph.data(child["fpStore"]),
                      let inner = try? PropertyListSerialization.propertyList(from: bytes, options: [], format: nil) as? [String: Any] else { continue }
                members.formUnion(presetValues(inner, fixtures: fixtureUUID).keys)
            }
            if members.isEmpty { continue }
            groups.append(Group(id: slug(name).isEmpty ? "group-\(groups.count + 1)" : slug(name), name: name, fixtureIDs: members.sorted()))
        }

        var cues: [Cue] = []
        var playbacks: [Playback] = []
        var playbackForCue: [String: String] = [:]
        for raw in graph.instances(of: "LXCue") {
            let name = graph.string(raw["name"]) ?? "Cue"
            let id = uniqueID(slug(name).isEmpty ? "cue" : slug(name), taken: Set(cues.map(\.id)))
            let presetIDs = graph.array(raw["presets"]).compactMap { graph.string($0["name"]) }.map { slug($0) }
            cues.append(Cue(
                id: id,
                name: name,
                fadeIn: graph.double(raw["fadeInDuration"]) ?? 0,
                fadeOut: graph.double(raw["fadeOutDuration"]) ?? 0,
                presets: presetIDs.filter { presetID in presets.contains { $0.id == presetID } }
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
            if let uuid = graph.uuidString(raw["UUID"]) { playbackForCue[uuid] = playbackID }
        }

        var midi: [MIDIBinding] = []
        for raw in graph.instances(of: "LXBinding") {
            guard let trigger = graph.object(raw["trigger"]), graph.className(trigger) == "LXMIDITrigger" else { continue }
            guard let action = graph.object(raw["action"]) else { continue }
            let params = graph.dictionary(action["params"])
            let cueUUID = graph.uuidString(params["cueUUID"]) ?? ""
            let note = graph.int(trigger["note"]) ?? 0
            let channel = (graph.int(trigger["channel"]) ?? 0) + 1
            let behavior = graph.int(params["activationBehavior"]) ?? 0
            let verb: MIDIAction
            switch behavior {
            case 1: verb = .flash
            case 2: verb = .go
            case 3: verb = .release
            default: verb = .toggle
            }
            let playbackID = playbackForCue[cueUUID]
            if playbackID == nil { unmapped.append("MIDI note \(note) cue \(cueUUID)") }
            midi.append(MIDIBinding(channel: min(16, max(1, channel)), note: min(127, max(0, note)), action: verb, playbackID: playbackID))
        }

        let show = Show(
            name: "Imported Lightkey show",
            fixtureTypes: fixtureTypes,
            fixtures: fixtures,
            groups: groups,
            presets: presets,
            cues: cues.isEmpty ? [Cue(id: "empty", name: "Empty")] : cues,
            playbacks: playbacks.isEmpty ? [Playback(id: "empty", priority: 1, cueIDs: ["empty"], moveInBlack: false)] : playbacks,
            pages: [Page(id: 1, name: "Live", playbackIDs: playbacks.map(\.id))],
            midi: midi
        )
        if !unmapped.isEmpty { notes.append("Some Lightkey data was left out.") }
        return (show, ImportReport(notes: notes, unmapped: unmapped))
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

    private static func mapCapability(className: String, name: String) -> (attribute: String, kind: AttributeKind, fadeable: Bool) {
        if className.contains("Intensity") { return ("dimmer", .intensity, true) }
        if className.contains("Color") { return (slug(name).isEmpty ? "color" : slug(name), .color, true) }
        if className.contains("Pan") { return ("pan", .position, true) }
        if className.contains("Tilt") { return ("tilt", .position, true) }
        if className.contains("Zoom") || className.contains("Shutter") { return (className.contains("Zoom") ? "zoom" : "shutter", .beam, className.contains("Zoom")) }
        if className.contains("Gobo") { return ("gobo", .gobo, false) }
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
        guard let index = uid(value), let object = object(at: index) as? [String: Any] else { return nil }
        return object
    }

    func className(_ value: Any?) -> String? {
        guard let object = value as? [String: Any] ?? object(value) else { return nil }
        guard let classObject = self.object(object["$class"]) else { return nil }
        return classObject["$classname"] as? String
    }

    func instances(of name: String) -> [[String: Any]] {
        objects.compactMap { value in
            guard let object = value as? [String: Any], className(object) == name else { return nil }
            return object
        }
    }

    func string(_ value: Any?) -> String? {
        if let text = value as? String, text != "$null" { return text }
        if let object = object(value) {
            if let text = object["NS.string"] as? String { return text }
            if let text = object["NS.uuidstring"] as? String { return text }
        }
        return nil
    }

    func uuidString(_ value: Any?) -> String? {
        if let dict = value as? [String: Any], let bytes = dict["NS.uuidbytes"] as? Data {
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
        let object = object(value) ?? (value as? [String: Any])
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

    func uid(_ value: Any?) -> Int? {
        if let dict = value as? [String: Any] {
            if let number = dict["CF$UID"] as? Int { return number }
            if let number = dict["CF$UID"] as? NSNumber { return number.intValue }
        }
        if let dict = value as? NSDictionary {
            if let number = dict["CF$UID"] as? Int { return number }
            if let number = dict["CF$UID"] as? NSNumber { return number.intValue }
        }
        if let object = value as? NSObject {
            let text = object.description
            guard text.contains("CFKeyedArchiverUID"), let marker = text.range(of: "value = ") else { return nil }
            let digits = text[marker.upperBound...].prefix { $0.isNumber }
            return Int(digits)
        }
        return nil
    }
}
