import Foundation

public enum SACNOptionsText {
    public static func flags(_ options: Int) -> [String] {
        var result: [String] = []
        
        if (options & 0x80) != 0 {
            result.append("preview")
        }
        if (options & 0x40) != 0 {
            result.append("terminated")
        }
        if (options & 0x20) != 0 {
            result.append("forceSync")
        }
        
        return result
    }
}
