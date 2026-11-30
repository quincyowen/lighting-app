import Foundation

public enum VUBar {
    /// Brightness 0...1 per pixel, pixel 0 at the bottom.
    public static func levels(value: Double, count: Int, peak: Double?) -> [Double] {
        if count < 1 {
            return []
        }
        
        let v = max(0, min(1, value))
        let lit = v * Double(count)
        
        var result: [Double] = []
        for i in 0..<count {
            let pixelValue = max(0, min(1, lit - Double(i)))
            result.append(pixelValue)
        }
        
        // Handle peak hold
        if let peak = peak, peak > 0 {
            let p = max(0, min(1, peak))
            let peakIndex = min(count - 1, Int(p * Double(count)))
            if peakIndex < result.count {
                result[peakIndex] = 1
            }
        }
        
        return result
    }
    
    public static func zone(index: Int, count: Int) -> String {
        let redThreshold = Int(Double(count) * 0.85)
        let yellowThreshold = Int(Double(count) * 0.6)
        
        if index >= redThreshold {
            return "red"
        } else if index >= yellowThreshold {
            return "yellow"
        } else {
            return "green"
        }
    }
}