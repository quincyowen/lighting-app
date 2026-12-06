import Foundation

public enum PatchRangeText {
    public static func address(universe: Int, channel: Int) -> String {
        return "\(universe).\(String(format: "%03d", channel))"
    }
    
    public static func text(universe: Int, start: Int, count: Int) -> String {
        if count <= 1 {
            return address(universe: universe, channel: start)
        }
        
        let end = start + count - 1
        if end <= 512 {
            return "\(address(universe: universe, channel: start))–\(address(universe: universe, channel: end))"
        } else {
            let endUniverse = universe + 1
            let endChannel = end - 512
            return "\(address(universe: universe, channel: start))–\(address(universe: endUniverse, channel: endChannel))"
        }
    }
}
