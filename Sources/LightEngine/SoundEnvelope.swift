import Foundation

public enum SoundEnvelope {
    public static func step(level: Double, input: Double, attack: Double, release: Double, dt: Double) -> Double {
        let time = input > level ? attack : release
        if time <= 0 { return input }
        return level + (input - level) * min(1, dt / time)
    }
    
    public static func gate(_ level: Double, threshold: Double) -> Double {
        if level < threshold { return 0 }
        if threshold >= 1 { return 1 }
        return (level - threshold) / (1 - threshold)
    }
}