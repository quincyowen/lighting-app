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

    /// Fixtures parked off the plot, in show order. They stay patched.
    public static func stored(_ show: Show) -> [Fixture] {
        show.fixtures.filter(\.isParked)
    }

    /// Park fixtures in the storage strip. Address, universe, and the last plot position are kept.
    public static func park(_ ids: Set<String>, in show: Show) -> Show {
        var result = show
        for index in result.fixtures.indices where ids.contains(result.fixtures[index].id) {
            result.fixtures[index].inStorage = true
        }
        return result
    }

    /// Put a fixture back on the plot. `x` and `y` are in the space the plot already uses:
    /// millimetres when the fixture has a venue pose, otherwise stage fractions clamped to 0...1.
    /// Clears storage. A legacy layer id of "storage" becomes "stage" so the fixture is visible again.
    public static func drop(_ id: String, x: Double, y: Double, in show: Show) throws -> Show {
        var result = show
        guard let index = result.fixtures.firstIndex(where: { $0.id == id }) else {
            throw LightError("Unknown fixture \(id)")
        }
        result.fixtures[index].inStorage = false
        if result.fixtures[index].layerID == "storage" {
            result.fixtures[index].layerID = "stage"
        }
        if result.fixtures[index].xMM != nil || result.fixtures[index].yMM != nil {
            result.fixtures[index].xMM = x
            result.fixtures[index].yMM = y
            let room = PlotMath.room(result)
            if room.widthMM > 0 {
                result.fixtures[index].stageX = min(1, max(0, x / room.widthMM))
            }
            if room.depthMM > 0 {
                result.fixtures[index].stageY = min(1, max(0, y / room.depthMM))
            }
        } else {
            result.fixtures[index].stageX = min(max(x, 0), 1)
            result.fixtures[index].stageY = min(max(y, 0), 1)
        }
        return result
    }
}