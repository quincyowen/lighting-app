import Foundation

public enum Vec3Length {
    public static func length(_ v: [Double]) -> Double? {
        guard v.count == 3 else {
            return nil
        }
        
        let x = v[0]
        let y = v[1]
        let z = v[2]
        
        let sumOfSquares = x * x + y * y + z * z
        return sumOfSquares.squareRoot()
    }
}
