public enum FanShape: String, CaseIterable, Codable {
    case linear, fromCenter, toCenter
}

public enum FanMath {
    public static func values(count: Int, start: Double, end: Double, shape: FanShape) -> [Double] {
        // Handle edge cases
        if count < 1 {
            return []
        }
        
        // Clamp start and end to 0...1 first
        let clampedStart = max(0, min(1, start))
        let clampedEnd = max(0, min(1, end))
        
        // Special case for single value
        if count == 1 {
            return [clampedStart]
        }
        
        var result: [Double] = []
        
        switch shape {
        case .linear:
            for i in 0..<count {
                let value = clampedStart + (clampedEnd - clampedStart) * Double(i) / Double(count - 1)
                result.append(value)
            }
            
        case .fromCenter:
            let c = Double(count - 1) / 2.0
            for i in 0..<count {
                let d = abs(Double(i) - c) / c
                let value = clampedStart + (clampedEnd - clampedStart) * d
                result.append(value)
            }
            
        case .toCenter:
            let c = Double(count - 1) / 2.0
            for i in 0..<count {
                let d = abs(Double(i) - c) / c
                let value = clampedEnd + (clampedStart - clampedEnd) * d
                result.append(value)
            }
        }
        
        return result
    }
}