import Foundation

public enum TrailDecay {
    public static func factor(dt: Double, halfLife: Double) -> Double {
        if halfLife <= 0 {
            return 0
        }
        if dt <= 0 {
            return 1
        }
        return pow(0.5, dt / halfLife)
    }
    
    public static func decay(_ levels: [Double], dt: Double, halfLife: Double) -> [Double] {
        let factor = TrailDecay.factor(dt: dt, halfLife: halfLife)
        return levels.map { level in
            let result = level * factor
            return result < 0.001 ? 0 : result
        }
    }
    
    public static func addStroke(_ levels: [Double], _ stroke: [Double]) -> [Double] {
        var result = levels
        for i in 0..<result.count {
            if i < stroke.count {
                result[i] = max(result[i], stroke[i])
            }
        }
        return result
    }
}