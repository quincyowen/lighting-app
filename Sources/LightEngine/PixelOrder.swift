import Foundation

public enum PixelOrder {
    public static func channels(_ order: String) -> Int? {
        let upperOrder = order.uppercased()
        
        // Check if order has 3 or 4 letters
        guard upperOrder.count == 3 || upperOrder.count == 4 else {
            return nil
        }
        
        // Check if all characters are valid (R, G, B, W)
        let validChars = Set("RGBW")
        guard upperOrder.allSatisfy({ validChars.contains($0) }) else {
            return nil
        }
        
        // Check if each letter appears only once
        let uniqueChars = Set(upperOrder)
        guard uniqueChars.count == upperOrder.count else {
            return nil
        }
        
        // Check if order contains R, G, and B
        let requiredChars = Set("RGB")
        let orderChars = Set(upperOrder)
        guard requiredChars.isSubset(of: orderChars) else {
            return nil
        }
        
        return upperOrder.count
    }
    
    public static func bytes(_ pixels: [[Double]], order: String) -> [UInt8]? {
        // Check if the order is valid
        guard let channelCount = channels(order) else {
            return nil
        }
        
        let upperOrder = order.uppercased()
        
        // Get the indices for each channel in the order
        let rIndex = upperOrder.firstIndex(of: "R")
        let gIndex = upperOrder.firstIndex(of: "G")
        let bIndex = upperOrder.firstIndex(of: "B")
        let wIndex = upperOrder.firstIndex(of: "W")
        
        var result: [UInt8] = []
        
        for pixel in pixels {
            // Get r, g, b values (missing values are 0)
            let r = pixel.count > 0 ? pixel[0] : 0
            let g = pixel.count > 1 ? pixel[1] : 0
            let b = pixel.count > 2 ? pixel[2] : 0
            
            // Clamp values to 0...1
            let clampedR = max(0, min(1, r))
            let clampedG = max(0, min(1, g))
            let clampedB = max(0, min(1, b))
            
            var finalR = clampedR
            var finalG = clampedG
            var finalB = clampedB
            var w: Double = 0
            
            // If W channel exists, calculate it and subtract from RGB
            if let wIdx = wIndex {
                w = min(clampedR, min(clampedG, clampedB))
                finalR = max(0, clampedR - w)
                finalG = max(0, clampedG - w)
                finalB = max(0, clampedB - w)
            }
            
            // Convert to bytes in the order specified
            for char in upperOrder {
                switch char {
                case "R":
                    result.append(UInt8((finalR * 255).rounded()))
                case "G":
                    result.append(UInt8((finalG * 255).rounded()))
                case "B":
                    result.append(UInt8((finalB * 255).rounded()))
                case "W":
                    result.append(UInt8((w * 255).rounded()))
                default:
                    break
                }
            }
        }
        
        return result
    }
}