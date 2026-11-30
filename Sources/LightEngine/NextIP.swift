import Foundation

public enum NextIP {
    public static func next(after ip: String, count: Int) -> [String]? {
        let trimmedIP = ip.trimmingCharacters(in: .whitespaces)
        let components = trimmedIP.components(separatedBy: ".")
        
        guard components.count == 4, let octets = components.map({ Int($0) }), octets.allSatisfy({ $0 >= 0 && $0 <= 255 }) else {
            return nil
        }
        
        guard count > 0 else {
            return []
        }
        
        var result: [String] = []
        for i in 0..<count {
            let newLastOctet = octets[3] + i + 1
            if newLastOctet > 254 {
                return nil
            }
            let newIP = "\(octets[0]).\(octets[1]).\(octets[2]).\(newLastOctet)"
            result.append(newIP)
        }
        
        return result
    }
}
