import Foundation

public enum FixtureDiff {
    public enum Kind: String { case added, removed, renamed, repatched, retyped }
    public struct Change: Equatable {
        public var id: String
        public var kind: Kind
        public var detail: String
        public init(id: String, kind: Kind, detail: String) {
            self.id = id
            self.kind = kind
            self.detail = detail
        }
    }
    public static func diff(old: [Fixture], new: [Fixture]) -> [Change] {
        var result: [Change] = []
        
        // First, for each old fixture (in old order) whose id is not in new: Change(id, .removed, detail: old.name)
        let newIDs = Set(new.map { $0.id })
        for oldFixture in old {
            if !newIDs.contains(oldFixture.id) {
                result.append(.init(id: oldFixture.id, kind: .removed, detail: oldFixture.name))
            }
        }
        
        // Then for each new fixture in new order:
        let oldMap = Dictionary(uniqueKeysWithValues: old.map { ($0.id, $0) })
        for newFixture in new {
            if let oldFixture = oldMap[newFixture.id] {
                // id is in both old and new, check differences
                if oldFixture.name != newFixture.name {
                    result.append(.init(id: newFixture.id, kind: .renamed, detail: "\(oldFixture.name) → \(newFixture.name)"))
                }
                if oldFixture.universe != newFixture.universe || oldFixture.address != newFixture.address {
                    result.append(.init(id: newFixture.id, kind: .repatched, detail: "\(oldFixture.universe).\(oldFixture.address) → \(newFixture.universe).\(newFixture.address)"))
                }
                if oldFixture.typeID != newFixture.typeID || oldFixture.modeID != newFixture.modeID {
                    result.append(.init(id: newFixture.id, kind: .retyped, detail: "\(oldFixture.typeID)/\(oldFixture.modeID) → \(newFixture.typeID)/\(newFixture.modeID)"))
                }
            } else {
                // id not in old: Change(id, .added, detail: "\(name) at \(universe).\(address)")
                result.append(.init(id: newFixture.id, kind: .added, detail: "\(newFixture.name) at \(newFixture.universe).\(newFixture.address)"))
            }
        }
        
        return result
    }
}