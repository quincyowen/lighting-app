import Foundation

public enum PadFrameRender {
    public static func size(cols: Int, rows: Int, scale: Int) -> [Int] {
        let s = max(1, scale)
        return [cols * s, rows * s]
    }
    
    public static func rgba(colors: [PadRGB], cols: Int, rows: Int, scale: Int) -> [UInt8] {
        let s = max(1, scale)
        let width = cols * s
        let height = rows * s
        var result = [UInt8]()
        result.reserveCapacity(width * height * 4)
        
        for py in 0..<height {
            for px in 0..<width {
                let i = (py / s) * cols + (px / s)
                let color = i < colors.count ? colors[i] : PadRGB(0, 0, 0)
                
                func channelValue(_ value: Double) -> UInt8 {
                    let clamped = min(1, max(0, value))
                    return UInt8((clamped * 255).rounded())
                }
                
                result.append(channelValue(color.r))
                result.append(channelValue(color.g))
                result.append(channelValue(color.b))
                result.append(255)
            }
        }
        
        return result
    }
}