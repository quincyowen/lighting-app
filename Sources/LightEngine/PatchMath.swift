public struct PatchSlot: Equatable {
    public var id: String
    public var universe: Int
    public var address: Int     // 1-based start address
    public var channels: Int    // footprint
    public init(id: String, universe: Int, address: Int, channels: Int) {
        self.id = id
        self.universe = universe
        self.address = address
        self.channels = channels
    }
}

public enum PatchMath {
    /// Pairs of ids whose channel ranges overlap in the same universe. Each pair sorted [smaller id, larger id]; list sorted by first id then second id.
    public static func overlaps(_ slots: [PatchSlot]) -> [[String]] {
        var result: [[String]] = []
        
        // Group slots by universe
        var universeGroups: [Int: [PatchSlot]] = [:]
        for slot in slots {
            universeGroups[slot.universe, default: []].append(slot)
        }
        
        // Check overlaps within each universe
        for (_, group) in universeGroups {
            // Sort by address to make overlap checking easier
            let sortedGroup = group.sorted { $0.address < $1.address }
            
            for i in 0..<sortedGroup.count {
                for j in (i + 1)..<sortedGroup.count {
                    let slotA = sortedGroup[i]
                    let slotB = sortedGroup[j]
                    
                    // Check if ranges overlap
                    let startA = slotA.address
                    let endA = slotA.address + slotA.channels - 1
                    let startB = slotB.address
                    let endB = slotB.address + slotB.channels - 1
                    
                    // Ranges overlap if they share at least one channel
                    if endA >= startB && endB >= startA {
                        // Add the pair in sorted order (smaller id first)
                        let smallerId = slotA.id < slotB.id ? slotA.id : slotB.id
                        let largerId = slotA.id < slotB.id ? slotB.id : slotA.id
                        result.append([smallerId, largerId])
                    } else {
                        // No overlap, but since arrays are sorted, no need to check further
                        break
                    }
                }
            }
        }
        
        // Sort results by first id then second id
        result.sort { pair1, pair2 in
            if pair1[0] == pair2[0] {
                return pair1[1] < pair2[1]
            }
            return pair1[0] < pair2[0]
        }
        
        return result
    }
    
    /// First start address >= 1 where `channels` channels fit inside 1...512 without touching any occupied slot of that universe; nil if none.
    public static func nextFreeAddress(universe: Int, channels: Int, occupied: [PatchSlot]) -> Int? {
        // Validate channels
        guard channels > 0 && channels <= 512 else {
            return nil
        }
        
        // Filter slots for this universe
        let universeSlots = occupied.filter { $0.universe == universe }
        
        // Sort by address to make checking easier
        let sortedSlots = universeSlots.sorted { $0.address < $1.address }
        
        // Check if we can fit at position 1
        if sortedSlots.isEmpty {
            return 1
        }
        
        // Try to find a gap
        var startAddress = 1
        
        for slot in sortedSlots {
            // If there's a gap before this slot
            if slot.address > startAddress {
                let gapSize = slot.address - startAddress
                if gapSize >= channels {
                    return startAddress
                }
            }
            
            // Move past this slot
            startAddress = slot.address + slot.channels
        }
        
        // Check if we can fit at the end
        if startAddress + channels - 1 <= 512 {
            return startAddress
        }
        
        return nil
    }
    
    /// DIP switches 1...9 (values 1, 2, 4, ... 256). Switch n is on when bit (n-1) of the address is set.
    public static func dipSwitches(address: Int) -> [Bool] {
        var result: [Bool] = []
        
        for i in 1...9 {
            let bitValue = 1 << (i - 1)
            result.append((address & bitValue) != 0)
        }
        
        return result
    }
}