import Foundation

public enum X32Fader {
    public static func db(fromLevel level: Double) -> Double {
        let clampedLevel = max(0, min(1, level))
        
        if clampedLevel >= 0.5 {
            return clampedLevel * 40 - 30
        } else if clampedLevel >= 0.25 {
            return clampedLevel * 80 - 50
        } else if clampedLevel >= 0.0625 {
            return clampedLevel * 160 - 70
        } else {
            return clampedLevel * 480 - 90
        }
    }
    
    public static func level(fromDB db: Double) -> Double {
        let clampedDB = max(-100, min(10, db))
        
        var result: Double
        
        if clampedDB >= -10 {
            result = (clampedDB + 30) / 40
        } else if clampedDB >= -30 {
            result = (clampedDB + 50) / 80
        } else if clampedDB >= -60 {
            result = (clampedDB + 70) / 160
        } else if clampedDB >= -90 {
            result = (clampedDB + 90) / 480
        } else {
            result = 0
        }
        
        // Clamp to 0...1 and quantize like the console
        let clampedResult = max(0, min(1, result))
        return floor(clampedResult * 1023.5) / 1023
    }
    
    public static func text(level: Double) -> String {
        if level <= 0 {
            return "-inf"
        }
        
        let dbValue = db(fromLevel: level)
        let formatted = String(format: "%.1f", dbValue)
        let prefix = dbValue > 0 ? "+" : ""
        return "\(prefix)\(formatted) dB"
    }
}