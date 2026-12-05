import Foundation

/// One DMX overlap between two patched fixtures.
public struct PatchConflict: Equatable, Identifiable {
    public var universe: Int
    /// First address both fixtures claim.
    public var slot: Int
    public var fixtureA: String
    public var fixtureB: String
    public var nameA: String
    public var nameB: String
    /// Both fixtures opted in, so the engine keeps the overlap.
    public var shared: Bool

    public var id: String { "\(universe).\(slot).\(fixtureA).\(fixtureB)" }

    public var message: String {
        if shared {
            return "\(nameA) and \(nameB) share DMX \(universe).\(slot)"
        }
        return "\(nameA) and \(nameB) conflict on DMX \(universe).\(slot). Mark both as shared to keep the overlap."
    }
}

/// Where one new fixture would land.
public struct PatchPlacement: Equatable {
    public var universe: Int
    public var address: Int
    public var end: Int
}

/// What an add or an address edit would do, before the show changes.
public struct PatchPlan: Equatable {
    public var fixtures: [Fixture]
    public var placements: [PatchPlacement]
    public var conflicts: [PatchConflict]
    public var error: String?

    public var ok: Bool {
        error == nil && conflicts.allSatisfy(\.shared)
    }
}

/// A request to patch fixtures from the built-in library, or from a type already in the show.
public struct PatchRequest: Equatable {
    public var typeID: String
    public var modeID: String
    public var name: String
    public var count: Int
    public var universe: Int
    public var address: Int
    public var sharedAddress: Bool

    public init(typeID: String, modeID: String, name: String, count: Int, universe: Int, address: Int, sharedAddress: Bool = false) {
        self.typeID = typeID
        self.modeID = modeID
        self.name = name
        self.count = count
        self.universe = universe
        self.address = address
        self.sharedAddress = sharedAddress
    }
}

/// Patch editing for the operator desk. Adding a built-in personality copies it into the show.
public enum OperatorPatch {
    public static func library() -> [FixtureType] {
        FixtureTemplates.all
    }

    /// First free start address for this personality on `universe`, or 1 when the universe is full.
    public static func suggestAddress(typeID: String, modeID: String, universe: Int, in show: Show) -> Int {
        guard let type = resolvedType(typeID, in: show), let width = footprint(type, modeID: modeID) else { return 1 }
        let slots = PatchMath.slots(for: show)
        return PatchMath.nextFreeAddress(universe: max(1, universe), channels: width, occupied: slots) ?? 1
    }

    public static func span(of fixture: Fixture, in show: Show) -> PatchPlacement {
        let width = footprint(of: fixture, in: show)
        let end = min(512, fixture.address + max(width, 1) - 1)
        return PatchPlacement(universe: fixture.universe, address: fixture.address, end: end)
    }

    /// Overlaps already stored in the show. A loaded show only contains shared overlaps.
    public static func conflicts(in show: Show) -> [PatchConflict] {
        conflicts(among: ranges(fixtures: show.fixtures, types: show.fixtureTypes))
    }

    public static func plan(_ request: PatchRequest, in show: Show) -> PatchPlan {
        guard let type = resolvedType(request.typeID, in: show) else {
            return PatchPlan(fixtures: [], placements: [], conflicts: [], error: "That fixture is not in the built-in library")
        }
        guard let mode = mode(request.modeID, on: type) else {
            return PatchPlan(fixtures: [], placements: [], conflicts: [], error: "That mode is not on \(type.name)")
        }
        let width = ProfileCopy.footprint(mode)
        guard width > 0 else {
            return PatchPlan(fixtures: [], placements: [], conflicts: [], error: "\(type.name) has no channels in \(mode.name)")
        }
        guard request.count >= 1 else {
            return PatchPlan(fixtures: [], placements: [], conflicts: [], error: "Add at least one fixture")
        }
        guard request.count <= 200 else {
            return PatchPlan(fixtures: [], placements: [], conflicts: [], error: "Add at most 200 fixtures at a time")
        }
        guard request.universe >= 1, request.universe <= 63999 else {
            return PatchPlan(fixtures: [], placements: [], conflicts: [], error: "Universe must be from 1 to 63999")
        }
        guard request.address >= 1, request.address <= 512 else {
            return PatchPlan(fixtures: [], placements: [], conflicts: [], error: "Address must be from 1 to 512")
        }
        if request.address + width - 1 > 512 {
            return PatchPlan(
                fixtures: [],
                placements: [],
                conflicts: [],
                error: "\(type.name) needs \(width) channels and would end at \(request.address + width - 1)"
            )
        }

        let base = request.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let label = base.isEmpty ? type.name : base
        var universe = request.universe
        var address = request.address
        var placements: [PatchPlacement] = []
        for _ in 0..<request.count {
            var end = address + width - 1
            if end > 512 {
                universe += 1
                address = 1
                end = width
            }
            if universe > 63999 {
                return PatchPlan(fixtures: [], placements: [], conflicts: [], error: "Not enough free universes for \(request.count) fixtures")
            }
            placements.append(PatchPlacement(universe: universe, address: address, end: end))
            address += width
        }

        var taken = Set(show.fixtures.map(\.id))
        var fixtures: [Fixture] = []
        for (offset, spot) in placements.enumerated() {
            let name = request.count == 1 ? label : "\(label) \(offset + 1)"
            let id = uniqueID(name, taken: taken)
            taken.insert(id)
            let column = (show.fixtures.count + offset) % 8
            let row = (show.fixtures.count + offset) / 8
            fixtures.append(Fixture(
                id: id,
                name: name,
                typeID: type.id,
                modeID: mode.id,
                universe: spot.universe,
                address: spot.address,
                stageX: min(0.9, 0.12 + Double(column) * 0.1),
                stageY: min(0.9, 0.22 + Double(row) * 0.16),
                sharedAddress: request.sharedAddress
            ))
        }

        var types = show.fixtureTypes
        if !types.contains(where: { $0.id == type.id }) {
            types.append(type)
        }
        let overlaps = conflicts(among: ranges(fixtures: show.fixtures + fixtures, types: types))
        let involved = Set(fixtures.map(\.id))
        let relevant = overlaps.filter { involved.contains($0.fixtureA) || involved.contains($0.fixtureB) }
        return PatchPlan(fixtures: fixtures, placements: placements, conflicts: relevant, error: nil)
    }

    /// Copies the personality into the show when it is not there yet, then patches the fixtures.
    public static func add(_ request: PatchRequest, to show: Show) throws -> Show {
        let planned = plan(request, in: show)
        if let error = planned.error { throw LightError(error) }
        if let blocked = planned.conflicts.first(where: { !$0.shared }) {
            throw LightError(blocked.message)
        }
        var copy = show
        if let type = resolvedType(request.typeID, in: show), !copy.fixtureTypes.contains(where: { $0.id == type.id }) {
            copy.fixtureTypes.append(type)
        }
        copy.fixtures.append(contentsOf: planned.fixtures)
        return copy
    }

    /// Address edit for one fixture. The returned plan is empty of fixtures when the fixture is missing.
    public static func changing(_ id: String, name: String, universe: Int, address: Int, sharedAddress: Bool, in show: Show) -> PatchPlan {
        guard let current = show.fixtures.first(where: { $0.id == id }) else {
            return PatchPlan(fixtures: [], placements: [], conflicts: [], error: "That fixture is not patched")
        }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return PatchPlan(fixtures: [], placements: [], conflicts: [], error: "Name the fixture")
        }
        guard universe >= 1, universe <= 63999 else {
            return PatchPlan(fixtures: [], placements: [], conflicts: [], error: "Universe must be from 1 to 63999")
        }
        guard address >= 1, address <= 512 else {
            return PatchPlan(fixtures: [], placements: [], conflicts: [], error: "Address must be from 1 to 512")
        }
        let width = footprint(of: current, in: show)
        if address + width - 1 > 512 {
            return PatchPlan(
                fixtures: [],
                placements: [],
                conflicts: [],
                error: "\(trimmed) needs \(width) channels and would end at \(address + width - 1)"
            )
        }
        var edited = current
        edited.name = trimmed
        edited.universe = universe
        edited.address = address
        edited.sharedAddress = sharedAddress
        var fixtures = show.fixtures.filter { $0.id != id }
        fixtures.append(edited)
        let overlaps = conflicts(among: ranges(fixtures: fixtures, types: show.fixtureTypes))
        let relevant = overlaps.filter { $0.fixtureA == id || $0.fixtureB == id }
        return PatchPlan(
            fixtures: [edited],
            placements: [PatchPlacement(universe: universe, address: address, end: address + width - 1)],
            conflicts: relevant,
            error: nil
        )
    }

    public static func update(show: Show, id: String, name: String, universe: Int, address: Int, sharedAddress: Bool) throws -> Show {
        let planned = changing(id, name: name, universe: universe, address: address, sharedAddress: sharedAddress, in: show)
        if let error = planned.error { throw LightError(error) }
        if let blocked = planned.conflicts.first(where: { !$0.shared }) {
            throw LightError(blocked.message)
        }
        guard let edited = planned.fixtures.first else { throw LightError("That fixture is not patched") }
        var copy = show
        guard let index = copy.fixtures.firstIndex(where: { $0.id == id }) else {
            throw LightError("That fixture is not patched")
        }
        copy.fixtures[index] = edited
        return copy
    }

    /// Drops the fixtures and every group, cue, and preset reference to them.
    public static func remove(ids: Set<String>, from show: Show) -> Show {
        guard !ids.isEmpty else { return show }
        var copy = show
        copy.fixtures.removeAll { ids.contains($0.id) }
        for index in copy.groups.indices {
            copy.groups[index].fixtureIDs.removeAll { ids.contains($0) }
        }
        for index in copy.presets.indices {
            for id in ids { copy.presets[index].fixtureValues.removeValue(forKey: id) }
            for effect in copy.presets[index].effects.indices {
                copy.presets[index].effects[effect].fixtureIDs.removeAll { ids.contains($0) }
            }
        }
        for index in copy.cues.indices {
            for id in ids { copy.cues[index].fixtureValues.removeValue(forKey: id) }
            copy.cues[index].blackoutWhileMoving.removeAll { ids.contains($0) }
            for effect in copy.cues[index].effects.indices {
                copy.cues[index].effects[effect].fixtureIDs.removeAll { ids.contains($0) }
            }
        }
        return copy
    }

    static func resolvedType(_ typeID: String, in show: Show) -> FixtureType? {
        if let stored = show.fixtureTypes.first(where: { $0.id == typeID }) { return stored }
        return FixtureTemplates.named(typeID)
    }

    private static func mode(_ modeID: String, on type: FixtureType) -> FixtureMode? {
        if let match = type.modes.first(where: { $0.id == modeID }) { return match }
        if modeID.isEmpty { return type.modes.first }
        return nil
    }

    private static func footprint(_ type: FixtureType, modeID: String) -> Int? {
        guard let mode = mode(modeID, on: type) else { return nil }
        let width = ProfileCopy.footprint(mode)
        return width > 0 ? width : nil
    }

    private static func footprint(of fixture: Fixture, in show: Show) -> Int {
        guard let type = show.fixtureTypes.first(where: { $0.id == fixture.typeID }),
              let mode = type.modes.first(where: { $0.id == fixture.modeID }) else { return 1 }
        return max(1, ProfileCopy.footprint(mode))
    }

    private struct RangeUse {
        var id: String
        var name: String
        var shared: Bool
        var universe: Int
        var start: Int
        var end: Int
    }

    private static func ranges(fixtures: [Fixture], types: [FixtureType]) -> [RangeUse] {
        let lookup = Dictionary(types.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return fixtures.map { fixture in
            let width = lookup[fixture.typeID]?.modes.first { $0.id == fixture.modeID }.map { max(1, ProfileCopy.footprint($0)) } ?? 1
            return RangeUse(
                id: fixture.id,
                name: fixture.name,
                shared: fixture.sharedAddress,
                universe: fixture.universe,
                start: fixture.address,
                end: fixture.address + width - 1
            )
        }
    }

    private static func conflicts(among uses: [RangeUse]) -> [PatchConflict] {
        let sorted = uses.sorted {
            if $0.universe != $1.universe { return $0.universe < $1.universe }
            if $0.start != $1.start { return $0.start < $1.start }
            return $0.id < $1.id
        }
        var found: [PatchConflict] = []
        for index in sorted.indices {
            let left = sorted[index]
            for other in sorted.index(after: index)..<sorted.endIndex {
                let right = sorted[other]
                if right.universe != left.universe { break }
                if right.start > left.end { break }
                let slot = max(left.start, right.start)
                let first = left.id < right.id ? left : right
                let second = left.id < right.id ? right : left
                found.append(PatchConflict(
                    universe: left.universe,
                    slot: slot,
                    fixtureA: first.id,
                    fixtureB: second.id,
                    nameA: first.name,
                    nameB: second.name,
                    shared: left.shared && right.shared
                ))
            }
        }
        return found.sorted {
            if $0.universe != $1.universe { return $0.universe < $1.universe }
            if $0.slot != $1.slot { return $0.slot < $1.slot }
            return $0.id < $1.id
        }
    }

    private static func uniqueID(_ base: String, taken: Set<String>) -> String {
        let root = slug(base)
        let start = root.isEmpty ? "fixture" : root
        if !taken.contains(start) { return start }
        var number = 2
        while taken.contains("\(start)-\(number)") { number += 1 }
        return "\(start)-\(number)"
    }
}
