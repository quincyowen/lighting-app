import Foundation

public enum Vec3Cross {
    public static func cross(_ a: [Double], _ b: [Double]) -> [Double]? {
        guard a.count == 3, b.count == 3 else {
            return nil
        }
        
        let x = a[1] * b[2] - a[2] * b[1]
        let y = a[2] * b[0] - a[0] * b[2]
        let z = a[0] * b[1] - a[1] * b[0]
        
        return [x, y, z]
    }
}
