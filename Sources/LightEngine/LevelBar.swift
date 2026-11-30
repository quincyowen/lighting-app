import Foundation

public enum LevelBar {
    public static func bar(_ level: Double, width: Int) -> String {
        if width <= 0 {
            return ""
        }
        
        let clampedLevel = max(0, min(1, level))
        let n = Int((clampedLevel * Double(width)).rounded())
        let fullBlocks = String(repeating: "█", count: n)
        let emptyBlocks = String(repeating: "░", count: width - n)
        
        return fullBlocks + emptyBlocks
    }
}
