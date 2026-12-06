import Foundation

public struct FloorPoint: Equatable {
    public var x: Double
    public var z: Double
    public init(x: Double, z: Double) {
        self.x = x
        self.z = z
    }
}

public enum FloorHit {
    public static func hit(originX: Double, originY: Double, originZ: Double, dirX: Double, dirY: Double, dirZ: Double) -> FloorPoint? {
        if dirY >= 0 {
            return nil
        }
        
        let t = -originY / dirY
        if t < 0 {
            return nil
        }
        
        let hitX = originX + t * dirX
        let hitZ = originZ + t * dirZ
        
        return FloorPoint(x: hitX, z: hitZ)
    }
}
