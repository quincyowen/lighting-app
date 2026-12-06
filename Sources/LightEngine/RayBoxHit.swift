import Foundation

public enum RayBoxHit {
    public static func hit(origin: [Double], direction: [Double], boxMin: [Double], boxMax: [Double]) -> Double?
    {
        guard origin.count == 3 && direction.count == 3 && boxMin.count == 3 && boxMax.count == 3 else {
            return nil
        }
        
        guard direction != [0, 0, 0] else {
            return nil
        }
        
        var near = -Double.infinity
        var far = Double.infinity
        
        for i in 0..<3 {
            if direction[i] == 0 {
                if origin[i] < boxMin[i] || origin[i] > boxMax[i] {
                    return nil
                }
            } else {
                let t1 = (boxMin[i] - origin[i]) / direction[i]
                let t2 = (boxMax[i] - origin[i]) / direction[i]
                near = max(near, min(t1, t2))
                far = min(far, max(t1, t2))
            }
        }
        
        if far < near || far < 0 {
            return nil
        }
        
        return max(near, 0)
    }
}