import Foundation

public struct PSNChunkHeader: Equatable {
    public var id: UInt16
    public var length: Int
    public var hasSubchunks: Bool
    public init(id: UInt16, length: Int, hasSubchunks: Bool) {
        self.id = id
        self.length = length
        self.hasSubchunks = hasSubchunks
    }
}

public enum PSNChunk {
    public static func header(_ bytes: [UInt8], at offset: Int) -> PSNChunkHeader? {
        guard offset >= 0 && offset + 4 <= bytes.count else {
            return nil
        }
        
        let id = UInt16(bytes[offset]) | UInt16(bytes[offset + 1]) << 8
        let field = UInt16(bytes[offset + 2]) | UInt16(bytes[offset + 3]) << 8
        let length = Int(field & 0x7FFF)
        let hasSubchunks = (field & 0x8000) != 0
        
        return PSNChunkHeader(id: id, length: length, hasSubchunks: hasSubchunks)
    }
    
    /// Top-level chunks in order.
    public static func chunks(_ bytes: [UInt8]) -> [PSNChunkHeader] {
        var result: [PSNChunkHeader] = []
        var offset = 0
        
        while let header = header(bytes, at: offset),
              offset + 4 + header.length <= bytes.count {
            result.append(header)
            offset += 4 + header.length
        }
        
        return result
    }
    
    /// Three little-endian Float32 values (x, y, z) as Doubles.
    public static func float3(_ bytes: [UInt8], at offset: Int) -> [Double]? {
        guard offset >= 0 && offset + 12 <= bytes.count else {
            return nil
        }
        
        let x = Float(bitPattern: UInt32(bytes[offset]) | UInt32(bytes[offset + 1]) << 8 | UInt32(bytes[offset + 2]) << 16 | UInt32(bytes[offset + 3]) << 24)
        let y = Float(bitPattern: UInt32(bytes[offset + 4]) | UInt32(bytes[offset + 5]) << 8 | UInt32(bytes[offset + 6]) << 16 | UInt32(bytes[offset + 7]) << 24)
        let z = Float(bitPattern: UInt32(bytes[offset + 8]) | UInt32(bytes[offset + 9]) << 8 | UInt32(bytes[offset + 10]) << 16 | UInt32(bytes[offset + 11]) << 24)
        
        return [Double(x), Double(y), Double(z)]
    }
}