import Foundation

public enum ColorNames {
    public static let table: [(name: String, hex: String)] = [
        ("Red", "ff0000"),
        ("Orange", "ff8000"),
        ("Yellow", "ffff00"),
        ("Green", "00ff00"),
        ("Cyan", "00ffff"),
        ("Blue", "0000ff"),
        ("Purple", "8000ff"),
        ("Magenta", "ff00ff"),
        ("Pink", "ff80c0"),
        ("White", "ffffff"),
        ("Warm White", "ffd8a0"),
        ("Black", "000000")
    ]
    
    public static func nearest(hex: String) -> String? {
        var clean = hex.lowercased()
        if clean.hasPrefix("#") { clean.removeFirst() }
        guard let target = rgb(clean) else { return nil }
        var best: (name: String, distance: Int)?
        for entry in table {
            guard let color = rgb(entry.hex) else { continue }
            let d = zip(target, color).map { ($0 - $1) * ($0 - $1) }.reduce(0, +)
            if best == nil || d < best!.distance { best = (entry.name, d) }
        }
        return best?.name
    }

    private static func rgb(_ hex: String) -> [Int]? {
        guard hex.count == 6, hex.allSatisfy(\.isHexDigit), let value = Int(hex, radix: 16) else { return nil }
        return [value >> 16, (value >> 8) & 0xFF, value & 0xFF]
    }
}