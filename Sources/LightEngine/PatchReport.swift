import Foundation

/// Fixture Manager helpers: search, universe usage and CSV export of the patch.
public enum PatchReport {
    public static func footprint(_ fixture: Fixture, in show: Show) -> Int {
        let mode = show.fixtureTypes.first { $0.id == fixture.typeID }?.modes.first { $0.id == fixture.modeID }
        return mode.map { ProfileCopy.footprint($0) } ?? 1
    }

    public static func typeName(_ fixture: Fixture, in show: Show) -> String {
        show.fixtureTypes.first { $0.id == fixture.typeID }?.name ?? fixture.typeID
    }

    /// Ids of fixtures matching a Fixture Manager search ("spot", "u:2", "@101", "type:aura").
    public static func matching(_ show: Show, query: String) -> [String] {
        show.fixtures.filter {
            FixtureFilter.matches(query: query, name: $0.name, type: typeName($0, in: show), universe: $0.universe, address: $0.address)
        }.map(\.id)
    }

    public static func usage(_ show: Show) -> [Int: Int] {
        UniverseUsage.used(show.fixtures.map { [$0.universe, $0.address, footprint($0, in: show)] })
    }

    public static func csv(_ show: Show) -> String {
        var rows = [["Name", "Type", "Mode", "Universe", "Address", "Footprint", "DMX"]]
        let ordered = show.fixtures.sorted { ($0.universe, $0.address, $0.id) < ($1.universe, $1.address, $1.id) }
        for fixture in ordered {
            rows.append([
                fixture.name,
                typeName(fixture, in: show),
                fixture.modeID,
                String(fixture.universe),
                String(fixture.address),
                String(footprint(fixture, in: show)),
                DMXAddress.format(universe: fixture.universe, address: fixture.address),
            ])
        }
        return CSVWriter.document(rows)
    }
}
