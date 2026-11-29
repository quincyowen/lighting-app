import Foundation

public enum DimmerCurve: String, CaseIterable, Codable {
    case linear, square, inverseSquare, sCurve, ledGamma
    
    public func apply(_ x: Double) -> Double {
        // Clamp x to 0...1 first (NaN → 0)
        let clampedX = max(0, min(1, x.isNaN ? 0 : x))
        
        switch self {
        case .linear:
            return clampedX
        case .square:
            return clampedX * clampedX
        case .inverseSquare:
            return sqrt(clampedX)
        case .sCurve:
            return clampedX * clampedX * (3 - 2 * clampedX)
        case .ledGamma:
            return pow(clampedX, 2.2)
        }
    }
    
    /// 8-bit lookup table with `steps` entries mapping evenly spaced inputs 0...1 to 0...255.
    public func table(steps: Int = 256) -> [UInt8] {
        if steps <= 0 {
            return []
        } else if steps == 1 {
            return [UInt8((apply(1) * 255).rounded())]
        } else {
            var result: [UInt8] = []
            for i in 0..<steps {
                let input = Double(i) / Double(steps - 1)
                let output = apply(input) * 255
                result.append(UInt8(output.rounded()))
            }
            return result
        }
    }
}