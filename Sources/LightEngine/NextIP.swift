import Foundation

public enum NextIP {
    public static func next(after ip: String, count: Int) -> [String]? {
        let parts = ip.trimmingCharacters(in: .whitespaces).components(separatedBy: ".")
        guard parts.count == 4 else { return nil }
        var o: [Int] = []
        for p in parts {
            guard let v = Int(p), (0...255).contains(v) else { return nil }
            o.append(v)
        }
        if count <= 0 { return [] }
        guard o[3] + count <= 254 else { return nil }
        return (1...count).map { "\(o[0]).\(o[1]).\(o[2]).\(o[3] + $0)" }
    }
}
