import Foundation

public enum NDIPixelConvert {
    public static func bgraToRGBA(_ bytes: [UInt8]) -> [UInt8] {
        var result: [UInt8] = []
        let count = bytes.count / 4
        
        for i in 0..<count {
            let index = i * 4
            result.append(bytes[index + 2]) // R
            result.append(bytes[index + 1]) // G
            result.append(bytes[index + 0]) // B
            result.append(bytes[index + 3]) // A
        }
        
        return result
    }
    
    public static func uyvyToRGBA(_ bytes: [UInt8], width: Int, height: Int, bt709: Bool = true) -> [UInt8]? {
        guard width > 0, width.isMultiple(of: 2), height > 0, bytes.count >= width * height * 2 else {
            return nil
        }
        
        var result: [UInt8] = []
        result.reserveCapacity(width * height * 4)
        
        for y in 0..<height {
            for x in stride(from: 0, to: width * 2, by: 4) {
                let byteIndex = (y * width * 2) + x
                let u = Double(bytes[byteIndex + 0]) - 128
                let y0 = Double(bytes[byteIndex + 1]) - 16
                let v = Double(bytes[byteIndex + 2]) - 128
                let y1 = Double(bytes[byteIndex + 3]) - 16
                
                // Convert YUV to RGB for first pixel (Y0)
                var r, g, b: Double
                if bt709 {
                    r = 1.164383 * y0 + 1.792741 * v
                    g = 1.164383 * y0 - 0.213249 * u - 0.532909 * v
                    b = 1.164383 * y0 + 2.112402 * u
                } else {
                    r = 1.164383 * y0 + 1.596027 * v
                    g = 1.164383 * y0 - 0.391762 * u - 0.812968 * v
                    b = 1.164383 * y0 + 2.017232 * u
                }
                
                let r0 = UInt8(min(255, max(0, r.rounded())))
                let g0 = UInt8(min(255, max(0, g.rounded())))
                let b0 = UInt8(min(255, max(0, b.rounded())))
                
                result.append(r0)
                result.append(g0)
                result.append(b0)
                result.append(255) // Alpha
                
                // Convert YUV to RGB for second pixel (Y1)
                if bt709 {
                    r = 1.164383 * y1 + 1.792741 * v
                    g = 1.164383 * y1 - 0.213249 * u - 0.532909 * v
                    b = 1.164383 * y1 + 2.112402 * u
                } else {
                    r = 1.164383 * y1 + 1.596027 * v
                    g = 1.164383 * y1 - 0.391762 * u - 0.812968 * v
                    b = 1.164383 * y1 + 2.017232 * u
                }
                
                let r1 = UInt8(min(255, max(0, r.rounded())))
                let g1 = UInt8(min(255, max(0, g.rounded())))
                let b1 = UInt8(min(255, max(0, b.rounded())))
                
                result.append(r1)
                result.append(g1)
                result.append(b1)
                result.append(255) // Alpha
            }
        }
        
        return result
    }
}