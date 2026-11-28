import Foundation

public enum AutoPatch {
    public static func addresses(count: Int, footprint: Int, universe: Int, address: Int, gap: Int) -> [[Int]] {
        guard count > 0 else { return [] }
        
        let f = max(1, footprint)
        guard f <= 512 else { return [] }
        
        var result: [[Int]] = []
        var currentUniverse = universe
        var currentAddress = address
        
        for _ in 0..<count {
            // Check if we need to move to the next universe
            if currentAddress + f - 1 > 512 {
                currentUniverse += 1
                currentAddress = 1
            }
            
            result.append([currentUniverse, currentAddress])
            currentAddress += f + max(0, gap)
        }
        
        return result
    }
}