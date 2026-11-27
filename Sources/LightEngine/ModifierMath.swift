import Foundation

public enum ModifierMath {
    public static func dimmer(_ value: Double, scale: Double) -> Double {
        return min(1, max(0, value * max(0, scale)))
    }
    
    public static func fadeTime(_ seconds: Double, scale: Double) -> Double {
        return max(0, seconds) * max(0, scale)
    }
    
    public static func hue(_ degrees: Double, shift: Double) -> Double {
        let result = degrees + shift
        let wrapped = result.truncatingRemainder(dividingBy: 360)
        return wrapped < 0 ? wrapped + 360 : wrapped
    }
    
    public static func angle(_ degrees: Double, offset: Double, range: ClosedRange<Double>) -> Double {
        let clampedOffset = max(-180, min(180, offset))
        let result = degrees + clampedOffset
        return max(range.lowerBound, min(range.upperBound, result))
    }
    
    public static func colorTemperature(_ kelvin: Double, shift: Double) -> Double {
        let clampedShift = max(-5000, min(5000, shift))
        return max(0, kelvin + clampedShift)
    }
    
    public static func beatMultiplier(_ a: Double, _ b: Double) -> Double {
        return max(1.0/12, min(12, a * b))
    }
    
    public static func speed(delta: Double, speed: Double) -> Double {
        return delta * max(0, speed)
    }
}