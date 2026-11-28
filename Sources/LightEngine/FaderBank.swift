import Foundation

public enum FaderBank {
    public static func bankCount(total: Int, size: Int) -> Int {
        if size <= 0 {
            return 0
        }
        return max(1, (total + size - 1) / size)
    }
    
    public static func playbackIndex(fader: Int, bank: Int, size: Int, total: Int) -> Int? {
        guard fader >= 0 && fader < size else {
            return nil
        }
        
        let i = bank * size + fader
        if i >= 0 && i < total {
            return i
        }
        return nil
    }
    
    public static func label(bank: Int, size: Int, total: Int) -> String {
        let first = bank * size + 1
        let last = min(total, (bank + 1) * size)
        
        if first > last {
            return ""
        }
        return "\(first)-\(last)"
    }
}