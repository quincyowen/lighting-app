import Foundation

public enum AddressSpanText {
    public static func text(universe: Int, address: Int, count: Int) -> String {
        guard universe >= 1, address >= 1, address <= 512, count >= 1 else {
            return "--"
        }
        
        let end = address + count - 1
        
        if count == 1 {
            return "\(universe).\(address)"
        } else if end <= 512 {
            return "\(universe).\(address)–\(end)"
        } else {
            return "\(universe).\(address)–\(end) (overflows)"
        }
    }
}
