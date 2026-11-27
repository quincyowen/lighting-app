import Foundation

public enum UniverseUsage {
    public static func used(_ patches: [[Int]]) -> [Int: Int] {
        var universeChannels: [Int: Set<Int>] = [:]
        
        for patch in patches {
            // Skip patches with fewer than 3 values
            guard patch.count >= 3 else {
                continue
            }
            
            let universe = patch[0]
            let address = patch[1]
            let footprint = patch[2]
            
            // Skip patches with footprint <= 0
            guard footprint > 0 else {
                continue
            }
            
            // Calculate the range of channels this patch covers
            let startChannel = max(address, 1)
            let endChannel = min(address + footprint, 513) // 512 + 1 for inclusive range
            
            // Add channels to the universe's set
            for channel in startChannel..<endChannel {
                universeChannels[universe, default: []].insert(channel)
            }
        }
        
        // Convert sets to counts and filter out universes with no channels
        return universeChannels.mapValues { $0.count }
    }
    
    public static func free(_ patches: [[Int]], universe: Int) -> Int {
        let usedChannels = used(patches)[universe] ?? 0
        return 512 - usedChannels
    }
}