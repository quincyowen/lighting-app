import Foundation

public enum DMXAddress {
    public static func parse(_ text: String) -> [Int]? {
        let t = text.trimmingCharacters(in: .whitespaces)
        if t.contains(".") {
            let parts = t.split(separator: ".", omittingEmptySubsequences: false)
            guard parts.count == 2,
                  let universe = Int(parts[0]),
                  let address = Int(parts[1]),
                  universe >= 1,
                  1 <= address && address <= 512 else {
                return nil
            }
            return [universe, address]
        } else {
            guard let n = Int(t),
                  n >= 1 else {
                return nil
            }
            return split(absolute: n)
        }
    }
    
    public static func absolute(universe: Int, address: Int) -> Int {
        return (universe - 1) * 512 + address
    }
    
    public static func split(absolute: Int) -> [Int] {
        return [(absolute - 1) / 512 + 1, (absolute - 1) % 512 + 1]
    }
    
    public static func format(universe: Int, address: Int) -> String {
        return String(format: "%d.%03d", universe, address)
    }
}