import Foundation

public enum FlashSwop {
    /// levels: master per playback. flash/swop: indices of playbacks whose button is held.
    public static func masters(levels: [Double], flash: Set<Int>, swop: Set<Int>, flashLevel: Double) -> [Double] {
        // Clamp flashLevel to 0...1
        let clampedFlashLevel = max(0, min(1, flashLevel))
        
        // If any valid index is in swop, swop playbacks → flashLevel, every other playback → 0
        if !swop.isEmpty {
            // Check if any swop indices are valid (within range)
            let validSwop = swop.filter { $0 >= 0 && $0 < levels.count }
            if !validSwop.isEmpty {
                return levels.enumerated().map { index, level in
                    // Check if this index is a valid swop index
                    if validSwop.contains(index) {
                        return clampedFlashLevel
                    } else {
                        return 0
                    }
                }
            }
        }
        
        // Otherwise: flashed playbacks → max(level, flashLevel); others keep their level
        return levels.enumerated().map { index, level in
            // Check if this index is a valid flash index
            if flash.contains(index) {
                let clampedLevel = max(0, min(1, level))
                return max(clampedLevel, clampedFlashLevel)
            } else {
                return max(0, min(1, level))
            }
        }
    }
}