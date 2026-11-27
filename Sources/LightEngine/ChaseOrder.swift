import Foundation

public enum ChaseOrder {
    public static func pingPong(count: Int) -> [Int] {
        if count <= 0 {
            return []
        }
        if count == 1 {
            return [0]
        }
        
        var result = Array(0..<count)
        for i in (1..<count-1).reversed() {
            result.append(i)
        }
        return result
    }
    
    public static func centerOut(count: Int) -> [[Int]] {
        if count <= 0 {
            return []
        }
        
        var result: [[Int]] = []
        let half = (count + 1) / 2
        
        for k in 0..<half {
            let left = (count - 1) / 2 - k
            let right = count / 2 + k
            
            if left == right {
                result.append([left])
            } else {
                result.append([left, right])
            }
        }
        
        return result
    }
    
    public static func outsideIn(count: Int) -> [[Int]] {
        return centerOut(count: count).reversed()
    }
}