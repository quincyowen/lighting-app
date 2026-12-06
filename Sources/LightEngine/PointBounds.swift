import Foundation

public struct Bounds3: Equatable {
    public var minX: Double, minY: Double, minZ: Double
    public var maxX: Double, maxY: Double, maxZ: Double
    public init(minX: Double, minY: Double, minZ: Double, maxX: Double, maxY: Double, maxZ: Double) {
        self.minX = minX
        self.minY = minY
        self.minZ = minZ
        self.maxX = maxX
        self.maxY = maxY
        self.maxZ = maxZ
    }
}

public enum PointBounds {
    public static func bounds(xs: [Double], ys: [Double], zs: [Double]) -> Bounds3? {
        guard !xs.isEmpty, !ys.isEmpty, !zs.isEmpty, xs.count == ys.count, ys.count == zs.count else {
            return nil
        }
        
        let minX = xs.min()!
        let minY = ys.min()!
        let minZ = zs.min()!
        let maxX = xs.max()!
        let maxY = ys.max()!
        let maxZ = zs.max()!
        
        return Bounds3(minX: minX, minY: minY, minZ: minZ, maxX: maxX, maxY: maxY, maxZ: maxZ)
    }
    
    public static func center(_ b: Bounds3) -> [Double] {
        return [(b.minX + b.maxX) / 2, (b.minY + b.maxY) / 2, (b.minZ + b.maxZ) / 2]
    }
    
    public static func largestSize(_ b: Bounds3) -> Double {
        let sizeX = b.maxX - b.minX
        let sizeY = b.maxY - b.minY
        let sizeZ = b.maxZ - b.minZ
        return max(sizeX, sizeY, sizeZ)
    }
}
