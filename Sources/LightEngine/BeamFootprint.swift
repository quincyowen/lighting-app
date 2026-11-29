import Foundation

public enum BeamFootprint {
    public static func diameter(throwDistance: Double, beamAngle: Double) -> Double {
        if throwDistance <= 0 || beamAngle <= 0 || beamAngle >= 180 {
            return 0
        }
        
        let radians = beamAngle * Double.pi / 180
        return 2 * throwDistance * tan(radians / 2)
    }
    
    public static func throwDistance(forDiameter diameter: Double, beamAngle: Double) -> Double? {
        if diameter <= 0 || beamAngle <= 0 || beamAngle >= 180 {
            return nil
        }
        
        let radians = beamAngle * Double.pi / 180
        return diameter / (2 * tan(radians / 2))
    }
    
    public static func beamAngle(diameter: Double, throwDistance: Double) -> Double? {
        if diameter <= 0 || throwDistance <= 0 {
            return nil
        }
        
        let angle = 2 * atan(diameter / (2 * throwDistance))
        return angle * 180 / Double.pi
    }
}