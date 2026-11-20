import Foundation

public struct ProfileAddressFlag: Equatable, Identifiable {
    public var fixtureID: String
    public var fixtureName: String
    public var universe: Int
    public var address: Int
    public var fromChannels: Int
    public var toChannels: Int
    public var detail: String

    public var id: String { fixtureID }
}

public struct ProfileUpdatePlan: Equatable {
    public struct Assignment: Equatable {
        public var fixtureID: String
        public var typeID: String
        public var modeID: String
    }

    public var copyID: String
    public var copyName: String
    public var sourceName: String
    public var assignments: [Assignment]
    public var previous: [Assignment]
    public var flags: [ProfileAddressFlag]
}

/// Read-only profiles stay as they were imported or shipped. Editing one means
/// duplicating the whole personality into a custom copy.
public enum ProfileCopy {
    public static let editPrompt = "Make a custom copy to edit"

    public static func isReadOnly(_ type: FixtureType) -> Bool {
        type.origin != .custom
    }

    public static func customName(for name: String) -> String {
        "\(name) (Custom)"
    }

    /// Full duplicate: modes, channels, ranges, wheels, beams, and physical data.
    /// The copy gets its own id, an editable name, and a link back to `source`.
    public static func duplicate(_ source: FixtureType, name: String, taken: Set<String>) -> FixtureType {
        var copy = source
        let label = name.trimmingCharacters(in: .whitespacesAndNewlines)
        copy.name = label.isEmpty ? customName(for: source.name) : label
        var reserved = taken
        reserved.insert(source.id)
        copy.id = uniqueID(slug(copy.name), taken: reserved)
        copy.origin = .custom
        copy.sourceID = source.id
        copy.sourceName = source.name
        return copy
    }

    /// Insert a custom copy and leave `source` in the list untouched.
    @discardableResult
    public static func addCopy(_ source: FixtureType, name: String, to types: inout [FixtureType]) -> FixtureType {
        let copy = duplicate(source, name: name, taken: Set(types.map(\.id)))
        types.append(copy)
        return copy
    }

    /// Store an import as a read-only type. An id that is already present is left unchanged.
    @discardableResult
    public static func importType(_ incoming: FixtureType, into types: inout [FixtureType]) -> FixtureType {
        if let existing = types.first(where: { $0.id == incoming.id }) {
            return existing
        }
        var stored = incoming
        stored.origin = .imported
        stored.sourceID = nil
        stored.sourceName = nil
        types.append(stored)
        return stored
    }

    /// Write a custom profile back. Read-only types refuse the write.
    public static func update(_ type: FixtureType, in types: inout [FixtureType]) throws {
        guard let index = types.firstIndex(where: { $0.id == type.id }) else {
            throw LightError("Profile \(type.id) is not in the show")
        }
        if isReadOnly(types[index]) {
            throw LightError(editPrompt)
        }
        var stored = type
        stored.origin = .custom
        types[index] = stored
    }

    public static func updateQuestion(count: Int, original: String, edited: String) -> String {
        let noun = count == 1 ? "fixture" : "fixtures"
        return "Update the \(count) \(noun) using \(original) to use \(edited)?"
    }

    /// Describes a re-patch that keeps universe and address, matches modes by name, and lists address overlaps.
    public static func plan(fixtures: [Fixture], types: [FixtureType], copy: FixtureType) -> ProfileUpdatePlan {
        let sourceID = copy.sourceID ?? ""
        let source = types.first { $0.id == sourceID }
        var assignments: [ProfileUpdatePlan.Assignment] = []
        var previous: [ProfileUpdatePlan.Assignment] = []
        var chosen: [String: FixtureMode] = [:]
        for fixture in fixtures where fixture.typeID == sourceID {
            guard let mode = matchingMode(fixture, source: source, copy: copy) else { continue }
            chosen[fixture.id] = mode
            previous.append(ProfileUpdatePlan.Assignment(fixtureID: fixture.id, typeID: fixture.typeID, modeID: fixture.modeID))
            assignments.append(ProfileUpdatePlan.Assignment(fixtureID: fixture.id, typeID: copy.id, modeID: mode.id))
        }
        let flags = addressFlags(fixtures: fixtures, types: types, source: source, chosen: chosen)
        return ProfileUpdatePlan(
            copyID: copy.id,
            copyName: copy.name,
            sourceName: copy.sourceName ?? source?.name ?? sourceID,
            assignments: assignments,
            previous: previous,
            flags: flags
        )
    }

    public static func apply(_ plan: ProfileUpdatePlan, to fixtures: inout [Fixture]) {
        let byID = Dictionary(uniqueKeysWithValues: plan.assignments.map { ($0.fixtureID, $0) })
        for index in fixtures.indices {
            guard let assignment = byID[fixtures[index].id] else { continue }
            fixtures[index].typeID = assignment.typeID
            fixtures[index].modeID = assignment.modeID
        }
    }

    public static func undo(_ plan: ProfileUpdatePlan, on fixtures: inout [Fixture]) {
        let byID = Dictionary(uniqueKeysWithValues: plan.previous.map { ($0.fixtureID, $0) })
        for index in fixtures.indices {
            guard let assignment = byID[fixtures[index].id] else { continue }
            fixtures[index].typeID = assignment.typeID
            fixtures[index].modeID = assignment.modeID
        }
    }

    public static func flagSummary(_ flags: [ProfileAddressFlag]) -> String {
        flags.map(\.detail).joined(separator: "\n")
    }

    private static func matchingMode(_ fixture: Fixture, source: FixtureType?, copy: FixtureType) -> FixtureMode? {
        let sourceMode = source?.modes.first { $0.id == fixture.modeID }
        if let name = sourceMode?.name,
           let match = copy.modes.first(where: { $0.name.compare(name, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame }) {
            return match
        }
        if let match = copy.modes.first(where: { $0.id == fixture.modeID }) {
            return match
        }
        return copy.modes.first
    }

    private static func addressFlags(
        fixtures: [Fixture],
        types: [FixtureType],
        source: FixtureType?,
        chosen: [String: FixtureMode]
    ) -> [ProfileAddressFlag] {
        func slots(for fixture: Fixture) -> Int? {
            if let mode = chosen[fixture.id] { return footprint(mode) }
            guard let type = types.first(where: { $0.id == fixture.typeID }),
                  let mode = type.modes.first(where: { $0.id == fixture.modeID }) else { return nil }
            return footprint(mode)
        }
        var flags: [ProfileAddressFlag] = []
        for fixture in fixtures {
            guard let newMode = chosen[fixture.id] else { continue }
            let sourceMode = source?.modes.first { $0.id == fixture.modeID }
            let oldSlots = sourceMode.map(footprint) ?? slots(for: fixture) ?? footprint(newMode)
            let newSlots = footprint(newMode)
            guard newSlots != oldSlots else { continue }
            let end = fixture.address + newSlots - 1
            let overlap = fixtures.first { other in
                other.id != fixture.id && other.universe == fixture.universe && rangesOverlap(
                    fixture.address, end,
                    other.address, other.address + (slots(for: other) ?? 1) - 1
                )
            }
            let pastEnd = end > 512
            guard overlap != nil || pastEnd else { continue }
            let why = pastEnd
                ? "runs past address 512"
                : "overlaps \(overlap?.name ?? overlap?.id ?? "another fixture")"
            flags.append(ProfileAddressFlag(
                fixtureID: fixture.id,
                fixtureName: fixture.name,
                universe: fixture.universe,
                address: fixture.address,
                fromChannels: oldSlots,
                toChannels: newSlots,
                detail: "\(fixture.name) at \(fixture.universe).\(fixture.address) changed from \(oldSlots) to \(newSlots) DMX channels and \(why)."
            ))
        }
        return flags
    }

    private static func footprint(_ mode: FixtureMode) -> Int {
        mode.channels.reduce(0) { $0 + $1.resolution.footprint }
    }

    private static func rangesOverlap(_ start: Int, _ end: Int, _ otherStart: Int, _ otherEnd: Int) -> Bool {
        start <= otherEnd && otherStart <= end
    }

    private static func uniqueID(_ base: String, taken: Set<String>) -> String {
        let root = base.isEmpty ? "profile" : base
        if !taken.contains(root) { return root }
        var number = 2
        while taken.contains("\(root)-\(number)") { number += 1 }
        return "\(root)-\(number)"
    }
}
