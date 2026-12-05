import Foundation

public enum PaletteExtract {
    /// The `count` most common colors of `pixels` ([r, g, b], each 0...255) as "#RRGGBB".
    public static func dominant(pixels: [[Int]], count: Int) -> [String] {
        guard count > 0 else { return [] }
        
        var colorCounts: [Int: Int] = [:]
        
        for pixel in pixels {
            guard pixel.count == 3 else { continue }
            
            let r = min(max(pixel[0], 0), 255) / 16
            let g = min(max(pixel[1], 0), 255) / 16
            let b = min(max(pixel[2], 0), 255) / 16
            
            let key = r * 256 + g * 16 + b
            colorCounts[key, default: 0] += 1
        }
        
        let sortedColors = colorCounts.keys.sorted { (key1, key2) -> Bool in
            if colorCounts[key1]! == colorCounts[key2]! {
                return key1 < key2
            }
            return colorCounts[key1]! > colorCounts[key2]!
        }
        
        var result: [String] = []
        for key in sortedColors.prefix(count) {
            let r = (key / 256) * 16 + 8
            let g = ((key / 16) % 16) * 16 + 8
            let b = (key % 16) * 16 + 8
            result.append(String(format: "#%02X%02X%02X", r, g, b))
        }
        
        return result
    }
}
