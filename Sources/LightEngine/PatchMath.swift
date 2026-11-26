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
    /// One slot per fixture: id, universe, address, footprint of its mode (1 if the type or mode is missing)
    public static func slots(for show: Show) -> [PatchSlot] {
        var result: [PatchSlot] = []
        
        // Create a lookup for fixture types by ID
        let typeLookup = Dictionary(uniqueKeysWithValues: show.fixtureTypes.map { ($0.id, $0) })
        
        for fixture in show.fixtures {
            let footprint = typeLookup[fixture.typeID]?.modes.first { $0.id == fixture.modeID }.map { ProfileCopy.footprint($0) } ?? 1
            
            result.append(PatchSlot(
                id: fixture.id,
                universe: fixture.universe,
                address: fixture.address,
                channels: footprint
            ))
        }
        
        return result
    }
    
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
    
    /// Increment a short name by the given delta, following Lightkey rules
    public static func incrementShortName(_ name: String, by delta: Int) -> String {
        // Find where digits start from the end
        var digitsStartIndex = name.endIndex
        var foundDigits = false
        
        // Scan backwards to find the start of the digit sequence
        for i in stride(from: name.count - 1, through: 0, by: -1) {
            let index = name.index(name.startIndex, offsetBy: i)
            if name[index].isNumber {
                digitsStartIndex = index
                foundDigits = true
            } else {
                if foundDigits {
                    break
                }
            }
        }
        
        // Extract prefix and digits
        let prefix: String
        let digitsText: String
        
        if foundDigits {
            prefix = String(name[..<digitsStartIndex])
            digitsText = String(name[digitsStartIndex...])
        } else {
            prefix = name
            digitsText = ""
        }
        
        // Convert digits to integer, or use 0 if no digits
        let n = digitsText.isEmpty ? 0 : Int(digitsText) ?? 0
        var new = max(1, n + delta)
        
        // Format the result with max 4 chars for prefix
        let digitsResult = String(new)
        let prefixResult = String(prefix.prefix(max(0, 4 - digitsResult.count)))
        return prefixResult + digitsResult
    }
    
    /// Generate consecutive names starting from a given name
    public static func consecutiveNames(start: String, count: Int) -> [String] {
        guard count > 0 else { return [] }
        
        var result: [String] = []
        var currentName = start
        
        for _ in 0..<count {
            result.append(currentName)
            currentName = incrementShortName(currentName, by: 1)
        }
        
        return result
    }
}