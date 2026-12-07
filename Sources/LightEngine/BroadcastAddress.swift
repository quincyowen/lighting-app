import Foundation

public enum BroadcastAddress {
    public static func broadcast(ip: String, mask: String) -> String? {
        func parse(_ address: String) -> [Int]? {
            let parts = address.components(separatedBy: ".")
            guard parts.count == 4 else { return nil }
            var values: [Int] = []
            for p in parts {
                guard let v = Int(p), v >= 0, v <= 255 else { return nil }
                values.append(v)
            }
            return values
        }
        
        guard let ipParts = parse(ip), let maskParts = parse(mask) else {
            return nil
        }
        
        var broadcastParts: [Int] = []
        for i in 0..<4 {
            let b = ipParts[i] | (255 - maskParts[i])
            broadcastParts.append(b)
        }
        
        return broadcastParts.map { String($0) }.joined(separator: ".")
    }
}
