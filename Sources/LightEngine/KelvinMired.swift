import Foundation

public enum KelvinMired {
    public static func mired(fromKelvin kelvin: Double) -> Double {
        return 1_000_000 / max(kelvin, 1)
    }
    
    public static func kelvin(fromMired mired: Double) -> Double {
        return 1_000_000 / max(mired, 1)
    }
    
    public static func shift(kelvin: Double, byMired delta: Double) -> Double {
        let miredValue = KelvinMired.mired(fromKelvin: kelvin)
        return KelvinMired.kelvin(fromMired: miredValue + delta)
    }
}