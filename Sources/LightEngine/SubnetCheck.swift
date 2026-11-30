import Foundation

public enum SubnetCheck {
    public static func parse(_ text: String) -> [Int]? {
        let parts = text.trimmingCharacters(in: .whitespaces).components(separatedBy: ".")
        guard parts.count == 4 else { return nil }
        var out: [Int] = []
        for p in parts {
            guard (1...3).contains(p.count), p.allSatisfy({ $0.isASCII && $0.isNumber }), let v = Int(p), v <= 255 else { return nil }
            out.append(v)
        }
        return out
    }
    public static func sameSubnet(_ a: String, _ b: String, mask: String) -> Bool {
        guard let x = parse(a), let y = parse(b), let m = parse(mask) else { return false }
        return (0..<4).allSatisfy { x[$0] & m[$0] == y[$0] & m[$0] }
    }
    public static func prefixLength(_ mask: String) -> Int? {
        guard let m = parse(mask) else { return nil }
        let bits = m.reduce(0) { $0 << 8 | $1 }
        var count = 0
        var seenZero = false
        for i in (0..<32).reversed() {
            if bits >> i & 1 == 1 {
                if seenZero { return nil }
                count += 1
            } else {
                seenZero = true
            }
        }
        return count
    }
    public static func artNetHint(_ ip: String) -> String {
        guard let p = parse(ip) else { return "invalid" }
        if p[0] == 2 { return "Art-Net 2.x" }
        return p[0] == 10 ? "Art-Net 10.x" : "custom"
    }
}
