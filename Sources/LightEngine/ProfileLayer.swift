import Foundation

public enum ProfileChangeKind: String, Codable, Equatable {
    case modified
    case added
    case removed
}

/// One field where the working profile differs from the untouched original.
public struct ProfileChange: Codable, Equatable, Identifiable {
    public var path: String
    public var label: String
    public var kind: ProfileChangeKind

    public var id: String { path }
}

/// A library update touched a field the user had also edited. The user's value stays applied.
public struct ProfileConflict: Codable, Equatable, Identifiable {
    public var path: String
    public var label: String
    public var baseValue: String
    public var incomingValue: String
    public var overrideValue: String

    public var id: String { path }

    public var summary: String {
        "\(label): the library now has \(incomingValue), and your edit \(overrideValue) is still applied."
    }
}

/// The original personality kept behind a show's edited fixture type.
public struct ProfileBase: Codable, Equatable, Identifiable {
    public var typeID: String
    public var original: FixtureType
    public var conflicts: [ProfileConflict]

    public var id: String { typeID }
}

/// A user-library file. `base` is the personality as imported or shipped. `edited` is what fixtures use.
public struct LibraryProfile: Codable, Equatable, Identifiable {
    public var base: FixtureType
    public var edited: FixtureType
    public var conflicts: [ProfileConflict]

    public var id: String { edited.id }

    public init(base: FixtureType, edited: FixtureType, conflicts: [ProfileConflict] = []) {
        self.base = base
        self.edited = edited
        self.conflicts = conflicts
    }
}

public struct ProfileMergeResult: Equatable {
    public var edited: FixtureType
    public var conflicts: [ProfileConflict]
    public var updatedExisting: Bool
}

/// Diff, reset, and three-way merge for a fixture personality.
///
/// The original stays intact. Edits are a layer on top, and a re-import replaces
/// the original underneath that layer. A field both sides changed is a conflict:
/// the user's value remains, and the conflict is reported.
private final class ConflictBag {
    var items: [ProfileConflict] = []
}

public enum ProfileLayer {
    public static func changes(from base: FixtureType, to edited: FixtureType) -> [ProfileChange] {
        var changes: [ProfileChange] = []
        diff("name", "Name", base.name, edited.name, into: &changes)
        diff("manufacturer", "Manufacturer", base.manufacturer, edited.manufacturer, into: &changes)
        diff("model", "Model", base.model, edited.model, into: &changes)
        diffPhysical("physical", "Physical", base.physical, edited.physical, into: &changes)
        diff("wheels", "Wheels", base.wheels, edited.wheels, into: &changes)
        diffModes(base.modes, edited.modes, into: &changes)
        return changes
    }

    public static func resetting(_ edited: FixtureType, to base: FixtureType, path: String) -> FixtureType {
        guard let change = changes(from: base, to: edited).first(where: { $0.path == path }) else { return edited }
        var result = edited
        switch change.kind {
        case .modified:
            copyValue(path, from: base, onto: &result)
        case .added:
            removeNode(path, from: &result)
        case .removed:
            restoreNode(path, from: base, onto: &result)
        }
        result.id = edited.id
        return result
    }

    public static func resettingAll(_ edited: FixtureType, to base: FixtureType) -> FixtureType {
        var result = base
        result.id = edited.id
        return result
    }

    public static func merge(base: FixtureType, edited: FixtureType, incoming: FixtureType) -> ProfileMergeResult {
        let conflicts = ConflictBag()
        var result = incoming
        result.id = edited.id.isEmpty ? incoming.id : edited.id
        result.name = pick("name", "Name", base.name, edited.name, incoming.name, conflicts)
        result.manufacturer = pick("manufacturer", "Manufacturer", base.manufacturer, edited.manufacturer, incoming.manufacturer, conflicts)
        result.model = pick("model", "Model", base.model, edited.model, incoming.model, conflicts)
        result.physical = mergePhysical("physical", "Physical", base.physical, edited.physical, incoming.physical, conflicts)
        result.wheels = pick("wheels", "Wheels", base.wheels, edited.wheels, incoming.wheels, conflicts)
        result.modes = mergeModes(base.modes, edited.modes, incoming.modes, conflicts)
        return ProfileMergeResult(edited: result, conflicts: conflicts.items, updatedExisting: true)
    }
}

/// Puts an edited personality onto a show without forking its id, and merges a re-import under existing edits.
public enum ProfileStore {
    public static func write(base: FixtureType, edited: FixtureType, conflicts: [ProfileConflict], into show: inout Show) {
        var edited = edited
        var base = base
        if edited.id.isEmpty { edited.id = base.id.isEmpty ? slug(edited.name) : base.id }
        base.id = edited.id
        if let index = show.fixtureTypes.firstIndex(where: { $0.id == edited.id }) {
            show.fixtureTypes[index] = edited
        } else {
            show.fixtureTypes.append(edited)
        }
        let live = ProfileLayer.changes(from: base, to: edited).map(\.path)
        let kept = conflicts.filter { conflict in
            live.contains { change in
                change == conflict.path || change.hasPrefix(conflict.path + "/") || conflict.path.hasPrefix(change + "/")
            }
        }
        upsert(ProfileBase(typeID: edited.id, original: base, conflicts: kept), into: &show)
    }

    @discardableResult
    public static func adopt(incoming: FixtureType, into show: inout Show) -> ProfileMergeResult {
        guard let index = index(of: incoming, in: show) else {
            var incoming = incoming
            if incoming.id.isEmpty { incoming.id = slug(incoming.name) }
            show.fixtureTypes.append(incoming)
            upsert(ProfileBase(typeID: incoming.id, original: incoming, conflicts: []), into: &show)
            return ProfileMergeResult(edited: incoming, conflicts: [], updatedExisting: false)
        }
        let current = show.fixtureTypes[index]
        let base = show.profileBases.first { $0.typeID == current.id }?.original ?? current
        var incoming = incoming
        incoming.id = current.id
        let merged = ProfileLayer.merge(base: base, edited: current, incoming: incoming)
        var edited = merged.edited
        edited.id = current.id
        show.fixtureTypes[index] = edited
        var original = incoming
        original.id = current.id
        upsert(ProfileBase(typeID: current.id, original: original, conflicts: merged.conflicts), into: &show)
        return ProfileMergeResult(edited: edited, conflicts: merged.conflicts, updatedExisting: true)
    }

    /// When a shipped template changes, merge it under edits for show types that came from that template.
    public static func refreshBuiltins(into show: inout Show) {
        for template in FixtureTemplates.all {
            guard let record = show.profileBases.first(where: { $0.typeID == template.id }) else { continue }
            guard record.original != template, samePersonality(record.original, template) else { continue }
            _ = adopt(incoming: template, into: &show)
        }
    }

    private static func upsert(_ record: ProfileBase, into show: inout Show) {
        if let index = show.profileBases.firstIndex(where: { $0.typeID == record.typeID }) {
            show.profileBases[index] = record
        } else {
            show.profileBases.append(record)
        }
    }

    private static func index(of incoming: FixtureType, in show: Show) -> Int? {
        if let index = show.fixtureTypes.firstIndex(where: { $0.id == incoming.id }) { return index }
        return show.fixtureTypes.firstIndex { samePersonality($0, incoming) }
    }

    private static func samePersonality(_ lhs: FixtureType, _ rhs: FixtureType) -> Bool {
        let maker = normalize(lhs.manufacturer)
        let model = normalize(lhs.model ?? lhs.name)
        guard !maker.isEmpty, !model.isEmpty else { return false }
        return maker == normalize(rhs.manufacturer) && model == normalize(rhs.model ?? rhs.name)
    }

    private static func normalize(_ text: String?) -> String {
        (text ?? "").lowercased().filter { $0.isLetter || $0.isNumber }
    }
}

private struct Tagged<T: Equatable>: Equatable {
    var key: String
    var value: T
}

private func tagged<T: Equatable>(_ keys: [String], _ values: [T]) -> [Tagged<T>] {
    zip(keys, values).map { Tagged(key: $0.0, value: $0.1) }
}

private extension ProfileLayer {
    static func diff<T: Equatable>(_ path: String, _ label: String, _ base: T, _ edited: T, into changes: inout [ProfileChange]) {
        if base != edited {
            changes.append(ProfileChange(path: path, label: label, kind: .modified))
        }
    }

    static func diffPhysical(_ path: String, _ label: String, _ base: PhysicalData?, _ edited: PhysicalData?, into changes: inout [ProfileChange]) {
        if base == nil && edited == nil { return }
        if base == nil || edited == nil {
            changes.append(ProfileChange(path: path, label: label, kind: edited == nil ? .removed : .added))
            return
        }
        diff("\(path)/widthMM", "\(label) width", base?.widthMM, edited?.widthMM, into: &changes)
        diff("\(path)/heightMM", "\(label) height", base?.heightMM, edited?.heightMM, into: &changes)
        diff("\(path)/depthMM", "\(label) depth", base?.depthMM, edited?.depthMM, into: &changes)
        diff("\(path)/weightKG", "\(label) weight", base?.weightKG, edited?.weightKG, into: &changes)
        diff("\(path)/powerW", "\(label) power", base?.powerW, edited?.powerW, into: &changes)
        diff("\(path)/colorTemperature", "\(label) color temperature", base?.colorTemperature, edited?.colorTemperature, into: &changes)
        diff("\(path)/beamAngleMin", "\(label) beam angle min", base?.beamAngleMin, edited?.beamAngleMin, into: &changes)
        diff("\(path)/beamAngleMax", "\(label) beam angle max", base?.beamAngleMax, edited?.beamAngleMax, into: &changes)
        diff("\(path)/panMax", "\(label) pan max", base?.panMax, edited?.panMax, into: &changes)
        diff("\(path)/tiltMax", "\(label) tilt max", base?.tiltMax, edited?.tiltMax, into: &changes)
    }

    static func diffModes(_ base: [FixtureMode], _ edited: [FixtureMode], into changes: inout [ProfileChange]) {
        let baseMap = keyed(base) { $0.id }
        let editedMap = keyed(edited) { $0.id }
        var seen: Set<String> = []
        for mode in base {
            seen.insert(mode.id)
            if let other = editedMap[mode.id] {
                diffMode(mode, other, into: &changes)
            } else {
                changes.append(ProfileChange(path: "mode/\(mode.id)", label: "Mode \(mode.name)", kind: .removed))
            }
        }
        for mode in edited where !seen.contains(mode.id) {
            changes.append(ProfileChange(path: "mode/\(mode.id)", label: "Mode \(mode.name)", kind: .added))
        }
    }

    static func diffMode(_ base: FixtureMode, _ edited: FixtureMode, into changes: inout [ProfileChange]) {
        let prefix = "mode/\(base.id)"
        diff("\(prefix)/name", "\(edited.name) name", base.name, edited.name, into: &changes)
        diffPhysical("\(prefix)/physical", "\(base.name) physical", base.physical, edited.physical, into: &changes)
        diffBeams(prefix, base.name, base.beams, edited.beams, into: &changes)
        diffChannels(prefix, base.name, base.channels, edited.channels, into: &changes)
    }

    static func diffBeams(_ prefix: String, _ modeName: String, _ base: BeamLayout?, _ edited: BeamLayout?, into changes: inout [ProfileChange]) {
        if base == nil && edited == nil { return }
        if base == nil || edited == nil {
            changes.append(ProfileChange(path: "\(prefix)/beams", label: "\(modeName) beams", kind: edited == nil ? .removed : .added))
            return
        }
        guard let base, let edited else { return }
        diff("\(prefix)/columns", "\(modeName) columns", base.columns, edited.columns, into: &changes)
        diff("\(prefix)/rows", "\(modeName) rows", base.rows, edited.rows, into: &changes)
        let baseMap = keyed(base.cells) { $0.id }
        let editedMap = keyed(edited.cells) { $0.id }
        for cell in base.cells {
            if let other = editedMap[cell.id] {
                let path = "\(prefix)/beam/\(cell.id)"
                diff("\(path)/x", "\(modeName) \(cell.id) x", cell.x, other.x, into: &changes)
                diff("\(path)/y", "\(modeName) \(cell.id) y", cell.y, other.y, into: &changes)
                diff("\(path)/rotation", "\(modeName) \(cell.id) rotation", cell.rotation, other.rotation, into: &changes)
                diff("\(path)/shape", "\(modeName) \(cell.id) shape", cell.shape, other.shape, into: &changes)
                diff("\(path)/dimmer", "\(modeName) \(cell.id) dimmer", cell.dimmer, other.dimmer, into: &changes)
                diff("\(path)/red", "\(modeName) \(cell.id) red", cell.red, other.red, into: &changes)
                diff("\(path)/green", "\(modeName) \(cell.id) green", cell.green, other.green, into: &changes)
                diff("\(path)/blue", "\(modeName) \(cell.id) blue", cell.blue, other.blue, into: &changes)
                diff("\(path)/pan", "\(modeName) \(cell.id) pan", cell.pan, other.pan, into: &changes)
                diff("\(path)/tilt", "\(modeName) \(cell.id) tilt", cell.tilt, other.tilt, into: &changes)
            } else {
                changes.append(ProfileChange(path: "\(prefix)/beam/\(cell.id)", label: "\(modeName) \(cell.id)", kind: .removed))
            }
        }
        for cell in edited.cells where baseMap[cell.id] == nil {
            changes.append(ProfileChange(path: "\(prefix)/beam/\(cell.id)", label: "\(modeName) \(cell.id)", kind: .added))
        }
    }

    static func diffChannels(_ prefix: String, _ modeName: String, _ base: [ChannelDef], _ edited: [ChannelDef], into changes: inout [ProfileChange]) {
        let baseKeys = channelKeys(base)
        let editedKeys = channelKeys(edited)
        let baseMap = Dictionary(uniqueKeysWithValues: zip(baseKeys, base).map { ($0.0, $0.1) })
        let editedMap = Dictionary(uniqueKeysWithValues: zip(editedKeys, edited).map { ($0.0, $0.1) })
        var seen: Set<String> = []
        for (key, channel) in zip(baseKeys, base) {
            seen.insert(key)
            if let other = editedMap[key] {
                diffChannel("\(prefix)/channel/\(key)", "\(modeName) \(channelLabel(channel, key))", channel, other, into: &changes)
            } else {
                changes.append(ProfileChange(path: "\(prefix)/channel/\(key)", label: "\(modeName) \(channelLabel(channel, key))", kind: .removed))
            }
        }
        for (key, channel) in zip(editedKeys, edited) where !seen.contains(key) {
            changes.append(ProfileChange(path: "\(prefix)/channel/\(key)", label: "\(modeName) \(channelLabel(channel, key))", kind: .added))
        }
    }

    static func diffChannel(_ prefix: String, _ label: String, _ base: ChannelDef, _ edited: ChannelDef, into changes: inout [ProfileChange]) {
        diff("\(prefix)/kind", "\(label) kind", base.kind, edited.kind, into: &changes)
        diff("\(prefix)/resolution", "\(label) resolution", base.resolution, edited.resolution, into: &changes)
        diff("\(prefix)/fadeable", "\(label) fade", base.fadeable, edited.fadeable, into: &changes)
        diff("\(prefix)/default", "\(label) default", base.defaultValue, edited.defaultValue, into: &changes)
        diff("\(prefix)/highlight", "\(label) highlight", base.highlight, edited.highlight, into: &changes)
        diff("\(prefix)/invert", "\(label) invert", base.invert, edited.invert, into: &changes)
        diff("\(prefix)/wheel", "\(label) wheel", base.wheel, edited.wheel, into: &changes)
        diff("\(prefix)/physicalFrom", "\(label) physical from", base.physicalFrom, edited.physicalFrom, into: &changes)
        diff("\(prefix)/physicalTo", "\(label) physical to", base.physicalTo, edited.physicalTo, into: &changes)
        let baseKeys = capabilityKeys(base.capabilities)
        let editedKeys = capabilityKeys(edited.capabilities)
        let baseMap = Dictionary(uniqueKeysWithValues: zip(baseKeys, base.capabilities).map { ($0.0, $0.1) })
        let editedMap = Dictionary(uniqueKeysWithValues: zip(editedKeys, edited.capabilities).map { ($0.0, $0.1) })
        var seen: Set<String> = []
        for (key, range) in zip(baseKeys, base.capabilities) {
            seen.insert(key)
            if let other = editedMap[key] {
                diffCapability("\(prefix)/capability/\(key)", "\(label) \(range.name)", range, other, into: &changes)
            } else {
                changes.append(ProfileChange(path: "\(prefix)/capability/\(key)", label: "\(label) \(range.name)", kind: .removed))
            }
        }
        for (key, range) in zip(editedKeys, edited.capabilities) where !seen.contains(key) {
            changes.append(ProfileChange(path: "\(prefix)/capability/\(key)", label: "\(label) \(range.name)", kind: .added))
        }
    }

    static func diffCapability(_ prefix: String, _ label: String, _ base: CapabilityRange, _ edited: CapabilityRange, into changes: inout [ProfileChange]) {
        diff("\(prefix)/name", "\(label) name", base.name, edited.name, into: &changes)
        diff("\(prefix)/dmxFrom", "\(label) DMX from", base.dmxFrom, edited.dmxFrom, into: &changes)
        diff("\(prefix)/dmxTo", "\(label) DMX to", base.dmxTo, edited.dmxTo, into: &changes)
        diff("\(prefix)/kind", "\(label) kind", base.kind, edited.kind, into: &changes)
        diff("\(prefix)/color", "\(label) color", base.colorHex, edited.colorHex, into: &changes)
        diff("\(prefix)/gobo", "\(label) gobo", base.goboID, edited.goboID, into: &changes)
        diff("\(prefix)/wheelSlot", "\(label) wheel slot", base.wheelSlot, edited.wheelSlot, into: &changes)
    }

    static func pick<T: Equatable>(_ path: String, _ label: String, _ base: T, _ edited: T, _ incoming: T, _ conflicts: ConflictBag) -> T {
        if edited == base { return incoming }
        if incoming == base || incoming == edited { return edited }
        conflicts.items.append(ProfileConflict(
            path: path,
            label: label,
            baseValue: literal(base),
            incomingValue: literal(incoming),
            overrideValue: literal(edited)
        ))
        return edited
    }

    static func mergePhysical(_ path: String, _ label: String, _ base: PhysicalData?, _ edited: PhysicalData?, _ incoming: PhysicalData?, _ conflicts: ConflictBag) -> PhysicalData? {
        if edited == base { return incoming }
        if incoming == base || incoming == edited { return edited }
        guard let base, let edited, let incoming else {
            conflicts.items.append(ProfileConflict(path: path, label: label, baseValue: literal(base), incomingValue: literal(incoming), overrideValue: literal(edited)))
            return edited
        }
        return PhysicalData(
            widthMM: pick("\(path)/widthMM", "\(label) width", base.widthMM, edited.widthMM, incoming.widthMM, conflicts),
            heightMM: pick("\(path)/heightMM", "\(label) height", base.heightMM, edited.heightMM, incoming.heightMM, conflicts),
            depthMM: pick("\(path)/depthMM", "\(label) depth", base.depthMM, edited.depthMM, incoming.depthMM, conflicts),
            weightKG: pick("\(path)/weightKG", "\(label) weight", base.weightKG, edited.weightKG, incoming.weightKG, conflicts),
            powerW: pick("\(path)/powerW", "\(label) power", base.powerW, edited.powerW, incoming.powerW, conflicts),
            colorTemperature: pick("\(path)/colorTemperature", "\(label) color temperature", base.colorTemperature, edited.colorTemperature, incoming.colorTemperature, conflicts),
            beamAngleMin: pick("\(path)/beamAngleMin", "\(label) beam angle min", base.beamAngleMin, edited.beamAngleMin, incoming.beamAngleMin, conflicts),
            beamAngleMax: pick("\(path)/beamAngleMax", "\(label) beam angle max", base.beamAngleMax, edited.beamAngleMax, incoming.beamAngleMax, conflicts),
            panMax: pick("\(path)/panMax", "\(label) pan max", base.panMax, edited.panMax, incoming.panMax, conflicts),
            tiltMax: pick("\(path)/tiltMax", "\(label) tilt max", base.tiltMax, edited.tiltMax, incoming.tiltMax, conflicts)
        )
    }

    static func mergeModes(_ base: [FixtureMode], _ edited: [FixtureMode], _ incoming: [FixtureMode], _ conflicts: ConflictBag) -> [FixtureMode] {
        mergeKeyed(base, edited, incoming, key: { $0.id }, label: { "Mode \($0.name)" }, path: { "mode/\($0)" }, conflicts: conflicts) { base, edited, incoming, _ in
            var result = incoming
            let prefix = "mode/\(base.id)"
            result.id = base.id
            result.name = pick("\(prefix)/name", "\(base.name) name", base.name, edited.name, incoming.name, conflicts)
            result.physical = mergePhysical("\(prefix)/physical", "\(base.name) physical", base.physical, edited.physical, incoming.physical, conflicts)
            result.beams = mergeBeamLayout(prefix, base.name, base.beams, edited.beams, incoming.beams, conflicts)
            result.channels = mergeChannels(prefix, base.name, base.channels, edited.channels, incoming.channels, conflicts)
            return result
        }
    }

    static func mergeBeamLayout(_ prefix: String, _ modeName: String, _ base: BeamLayout?, _ edited: BeamLayout?, _ incoming: BeamLayout?, _ conflicts: ConflictBag) -> BeamLayout? {
        if edited == base { return incoming }
        if incoming == base || incoming == edited { return edited }
        guard let base, let edited, let incoming else {
            conflicts.items.append(ProfileConflict(path: "\(prefix)/beams", label: "\(modeName) beams", baseValue: literal(base != nil), incomingValue: literal(incoming != nil), overrideValue: literal(edited != nil)))
            return edited
        }
        let cells: [BeamCell] = mergeKeyed(base.cells, edited.cells, incoming.cells, key: { $0.id }, label: { "\(modeName) \($0.id)" }, path: { "\(prefix)/beam/\($0)" }, conflicts: conflicts) { base, edited, incoming, path in
            var result = incoming
            result.x = pick("\(path)/x", "\(modeName) \(base.id) x", base.x, edited.x, incoming.x, conflicts)
            result.y = pick("\(path)/y", "\(modeName) \(base.id) y", base.y, edited.y, incoming.y, conflicts)
            result.rotation = pick("\(path)/rotation", "\(modeName) \(base.id) rotation", base.rotation, edited.rotation, incoming.rotation, conflicts)
            result.shape = pick("\(path)/shape", "\(modeName) \(base.id) shape", base.shape, edited.shape, incoming.shape, conflicts)
            result.dimmer = pick("\(path)/dimmer", "\(modeName) \(base.id) dimmer", base.dimmer, edited.dimmer, incoming.dimmer, conflicts)
            result.red = pick("\(path)/red", "\(modeName) \(base.id) red", base.red, edited.red, incoming.red, conflicts)
            result.green = pick("\(path)/green", "\(modeName) \(base.id) green", base.green, edited.green, incoming.green, conflicts)
            result.blue = pick("\(path)/blue", "\(modeName) \(base.id) blue", base.blue, edited.blue, incoming.blue, conflicts)
            result.pan = pick("\(path)/pan", "\(modeName) \(base.id) pan", base.pan, edited.pan, incoming.pan, conflicts)
            result.tilt = pick("\(path)/tilt", "\(modeName) \(base.id) tilt", base.tilt, edited.tilt, incoming.tilt, conflicts)
            return result
        }
        return BeamLayout(
            columns: pick("\(prefix)/columns", "\(modeName) columns", base.columns, edited.columns, incoming.columns, conflicts),
            rows: pick("\(prefix)/rows", "\(modeName) rows", base.rows, edited.rows, incoming.rows, conflicts),
            cells: cells
        )
    }

    static func mergeChannels(_ prefix: String, _ modeName: String, _ base: [ChannelDef], _ edited: [ChannelDef], _ incoming: [ChannelDef], _ conflicts: ConflictBag) -> [ChannelDef] {
        let basePairs = tagged(channelKeys(base), base)
        let editedPairs = tagged(channelKeys(edited), edited)
        let incomingPairs = tagged(channelKeys(incoming), incoming)
        return mergeKeyed(basePairs, editedPairs, incomingPairs, key: { $0.key }, label: { "\(modeName) \(channelLabel($0.value, $0.key))" }, path: { "\(prefix)/channel/\($0)" }, conflicts: conflicts) { base, edited, incoming, path in
            var result = incoming.value
            result.kind = pick("\(path)/kind", "\(modeName) \(channelLabel(base.value, base.key)) kind", base.value.kind, edited.value.kind, incoming.value.kind, conflicts)
            result.resolution = pick("\(path)/resolution", "\(modeName) \(channelLabel(base.value, base.key)) resolution", base.value.resolution, edited.value.resolution, incoming.value.resolution, conflicts)
            result.fadeable = pick("\(path)/fadeable", "\(modeName) \(channelLabel(base.value, base.key)) fade", base.value.fadeable, edited.value.fadeable, incoming.value.fadeable, conflicts)
            result.defaultValue = pick("\(path)/default", "\(modeName) \(channelLabel(base.value, base.key)) default", base.value.defaultValue, edited.value.defaultValue, incoming.value.defaultValue, conflicts)
            result.highlight = pick("\(path)/highlight", "\(modeName) \(channelLabel(base.value, base.key)) highlight", base.value.highlight, edited.value.highlight, incoming.value.highlight, conflicts)
            result.invert = pick("\(path)/invert", "\(modeName) \(channelLabel(base.value, base.key)) invert", base.value.invert, edited.value.invert, incoming.value.invert, conflicts)
            result.gap = edited.value.gap
            result.wheel = pick("\(path)/wheel", "\(modeName) \(channelLabel(base.value, base.key)) wheel", base.value.wheel, edited.value.wheel, incoming.value.wheel, conflicts)
            result.physicalFrom = pick("\(path)/physicalFrom", "\(modeName) \(channelLabel(base.value, base.key)) physical from", base.value.physicalFrom, edited.value.physicalFrom, incoming.value.physicalFrom, conflicts)
            result.physicalTo = pick("\(path)/physicalTo", "\(modeName) \(channelLabel(base.value, base.key)) physical to", base.value.physicalTo, edited.value.physicalTo, incoming.value.physicalTo, conflicts)
            result.sourceName = edited.value.sourceName == base.value.sourceName ? incoming.value.sourceName : edited.value.sourceName
            result.capabilities = mergeCapabilities(path, "\(modeName) \(channelLabel(base.value, base.key))", base.value.capabilities, edited.value.capabilities, incoming.value.capabilities, conflicts)
            return Tagged(key: incoming.key, value: result)
        }.map(\.value)
    }

    static func mergeCapabilities(_ prefix: String, _ label: String, _ base: [CapabilityRange], _ edited: [CapabilityRange], _ incoming: [CapabilityRange], _ conflicts: ConflictBag) -> [CapabilityRange] {
        let basePairs = tagged(capabilityKeys(base), base)
        let editedPairs = tagged(capabilityKeys(edited), edited)
        let incomingPairs = tagged(capabilityKeys(incoming), incoming)
        return mergeKeyed(basePairs, editedPairs, incomingPairs, key: { $0.key }, label: { "\(label) \($0.value.name)" }, path: { "\(prefix)/capability/\($0)" }, conflicts: conflicts) { base, edited, incoming, path in
            var result = incoming.value
            result.name = pick("\(path)/name", "\(label) \(base.value.name) name", base.value.name, edited.value.name, incoming.value.name, conflicts)
            result.dmxFrom = pick("\(path)/dmxFrom", "\(label) \(base.value.name) DMX from", base.value.dmxFrom, edited.value.dmxFrom, incoming.value.dmxFrom, conflicts)
            result.dmxTo = pick("\(path)/dmxTo", "\(label) \(base.value.name) DMX to", base.value.dmxTo, edited.value.dmxTo, incoming.value.dmxTo, conflicts)
            result.kind = pick("\(path)/kind", "\(label) \(base.value.name) kind", base.value.kind, edited.value.kind, incoming.value.kind, conflicts)
            result.colorHex = pick("\(path)/color", "\(label) \(base.value.name) color", base.value.colorHex, edited.value.colorHex, incoming.value.colorHex, conflicts)
            result.goboID = pick("\(path)/gobo", "\(label) \(base.value.name) gobo", base.value.goboID, edited.value.goboID, incoming.value.goboID, conflicts)
            result.wheelSlot = pick("\(path)/wheelSlot", "\(label) \(base.value.name) wheel slot", base.value.wheelSlot, edited.value.wheelSlot, incoming.value.wheelSlot, conflicts)
            result.physicalFrom = edited.value.physicalFrom == base.value.physicalFrom ? incoming.value.physicalFrom : edited.value.physicalFrom
            result.physicalTo = edited.value.physicalTo == base.value.physicalTo ? incoming.value.physicalTo : edited.value.physicalTo
            return Tagged(key: incoming.key, value: result)
        }.map(\.value)
    }

    static func mergeKeyed<T: Equatable>(
        _ base: [T],
        _ edited: [T],
        _ incoming: [T],
        key: (T) -> String,
        label: (T) -> String,
        path: (String) -> String,
        conflicts: ConflictBag,
        merge: (T, T, T, String) -> T
    ) -> [T] {
        let baseMap = keyed(base, key)
        let editedMap = keyed(edited, key)
        var result: [T] = []
        var seen: Set<String> = []
        for item in incoming {
            let id = key(item)
            if !seen.insert(id).inserted { continue }
            let itemPath = path(id)
            switch (baseMap[id], editedMap[id]) {
            case (nil, nil):
                result.append(item)
            case let (base?, edited?):
                result.append(merge(base, edited, item, itemPath))
            case (nil, let edited?):
                if edited != item {
                    conflicts.items.append(ProfileConflict(path: itemPath, label: label(edited), baseValue: "absent", incomingValue: label(item), overrideValue: label(edited)))
                    result.append(edited)
                } else {
                    result.append(item)
                }
            case (let base?, nil):
                if item != base {
                    conflicts.items.append(ProfileConflict(path: itemPath, label: label(base), baseValue: label(base), incomingValue: label(item), overrideValue: "removed"))
                }
            }
        }
        for item in edited {
            let id = key(item)
            if seen.contains(id) { continue }
            seen.insert(id)
            if let base = baseMap[id] {
                if item != base {
                    conflicts.items.append(ProfileConflict(path: path(id), label: label(item), baseValue: label(base), incomingValue: "removed", overrideValue: label(item)))
                    result.append(item)
                }
            } else {
                result.append(item)
            }
        }
        return result
    }

    static func keyed<T>(_ items: [T], _ key: (T) -> String) -> [String: T] {
        var map: [String: T] = [:]
        for item in items { map[key(item)] = item }
        return map
    }

    static func channelKeys(_ channels: [ChannelDef]) -> [String] {
        var taken: Set<String> = []
        var gap = 0
        return channels.map { channel in
            var key: String
            if channel.gap || channel.attribute.isEmpty {
                gap += 1
                key = "gap-\(gap)"
            } else {
                key = sanitize(channel.attribute).lowercased()
            }
            var unique = key
            var number = 2
            while taken.contains(unique) {
                unique = "\(key)-\(number)"
                number += 1
            }
            taken.insert(unique)
            return unique
        }
    }

    static func capabilityKeys(_ ranges: [CapabilityRange]) -> [String] {
        var taken: Set<String> = []
        return ranges.map { range in
            let name = sanitize(range.name).lowercased()
            let stem = name.isEmpty ? "range" : name
            var key = "\(stem)@\(range.dmxFrom)"
            var number = 2
            while taken.contains(key) {
                key = "\(stem)@\(range.dmxFrom)-\(number)"
                number += 1
            }
            taken.insert(key)
            return key
        }
    }

    static func channelLabel(_ channel: ChannelDef, _ key: String) -> String {
        channel.attribute.isEmpty ? key : channel.attribute
    }

    static func sanitize(_ text: String) -> String {
        text.replacingOccurrences(of: "/", with: "-")
    }

    static func literal<T>(_ value: T) -> String {
        switch value {
        case let value as String: return value.isEmpty ? "empty" : value
        case let value as String?: return value ?? "none"
        case let value as Double: return String(value)
        case let value as Double?: return value.map { "\($0)" } ?? "none"
        case let value as Int: return String(value)
        case let value as Bool: return value ? "yes" : "no"
        case let value as Bool?: return value.map { $0 ? "yes" : "no" } ?? "none"
        case let value as PhysicalData?: return value == nil ? "none" : "set"
        case let value as AttributeKind: return value.rawValue
        case let value as Resolution: return value.rawValue
        default: return String(describing: value)
        }
    }

    static func copyValue(_ path: String, from base: FixtureType, onto edited: inout FixtureType) {
        let parts = path.split(separator: "/").map(String.init)
        guard let head = parts.first else { return }
        switch head {
        case "name": edited.name = base.name
        case "manufacturer": edited.manufacturer = base.manufacturer
        case "model": edited.model = base.model
        case "wheels": edited.wheels = base.wheels
        case "physical":
            guard parts.count > 1 else { edited.physical = base.physical; return }
            if edited.physical == nil { edited.physical = base.physical }
            copyPhysical(parts[1], from: base.physical, onto: &edited.physical)
        case "mode":
            guard parts.count > 1, let baseMode = base.modes.first(where: { $0.id == parts[1] }),
                  let index = edited.modes.firstIndex(where: { $0.id == parts[1] }) else { return }
            var mode = edited.modes[index]
            if parts.count == 3 && parts[2] != "channel" && parts[2] != "beam" && parts[2] != "physical" {
                switch parts[2] {
                case "name": mode.name = baseMode.name
                case "columns":
                    let columns = baseMode.beams?.columns ?? mode.beams?.columns ?? 1
                    mode.beams?.columns = columns
                case "rows":
                    let rows = baseMode.beams?.rows ?? mode.beams?.rows ?? 1
                    mode.beams?.rows = rows
                default: break
                }
            } else if parts.count >= 3 && parts[2] == "physical" {
                if parts.count == 3 {
                    mode.physical = baseMode.physical
                } else {
                    if mode.physical == nil { mode.physical = baseMode.physical }
                    copyPhysical(parts[3], from: baseMode.physical, onto: &mode.physical)
                }
            } else if parts.count >= 4 && parts[2] == "beam" {
                copyBeam(Array(parts.dropFirst(3)), from: baseMode, onto: &mode)
            } else if parts.count >= 4 && parts[2] == "channel" {
                copyChannel(Array(parts.dropFirst(3)), from: baseMode, onto: &mode)
            }
            edited.modes[index] = mode
        default:
            break
        }
    }

    static func copyPhysical(_ field: String, from base: PhysicalData?, onto edited: inout PhysicalData?) {
        guard let base else { edited = nil; return }
        if edited == nil { edited = PhysicalData() }
        switch field {
        case "widthMM": edited?.widthMM = base.widthMM
        case "heightMM": edited?.heightMM = base.heightMM
        case "depthMM": edited?.depthMM = base.depthMM
        case "weightKG": edited?.weightKG = base.weightKG
        case "powerW": edited?.powerW = base.powerW
        case "colorTemperature": edited?.colorTemperature = base.colorTemperature
        case "beamAngleMin": edited?.beamAngleMin = base.beamAngleMin
        case "beamAngleMax": edited?.beamAngleMax = base.beamAngleMax
        case "panMax": edited?.panMax = base.panMax
        case "tiltMax": edited?.tiltMax = base.tiltMax
        default: break
        }
    }

    static func copyBeam(_ parts: [String], from base: FixtureMode, onto edited: inout FixtureMode) {
        guard let cellID = parts.first,
              let baseCell = base.beams?.cells.first(where: { $0.id == cellID }),
              var cells = edited.beams?.cells,
              let index = cells.firstIndex(where: { $0.id == cellID }) else { return }
        if parts.count == 1 {
            cells[index] = baseCell
        } else {
            switch parts[1] {
            case "x": cells[index].x = baseCell.x
            case "y": cells[index].y = baseCell.y
            case "rotation": cells[index].rotation = baseCell.rotation
            case "shape": cells[index].shape = baseCell.shape
            case "dimmer": cells[index].dimmer = baseCell.dimmer
            case "red": cells[index].red = baseCell.red
            case "green": cells[index].green = baseCell.green
            case "blue": cells[index].blue = baseCell.blue
            case "pan": cells[index].pan = baseCell.pan
            case "tilt": cells[index].tilt = baseCell.tilt
            default: break
            }
        }
        edited.beams?.cells = cells
    }

    static func copyChannel(_ parts: [String], from base: FixtureMode, onto edited: inout FixtureMode) {
        guard let key = parts.first else { return }
        let basePairs = Array(zip(channelKeys(base.channels), base.channels))
        let editedPairs = Array(zip(channelKeys(edited.channels), edited.channels))
        guard let baseChannel = basePairs.first(where: { $0.0 == key })?.1,
              let index = editedPairs.firstIndex(where: { $0.0 == key }) else { return }
        if parts.count == 1 {
            edited.channels[index] = baseChannel
            return
        }
        switch parts[1] {
        case "kind": edited.channels[index].kind = baseChannel.kind
        case "resolution": edited.channels[index].resolution = baseChannel.resolution
        case "fadeable": edited.channels[index].fadeable = baseChannel.fadeable
        case "default": edited.channels[index].defaultValue = baseChannel.defaultValue
        case "highlight": edited.channels[index].highlight = baseChannel.highlight
        case "invert": edited.channels[index].invert = baseChannel.invert
        case "wheel": edited.channels[index].wheel = baseChannel.wheel
        case "physicalFrom": edited.channels[index].physicalFrom = baseChannel.physicalFrom
        case "physicalTo": edited.channels[index].physicalTo = baseChannel.physicalTo
        case "capability":
            guard parts.count >= 3 else { return }
            copyCapability(Array(parts.dropFirst(2)), from: baseChannel, onto: &edited.channels[index])
        default:
            break
        }
    }

    static func copyCapability(_ parts: [String], from base: ChannelDef, onto edited: inout ChannelDef) {
        guard let key = parts.first else { return }
        let basePairs = Array(zip(capabilityKeys(base.capabilities), base.capabilities))
        let editedPairs = Array(zip(capabilityKeys(edited.capabilities), edited.capabilities))
        guard let baseRange = basePairs.first(where: { $0.0 == key })?.1,
              let index = editedPairs.firstIndex(where: { $0.0 == key }) else { return }
        if parts.count == 1 {
            edited.capabilities[index] = baseRange
            return
        }
        switch parts[1] {
        case "name": edited.capabilities[index].name = baseRange.name
        case "dmxFrom": edited.capabilities[index].dmxFrom = baseRange.dmxFrom
        case "dmxTo": edited.capabilities[index].dmxTo = baseRange.dmxTo
        case "kind": edited.capabilities[index].kind = baseRange.kind
        case "color": edited.capabilities[index].colorHex = baseRange.colorHex
        case "gobo": edited.capabilities[index].goboID = baseRange.goboID
        case "wheelSlot": edited.capabilities[index].wheelSlot = baseRange.wheelSlot
        default: break
        }
    }

    static func removeNode(_ path: String, from edited: inout FixtureType) {
        let parts = path.split(separator: "/").map(String.init)
        guard parts.first == "mode", parts.count >= 2 else {
            if parts == ["physical"] { edited.physical = nil }
            if parts == ["wheels"] { edited.wheels = [] }
            return
        }
        guard let modeIndex = edited.modes.firstIndex(where: { $0.id == parts[1] }) else { return }
        if parts.count == 2 {
            edited.modes.remove(at: modeIndex)
            return
        }
        if parts.count == 3 && parts[2] == "beams" {
            edited.modes[modeIndex].beams = nil
            return
        }
        if parts.count == 4 && parts[2] == "beam" {
            edited.modes[modeIndex].beams?.cells.removeAll { $0.id == parts[3] }
            return
        }
        if parts.count == 4 && parts[2] == "channel" {
            let keys = channelKeys(edited.modes[modeIndex].channels)
            if let index = keys.firstIndex(of: parts[3]) {
                edited.modes[modeIndex].channels.remove(at: index)
            }
            return
        }
        if parts.count == 6 && parts[2] == "channel" && parts[4] == "capability" {
            let channelKeys = channelKeys(edited.modes[modeIndex].channels)
            guard let channelIndex = channelKeys.firstIndex(of: parts[3]) else { return }
            let keys = capabilityKeys(edited.modes[modeIndex].channels[channelIndex].capabilities)
            if let index = keys.firstIndex(of: parts[5]) {
                edited.modes[modeIndex].channels[channelIndex].capabilities.remove(at: index)
            }
        }
    }

    static func restoreNode(_ path: String, from base: FixtureType, onto edited: inout FixtureType) {
        let parts = path.split(separator: "/").map(String.init)
        guard parts.first == "mode", parts.count >= 2,
              let baseMode = base.modes.first(where: { $0.id == parts[1] }) else {
            if parts == ["physical"] { edited.physical = base.physical }
            if parts == ["wheels"] { edited.wheels = base.wheels }
            return
        }
        if parts.count == 2 {
            if !edited.modes.contains(where: { $0.id == baseMode.id }) {
                edited.modes.append(baseMode)
            }
            return
        }
        guard let modeIndex = edited.modes.firstIndex(where: { $0.id == parts[1] }) else { return }
        if parts.count == 3 && parts[2] == "beams" {
            edited.modes[modeIndex].beams = baseMode.beams
            return
        }
        if parts.count == 4 && parts[2] == "beam", let cell = baseMode.beams?.cells.first(where: { $0.id == parts[3] }) {
            if edited.modes[modeIndex].beams == nil { edited.modes[modeIndex].beams = baseMode.beams }
            if edited.modes[modeIndex].beams?.cells.contains(where: { $0.id == cell.id }) == false {
                edited.modes[modeIndex].beams?.cells.append(cell)
            }
            return
        }
        if parts.count == 4 && parts[2] == "channel" {
            let keys = channelKeys(baseMode.channels)
            guard let index = keys.firstIndex(of: parts[3]) else { return }
            let channel = baseMode.channels[index]
            let editedKeys = channelKeys(edited.modes[modeIndex].channels)
            if !editedKeys.contains(parts[3]) {
                edited.modes[modeIndex].channels.append(channel)
            }
            return
        }
        if parts.count == 6 && parts[2] == "channel" && parts[4] == "capability" {
            let baseChannelKeys = channelKeys(baseMode.channels)
            let editedChannelKeys = channelKeys(edited.modes[modeIndex].channels)
            guard let baseChannelIndex = baseChannelKeys.firstIndex(of: parts[3]),
                  let editedChannelIndex = editedChannelKeys.firstIndex(of: parts[3]) else { return }
            let capKeys = capabilityKeys(baseMode.channels[baseChannelIndex].capabilities)
            guard let capIndex = capKeys.firstIndex(of: parts[5]) else { return }
            let range = baseMode.channels[baseChannelIndex].capabilities[capIndex]
            let editedCaps = capabilityKeys(edited.modes[modeIndex].channels[editedChannelIndex].capabilities)
            if !editedCaps.contains(parts[5]) {
                edited.modes[modeIndex].channels[editedChannelIndex].capabilities.append(range)
            }
        }
    }
}
