import Foundation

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

    /// Point fixtures that use `sourceID` at `copyID`. Other fixtures stay put.
    @discardableResult
    public static func repoint(_ fixtures: inout [Fixture], from sourceID: String, to copyID: String) -> [String] {
        var moved: [String] = []
        for index in fixtures.indices where fixtures[index].typeID == sourceID {
            fixtures[index].typeID = copyID
            moved.append(fixtures[index].id)
        }
        return moved
    }

    private static func uniqueID(_ base: String, taken: Set<String>) -> String {
        let root = base.isEmpty ? "profile" : base
        if !taken.contains(root) { return root }
        var number = 2
        while taken.contains("\(root)-\(number)") { number += 1 }
        return "\(root)-\(number)"
    }
}
