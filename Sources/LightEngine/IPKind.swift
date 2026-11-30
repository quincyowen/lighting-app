import Foundation

public enum IPKind {
    public static func kind(_ ip: String) -> String {
        let t = ip.trimmingCharacters(in: .whitespaces)
        let parts = t.components(separatedBy: ".")
        
        guard parts.count == 4 else {
            return "invalid"
        }
        
        var values: [Int] = []
        
        for part in parts {
            guard part.count >= 1 && part.count <= 3 else {
                return "invalid"
            }
            
            for ch in part {
                guard ch >= "0" && ch <= "9" else {
                    return "invalid"
                }
            }
            
            guard let v = Int(part), v <= 255 else {
                return "invalid"
            }
            
            values.append(v)
        }
        
        let a = values[0]
        let b = values[1]
        
        if a == 0 {
            return "invalid"
        } else if a == 127 {
            return "loopback"
        } else if a == 169 && b == 254 {
            return "link-local"
        } else if a >= 224 && a <= 239 {
            return "multicast"
        } else if a >= 240 {
            return "reserved"
        } else if a == 10 || (a == 172 && b >= 16 && b <= 31) || (a == 192 && b == 168) {
            return "private"
        } else {
            return "public"
        }
    }
}
