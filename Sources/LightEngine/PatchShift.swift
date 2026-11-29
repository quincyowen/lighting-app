import Foundation

public enum PatchShift {
    public struct Slot: Equatable {
        public let id: String
        public let address: Int
        public let footprint: Int
        public init(id: String, address: Int, footprint: Int) {
            self.id = id
            self.address = address
            self.footprint = footprint
        }
    }
    /// Move the block so its lowest address lands on newStart, keeping the spacing. nil if any fixture leaves 1...512.
    public static func shifted(_ slots: [Slot], newStart: Int) -> [Slot]? {
        if slots.isEmpty {
            return []
        }
        
        let minAddress = slots.map { $0.address }.min()!
        let delta = newStart - minAddress
        
        var result: [Slot] = []
        for slot in slots {
            let newAddress = slot.address + delta
            // Check bounds
            if newAddress < 1 || newAddress + slot.footprint - 1 > 512 {
                return nil
            }
            result.append(Slot(id: slot.id, address: newAddress, footprint: slot.footprint))
        }
        
        return result
    }
    /// Patch consecutively from start in the given order, leaving gap free channels between fixtures.
    public static func packed(_ slots: [Slot], start: Int, gap: Int = 0) -> [Slot]? {
        if start < 1 {
            return nil
        }
        
        var result: [Slot] = []
        var addr = start
        
        for slot in slots {
            // Check bounds
            if addr + slot.footprint - 1 > 512 {
                return nil
            }
            result.append(Slot(id: slot.id, address: addr, footprint: slot.footprint))
            addr += slot.footprint + max(0, gap)
        }
        
        return result
    }
}