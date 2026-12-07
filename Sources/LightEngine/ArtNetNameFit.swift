import Foundation

public enum ArtNetNameFit {
    public static func fit(_ name: String, long: Bool) -> String {
        let limit = long ? 63 : 17
        let asciiChars = name.filter { $0.isASCII && $0.unicodeScalars.first!.value >= 32 && $0.unicodeScalars.first!.value <= 126 }
        return String(asciiChars.prefix(limit))
    }
}
