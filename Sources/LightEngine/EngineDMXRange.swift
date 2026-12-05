import Foundation

extension Engine {
    public func dmxRange(universe: Int, start: Int, count: Int) -> [Int] {
        let s = min(max(start, 1), 512)
        let available = 512 - s + 1
        let n = min(max(count, 0), available)
        
        if n == 0 {
            return []
        }
        
        var result: [Int] = []
        for i in 0..<n {
            result.append(dmx(universe: universe, address: s + i))
        }
        return result
    }
}