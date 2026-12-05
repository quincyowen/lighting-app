import Foundation

/// Target resolution shared by the MCP lighting tools.
extension Engine {
    /// Fixture IDs for a mix of fixture and group IDs. A fixture ID is kept; a group ID expands to its ordered
    /// members (nested groups included); unknown IDs are skipped. Order is kept and duplicates are dropped.
    public func resolveTargets(_ ids: [String]) -> [String] {
        let fixtureIDs = Set(show.fixtures.map { $0.id })
        var out: [String] = []
        var seen = Set<String>()
        for id in ids {
            let members = fixtureIDs.contains(id) ? [id] : fixtures(inGroup: id)
            for member in members where !seen.contains(member) {
                seen.insert(member)
                out.append(member)
            }
        }
        return out
    }

    /// The channels of a fixture's patched mode, without gap channels. [] for an unknown fixture.
    public func channels(of fixture: String) -> [ChannelDef] {
        guard let patched = show.fixtures.first(where: { $0.id == fixture }),
              let type = show.fixtureTypes.first(where: { $0.id == patched.typeID }),
              let mode = type.modes.first(where: { $0.id == patched.modeID }) else { return [] }
        return mode.channels.filter { !$0.gap }
    }

    /// Sets a programmer value when the attribute is patched on that fixture. Returns false when it is not.
    @discardableResult public func trySetProgrammer(fixture: String, attribute: String, value: Double) -> Bool {
        do {
            try setProgrammer(fixture: fixture, attribute: attribute, value: value)
            return true
        } catch {
            return false
        }
    }
}
