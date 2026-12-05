import Foundation

/// Fixture Manager: universe tabs, the address grid, adding at the first free address,
/// re-addressing, and edits to mode, name, and fixture number.
public enum FixtureManager {
    public struct Cell: Equatable, Identifiable {
        public var address: Int
        /// Fixtures whose footprint covers this address, in show order.
        public var fixtureIDs: [String]
        /// Fixtures that start on this address.
        public var starts: [String]
        /// More than one fixture claims this address, and they did not all opt into sharing.
        public var conflict: Bool
        public var id: Int { address }

        public init(address: Int, fixtureIDs: [String], starts: [String], conflict: Bool) {
            self.address = address
            self.fixtureIDs = fixtureIDs
            self.starts = starts
            self.conflict = conflict
        }
    }

    /// Universes that already have fixtures, or universe 1 when the show is empty.
    public static func universes(in show: Show) -> [Int] {
        let values = Set(show.fixtures.map(\.universe)).sorted()
        return values.isEmpty ? [1] : values
    }

    public static func tabTitle(universe: Int, used: Int, capacity: Int = 512) -> String {
        "\(universe) · \(used)/\(capacity)"
    }

    /// 512 cells for one universe. Empty addresses have no fixture ids.
    public static func cells(_ show: Show, universe: Int) -> [Cell] {
        var owners = Array(repeating: [String](), count: 513)
        var starts = Array(repeating: [String](), count: 513)
        let shared = Dictionary(uniqueKeysWithValues: show.fixtures.map { ($0.id, $0.sharedAddress) })
        for fixture in show.fixtures where fixture.universe == universe {
            let width = width(of: fixture, in: show)
            if (1...512).contains(fixture.address) {
                starts[fixture.address].append(fixture.id)
            }
            let lo = max(1, fixture.address)
            let hi = min(512, fixture.address + width - 1)
            if lo <= hi {
                for address in lo...hi {
                    owners[address].append(fixture.id)
                }
            }
        }
        return (1...512).map { address in
            let ids = owners[address]
            let allShared = !ids.isEmpty && ids.allSatisfy { shared[$0] == true }
            let conflict = ids.count > 1 && !allShared
            return Cell(address: address, fixtureIDs: ids, starts: starts[address], conflict: conflict)
        }
    }

    /// Address under a point on the grid, or nil in a gap, outside the grid, or past 512.
    public static func address(
        atX x: Double,
        y: Double,
        columns: Int,
        originX: Double,
        originY: Double,
        cellWidth: Double,
        cellHeight: Double,
        gapX: Double,
        gapY: Double
    ) -> Int? {
        guard columns > 0, cellWidth > 0, cellHeight > 0 else { return nil }
        let relX = x - originX
        let relY = y - originY
        if relX < 0 || relY < 0 { return nil }
        let pitchX = cellWidth + gapX
        let pitchY = cellHeight + gapY
        if pitchX <= 0 || pitchY <= 0 { return nil }
        let column = Int(relX / pitchX)
        let row = Int(relY / pitchY)
        if column >= columns { return nil }
        let withinX = relX - Double(column) * pitchX
        let withinY = relY - Double(row) * pitchY
        if withinX >= cellWidth || withinY >= cellHeight { return nil }
        let address = row * columns + column + 1
        guard (1...512).contains(address) else { return nil }
        return address
    }

    /// Patch `count` fixtures of one type, each at the first free address on `universe`, spilling into the next universe when this one is full.
    public static func add(typeID: String, modeID: String, name: String, count: Int, universe: Int, to show: Show) throws -> Show {
        guard count >= 1 else { throw LightError("Add at least one fixture") }
        guard count <= 200 else { throw LightError("Add at most 200 fixtures at a time") }
        guard universe >= 1, universe <= 63999 else { throw LightError("Universe must be from 1 to 63999") }
        guard let type = OperatorPatch.resolvedType(typeID, in: show) else {
            throw LightError("That fixture is not in the built-in library")
        }
        guard let mode = type.modes.first(where: { $0.id == modeID }) ?? (modeID.isEmpty ? type.modes.first : nil) else {
            throw LightError("That mode is not on \(type.name)")
        }
        guard ProfileCopy.footprint(mode) > 0 else {
            throw LightError("\(type.name) has no channels in \(mode.name)")
        }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let label = trimmed.isEmpty ? type.name : trimmed
        var copy = show
        var scanFrom = universe
        for offset in 0..<count {
            var placed: (universe: Int, address: Int)?
            var scan = scanFrom
            while scan <= 63999 {
                if let address = freeAddress(typeID: typeID, modeID: modeID, universe: scan, in: copy) {
                    placed = (scan, address)
                    scanFrom = scan
                    break
                }
                scan += 1
            }
            guard let placed else {
                throw LightError("Not enough free universes for \(count) fixtures")
            }
            let fixtureName = count == 1 ? label : "\(label) \(offset + 1)"
            copy = try OperatorPatch.add(
                PatchRequest(typeID: typeID, modeID: modeID, name: fixtureName, count: 1, universe: placed.universe, address: placed.address),
                to: copy
            )
            if let index = copy.fixtures.indices.last {
                copy.fixtures[index].number = nextNumber(in: copy.fixtures, except: copy.fixtures[index].id)
            }
        }
        return copy
    }

    /// Move one fixture. The new footprint must stay inside 1...512. Overlaps are kept so the grid can highlight them.
    public static func readdress(_ id: String, universe: Int, address: Int, in show: Show) throws -> Show {
        guard let index = show.fixtures.firstIndex(where: { $0.id == id }) else {
            throw LightError("That fixture is not patched")
        }
        guard universe >= 1, universe <= 63999 else {
            throw LightError("Universe must be from 1 to 63999")
        }
        guard address >= 1, address <= 512 else {
            throw LightError("Address must be from 1 to 512")
        }
        let footprint = width(of: show.fixtures[index], in: show)
        if address + footprint - 1 > 512 {
            throw LightError("\(show.fixtures[index].name) needs \(footprint) channels and would end at \(address + footprint - 1)")
        }
        var copy = show
        copy.fixtures[index].universe = universe
        copy.fixtures[index].address = address
        return copy
    }

    public static func setName(_ id: String, name: String, in show: Show) throws -> Show {
        guard let index = show.fixtures.firstIndex(where: { $0.id == id }) else {
            throw LightError("That fixture is not patched")
        }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw LightError("Name the fixture") }
        var copy = show
        copy.fixtures[index].name = trimmed
        return copy
    }

    /// Fixture numbers are unique among fixtures that have one. The command line uses this number.
    public static func setNumber(_ id: String, number: Int, in show: Show) throws -> Show {
        guard let index = show.fixtures.firstIndex(where: { $0.id == id }) else {
            throw LightError("That fixture is not patched")
        }
        guard number >= 1, number <= 9999 else {
            throw LightError("Fixture number must be from 1 to 9999")
        }
        if show.fixtures.contains(where: { $0.id != id && $0.number == number }) {
            throw LightError("Fixture \(number) is already used")
        }
        var copy = show
        copy.fixtures[index].number = number
        return copy
    }

    /// Switch personality mode in place. A mode that would run past address 512 is refused.
    public static func setMode(_ id: String, modeID: String, in show: Show) throws -> Show {
        guard let index = show.fixtures.firstIndex(where: { $0.id == id }) else {
            throw LightError("That fixture is not patched")
        }
        let fixture = show.fixtures[index]
        guard let type = show.fixtureTypes.first(where: { $0.id == fixture.typeID }) ?? OperatorPatch.resolvedType(fixture.typeID, in: show) else {
            throw LightError("That fixture is not in the built-in library")
        }
        guard let mode = type.modes.first(where: { $0.id == modeID }) else {
            throw LightError("That mode is not on \(type.name)")
        }
        let footprint = max(1, ProfileCopy.footprint(mode))
        if fixture.address + footprint - 1 > 512 {
            throw LightError("\(fixture.name) needs \(footprint) channels and would end at \(fixture.address + footprint - 1)")
        }
        var copy = show
        copy.fixtures[index].modeID = mode.id
        return copy
    }

    /// The number shown on the strip and in the command line.
    public static func shownNumber(_ fixture: Fixture, index: Int) -> Int {
        fixture.number > 0 ? fixture.number : index + 1
    }

    private static func nextNumber(in fixtures: [Fixture], except id: String) -> Int {
        let others = fixtures.filter { $0.id != id }
        let explicit = others.map(\.number).max() ?? 0
        return max(explicit, others.count) + 1
    }

    private static func freeAddress(typeID: String, modeID: String, universe: Int, in show: Show) -> Int? {
        guard let type = OperatorPatch.resolvedType(typeID, in: show),
              let mode = type.modes.first(where: { $0.id == modeID }) ?? (modeID.isEmpty ? type.modes.first : nil) else { return nil }
        let footprint = ProfileCopy.footprint(mode)
        guard footprint > 0 else { return nil }
        return PatchMath.nextFreeAddress(universe: universe, channels: footprint, occupied: PatchMath.slots(for: show))
    }

    private static func width(of fixture: Fixture, in show: Show) -> Int {
        max(1, PatchReport.footprint(fixture, in: show))
    }
}
