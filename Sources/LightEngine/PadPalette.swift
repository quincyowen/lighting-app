public struct PadRGB: Equatable {
    public var r: Double
    public var g: Double
    public var b: Double
    public init(_ r: Double, _ g: Double, _ b: Double) { self.r = r; self.g = g; self.b = b }
    public func scaled(_ k: Double) -> PadRGB { PadRGB(r * k, g * k, b * k) }
}

public struct PadPalette: Equatable {
    public var high: PadRGB
    public var mid: PadRGB
    public var low: PadRGB
    public init(high: PadRGB, mid: PadRGB, low: PadRGB) {
        self.high = high
        self.mid = mid
        self.low = low
    }
    public static func fromPresetColors(_ colors: [PadRGB]) -> PadPalette {
        // Remove exact duplicates while preserving order
        var uniqueColors: [PadRGB] = []
        for color in colors {
            if !uniqueColors.contains(color) {
                uniqueColors.append(color)
            }
        }
        
        var c = uniqueColors
        if c.isEmpty {
            c = [PadRGB(1, 1, 1)]
        }
        
        let high = c[0]
        let mid = c.count > 1 ? c[1] : high.scaled(0.5)
        let low = c.count > 2 ? c[2] : high.scaled(0.2)
        
        return PadPalette(high: high, mid: mid, low: low)
    }
    public static func fromDMX(_ bytes: [UInt8], start: Int) -> PadPalette {
        let startIndex = start - 1
        let endIndex = min(startIndex + 9, bytes.count)
        let dmxBytes = Array(bytes[startIndex..<endIndex])
        
        // Fill with zeros if not enough bytes
        var paddedBytes = dmxBytes
        while paddedBytes.count < 9 {
            paddedBytes.append(0)
        }
        
        let highR = Double(paddedBytes[0]) / 255.0
        let highG = Double(paddedBytes[1]) / 255.0
        let highB = Double(paddedBytes[2]) / 255.0
        
        let midR = Double(paddedBytes[3]) / 255.0
        let midG = Double(paddedBytes[4]) / 255.0
        let midB = Double(paddedBytes[5]) / 255.0
        
        let lowR = Double(paddedBytes[6]) / 255.0
        let lowG = Double(paddedBytes[7]) / 255.0
        let lowB = Double(paddedBytes[8]) / 255.0
        
        return PadPalette(high: PadRGB(highR, highG, highB), mid: PadRGB(midR, midG, midB), low: PadRGB(lowR, lowG, lowB))
    }
    public func color(level: Double) -> PadRGB {
        let clampedLevel = max(0, min(1, level))
        
        if clampedLevel == 0 {
            return PadRGB(0, 0, 0)
        } else if clampedLevel >= 2.0/3.0 {
            return high
        } else if clampedLevel >= 1.0/3.0 {
            return mid
        } else {
            return low
        }
    }
}