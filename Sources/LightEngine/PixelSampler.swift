import Foundation

public enum PixelSampler {
    /// rgba: width*height*4 bytes, row-major, top-left origin, order R,G,B,A. Rect is normalized 0...1.
    /// Returns [r, g, b], each 0...1.
    public static func average(rgba: [UInt8], width: Int, height: Int, x: Double, y: Double, w: Double, h: Double) -> [Double] {
        // Handle invalid dimensions or data
        if width == 0 || height == 0 || rgba.count < width * height * 4 {
            return [0, 0, 0]
        }
        
        // Calculate pixel coordinates with proper clamping and rounding
        let x0 = Int((x * Double(width)).rounded(.down))
        let x1 = Int(((x + w) * Double(width)).rounded(.up))
        let y0 = Int((y * Double(height)).rounded(.down))
        let y1 = Int(((y + h) * Double(height)).rounded(.up))
        
        // Clamp coordinates to valid range
        let clampedX0 = max(0, min(x0, width - 1))
        let clampedX1 = max(0, min(x1, width))
        let clampedY0 = max(0, min(y0, height - 1))
        let clampedY1 = max(0, min(y1, height))
        
        // Adjust if x1 <= x0 or y1 <= y0
        var finalX0 = clampedX0
        var finalX1 = clampedX1
        var finalY0 = clampedY0
        var finalY1 = clampedY1
        
        if finalX1 <= finalX0 {
            finalX1 = min(width, finalX0 + 1)
            finalX0 = finalX1 - 1
        }
        
        if finalY1 <= finalY0 {
            finalY1 = min(height, finalY0 + 1)
            finalY0 = finalY1 - 1
        }
        
        // Calculate sum of RGB values
        var rSum = 0.0
        var gSum = 0.0
        var bSum = 0.0
        var pixelCount = 0
        
        for py in finalY0..<finalY1 {
            for px in finalX0..<finalX1 {
                let offset = (py * width + px) * 4
                rSum += Double(rgba[offset])
                gSum += Double(rgba[offset + 1])
                bSum += Double(rgba[offset + 2])
                pixelCount += 1
            }
        }
        
        // Return average values normalized to 0...1
        if pixelCount > 0 {
            return [rSum / Double(pixelCount) / 255.0, gSum / Double(pixelCount) / 255.0, bSum / Double(pixelCount) / 255.0]
        } else {
            return [0, 0, 0]
        }
    }
    
    /// Splits the frame into cols x rows equal cells, row-major. Returns one [r, g, b] per cell.
    public static func grid(rgba: [UInt8], width: Int, height: Int, cols: Int, rows: Int) -> [[Double]] {
        var result: [[Double]] = []
        
        for row in 0..<rows {
            for col in 0..<cols {
                let x = Double(col) / Double(cols)
                let y = Double(row) / Double(rows)
                let w = 1.0 / Double(cols)
                let h = 1.0 / Double(rows)
                
                result.append(average(rgba: rgba, width: width, height: height, x: x, y: y, w: w, h: h))
            }
        }
        
        return result
    }
}