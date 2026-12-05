import Foundation

public enum PlotStorage {
    /// Fixtures with stageX == nil OR stageY == nil, in show order.
    public static func unplaced(_ show: Show) -> [Fixture] {
        return show.fixtures.filter { fixture in
            fixture.stageX == nil || fixture.stageY == nil
        }
    }
    
    /// The show with stageX and stageY set to nil for every fixture whose id is in `ids`. Unknown ids are ignored.
    public static func store(_ ids: Set<String>, in show: Show) -> Show {
        var result = show
        for i in 0..<result.fixtures.count {
            if ids.contains(result.fixtures[i].id) {
                result.fixtures[i].stageX = nil
                result.fixtures[i].stageY = nil
            }
        }
        return result
    }
    
    /// The show with fixture `id` placed at (x, y), each clamped with min(max(v, 0), 1).
    /// Throws LightError("Unknown fixture \(id)") when no fixture has that id. `LightError(_ message: String)` already exists.
    public static func place(_ id: String, x: Double, y: Double, in show: Show) throws -> Show {
        var result = show
        let clampedX = min(max(x, 0), 1)
        let clampedY = min(max(y, 0), 1)
        
        for i in 0..<result.fixtures.count {
            if result.fixtures[i].id == id {
                result.fixtures[i].stageX = clampedX
                result.fixtures[i].stageY = clampedY
                return result
            }
        }
        
        throw LightError("Unknown fixture \(id)")
    }
}