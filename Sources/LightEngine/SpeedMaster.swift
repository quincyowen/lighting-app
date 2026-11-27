import Foundation

public enum SpeedMaster {
    public static func rate(bpm: Double, baseBPM: Double) -> Double {
        if baseBPM <= 0 {
            return 1
        }
        return max(0, bpm / baseBPM)
    }
    
    public static func combined(_ rates: [Double]) -> Double {
        return rates.map { max(0, $0) }.reduce(1, *)
    }
    
    public static func scaledDuration(_ seconds: Double, rate: Double) -> Double {
        if rate <= 0 {
            return Double.infinity
        }
        return seconds / rate
    }
    
    public static func halved(_ bpm: Double) -> Double {
        return bpm / 2
    }
    
    public static func doubled(_ bpm: Double) -> Double {
        return min(999, bpm * 2)
    }
}