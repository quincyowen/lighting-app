import Foundation

public struct PatchedFixture: Equatable {
    public var id: String
    public var universe: Int
    public var address: Int
    public var footprint: Int
    public init(id: String, universe: Int, address: Int, footprint: Int) {
        self.id = id
        self.universe = universe
        self.address = address
        self.footprint = footprint
    }
}

public enum ModeFootprint {
    public static func conflicts(_ fixtures: [PatchedFixture], id: String, newFootprint: Int) -> [String] {
        // Find the target fixture
        guard let target = fixtures.first(where: { $0.id == id }), newFootprint >= 1 else {
            return []
        }
        
        // Calculate the new span
        let newStart = target.address
        let newEnd = target.address + newFootprint - 1
        
        // Find conflicting fixtures in the same universe
        let conflicts = fixtures
            .filter { $0.id != id && $0.universe == target.universe && $0.footprint >= 1 }
            .filter { fixture in
                let fixtureStart = fixture.address
                let fixtureEnd = fixture.address + fixture.footprint - 1
                
                // Check for overlap
                return newStart <= fixtureEnd && fixtureStart <= newEnd
            }
            .sorted { fixture1, fixture2 in
                if fixture1.address != fixture2.address {
                    return fixture1.address < fixture2.address
                }
                return fixture1.id < fixture2.id
            }
        
        return conflicts.map { $0.id }
    }
    
    public static func fits(_ fixtures: [PatchedFixture], id: String, newFootprint: Int) -> Bool {
        // Find the target fixture
        guard let target = fixtures.first(where: { $0.id == id }), newFootprint >= 1 else {
            return false
        }
        
        // Calculate the new span end
        let newEnd = target.address + newFootprint - 1
        
        // Check if it exceeds the universe limit
        guard newEnd <= 512 else {
            return false
        }
        
        // Check for conflicts
        let conflictIds = conflicts(fixtures, id: id, newFootprint: newFootprint)
        return conflictIds.isEmpty
    }
}