import Foundation

public enum SweepCurve: String {
    case linear, easeInOut, log
}

public enum ValueSweep {
    public static func values(count: Int, from a: Double, to b: Double, curve: SweepCurve) -> [Double] {
        // Handle edge cases
        if count <= 0 {
            return []
        }
        if count == 1 {
            return [a]
        }
        
        var result: [Double] = []
        
        switch curve {
        case .linear:
            for i in 0..<count {
                let t = Double(i) / Double(count - 1)
                let value = a + (b - a) * t
                result.append(value)
            }
            
        case .easeInOut:
            for i in 0..<count {
                let t = Double(i) / Double(count - 1)
                let e = t * t * (3 - 2 * t) // smoothstep
                let value = a + (b - a) * e
                result.append(value)
            }
            
        case .log:
            // Fallback to linear if a <= 0 or b <= 0
            if a <= 0 || b <= 0 {
                for i in 0..<count {
                    let t = Double(i) / Double(count - 1)
                    let value = a + (b - a) * t
                    result.append(value)
                }
            } else {
                for i in 0..<count {
                    let t = Double(i) / Double(count - 1)
                    let value = a * pow(b / a, t)
                    result.append(value)
                }
            }
        }
        
        // Ensure first and last values are exactly a and b
        if !result.isEmpty {
            result[0] = a
            result[count - 1] = b
        }
        
        return result
    }
}