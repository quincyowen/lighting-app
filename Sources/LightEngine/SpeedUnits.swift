import Foundation

public enum SpeedUnits {
    public static func bpm(hz: Double) -> Double {
        return hz * 60
    }
    
    public static func hz(bpm: Double) -> Double {
        return bpm / 60
    }
    
    public static func seconds(hz: Double) -> Double {
        if hz <= 0 {
            return 0
        } else {
            return 1 / hz
        }
    }
    
    public static func text(hz: Double) -> String {
        if hz <= 0 {
            return "Stopped"
        } else {
            return String(format: "%.2f Hz (%.0f BPM)", hz, hz * 60)
        }
    }
}
