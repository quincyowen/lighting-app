import Foundation

public enum OSCLevelByte {
    public static func byte(_ level: Double) -> Int {
        if level.isNaN {
            return 0
        }
        
        let l = min(max(level, 0), 1)
        return Int((l * 255).rounded())
    }
}
