import Foundation

public enum SlotMove {
    /// slots: slot number → item.
    public static func moved(_ slots: [Int: String], from: Int, to: Int, copy: Bool) -> [Int: String] {
        guard let itemFrom = slots[from], from != to else {
            return slots
        }
        
        var result = slots
        
        if copy {
            result[to] = itemFrom
        } else {
            if let itemTo = result[to] {
                result[from] = itemTo
            } else {
                result.removeValue(forKey: from)
            }
            result[to] = itemFrom
        }
        
        return result
    }
}
